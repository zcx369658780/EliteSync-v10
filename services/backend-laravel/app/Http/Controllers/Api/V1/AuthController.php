<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\Accounts\AccountClosure;
use App\Services\Accounts\DeviceSessions;
use App\Services\Accounts\RegistrationAgreement;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\PersonalAccessToken;

class AuthController extends Controller
{
    private function normalizeBirthPlace(mixed $value): ?string
    {
        $candidate = trim((string) $value);

        return $candidate !== '' ? $candidate : null;
    }

    private function passwordMatches(?User $user, string $password): bool
    {
        if (! $user) {
            return false;
        }

        try {
            return Hash::check($password, $user->password);
        } catch (\RuntimeException $exception) {
            if ($exception->getMessage() !== 'This password does not use the Bcrypt algorithm.') {
                throw $exception;
            }

            return false;
        }
    }

    /**
     * @return array<string, mixed>
     */
    private function userPayload(User $user): array
    {
        $birthPlace = $this->normalizeBirthPlace($user->private_birth_place);

        return [
            'id' => $user->id,
            'phone' => $user->phone,
            'name' => $user->name,
            'role' => $user->role ?? 'user',
            'birthday' => optional($user->birthday)->format('Y-m-d'),
            'birth_time' => $user->private_birth_time,
            'zodiac_animal' => $user->zodiac_animal,
            'gender' => $user->gender,
            'city' => $user->city,
            'relationship_goal' => $user->relationship_goal,
            'birth_place' => $birthPlace,
            'private_birth_place' => $birthPlace,
            'birth_lat' => $user->private_birth_lat,
            'private_birth_lat' => $user->private_birth_lat,
            'birth_lng' => $user->private_birth_lng,
            'private_birth_lng' => $user->private_birth_lng,
            'realname_verified' => false,
            'identity_provider' => 'NOT_CONFIGURED',
            'identity_status' => 'NOT_VERIFIED',
        ];
    }

    public function registrationAgreement(RegistrationAgreement $agreements): JsonResponse
    {
        $agreement = $agreements->current();

        return response()->json($agreement === null ? ['available' => false] : ['available' => true, ...$agreement])
            ->header('Cache-Control', 'private, no-store');
    }

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:32', 'unique:users,phone'],
            'device_id' => ['nullable', 'string', 'min:8', 'max:128'],
            'password' => ['required', 'string', Password::min(8)->letters()->numbers()],
            'name' => ['nullable', 'string', 'max:255'],
        ]);

        $agreement = $request->attributes->get('registration_agreement');

        return DB::transaction(function () use ($data, $agreement) {
            $user = User::create([
                'phone' => $data['phone'],
                'name' => $data['name'] ?? null,
                'realname_verified' => false,
                'password' => Hash::make($data['password']),
            ]);

            DB::table('registration_agreement_acceptances')->insert([
                'user_id' => $user->id,
                'agreement_sha256' => $agreement['revision'],
                'user_agreement_version' => $agreement['user_agreement']['version'],
                'privacy_policy_version' => $agreement['privacy_policy']['version'],
                'accepted_at' => now('UTC'),
            ]);

            $tokens = app(DeviceSessions::class)->issue($user, 'Mobile', false, $data['device_id'] ?? null);

            return response()->json([
                'user' => $this->userPayload($user),
                ...$tokens,
            ], 201);
        });
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:32'],
            'password' => ['required', 'string'],
            'device_id' => ['nullable', 'string', 'min:8', 'max:128'],
        ]);

        return DB::transaction(function () use ($data) {
            $user = User::where('phone', $data['phone'])->lockForUpdate()->first();
            if (! $this->passwordMatches($user, $data['password'])) {
                throw ValidationException::withMessages(['phone' => ['手机号或密码错误。']]);
            }
            if ($user->disabled) {
                return response()->json(['message' => '账号已被禁用。'], 403);
            }

            $tokens = app(DeviceSessions::class)->issue($user, 'Mobile', true, $data['device_id'] ?? null);

            return response()->json([
                'user' => $this->userPayload($user),
                ...$tokens,
            ]);
        });
    }

    public function verifySession(Request $request, DeviceSessions $sessions): JsonResponse
    {
        $data = $request->validate(['refresh_token' => ['required', 'string', 'max:512']]);
        $token = $request->user()->currentAccessToken();
        abort_unless($token instanceof PersonalAccessToken, 401);
        $receipt = $sessions->verifyCurrent($request->user(), $token, $data['refresh_token']);

        return response()->json([
            'verified' => true,
            'user' => $this->userPayload($request->user()->fresh()),
            'session_id' => $receipt['session_id'],
            'session_retention' => $receipt,
        ]);
    }

    public function refresh(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();
        abort_unless($token instanceof PersonalAccessToken, 401);
        $tokens = app(DeviceSessions::class)->refresh($request->user(), $token);

        return response()->json(['user' => $this->userPayload($request->user()->fresh()), ...$tokens]);
    }

    public function changePassword(Request $request): JsonResponse
    {
        $data = $request->validate([
            'current_password' => ['required', 'string'],
            'new_password' => ['required', 'string', 'different:current_password', Password::min(8)->letters()->numbers(), 'confirmed'],
        ]);

        DB::transaction(function () use ($request, $data) {
            $user = User::whereKey($request->user()->id)->lockForUpdate()->firstOrFail();
            abort_if($user->disabled, 403, 'ACCOUNT_UNAVAILABLE');
            $sessions = app(DeviceSessions::class);
            $sessions->assertCurrentCredential($request->user());
            if (! $this->passwordMatches($user, $data['current_password'])) {
                throw ValidationException::withMessages(['current_password' => ['当前密码不正确。']]);
            }
            $user->password = Hash::make($data['new_password']);
            $user->save();
            $sessions->revokeAll($user);
        });

        return response()->json([
            'ok' => true,
            'status' => 'PASSWORD_CHANGED_LOGIN_REQUIRED',
            'message' => '密码已更新，请使用新密码重新登录。',
        ]);
    }

    public function deleteSelf(Request $request): JsonResponse
    {
        return app(AccountSecurityController::class)->close($request, app(AccountClosure::class));
    }
}
