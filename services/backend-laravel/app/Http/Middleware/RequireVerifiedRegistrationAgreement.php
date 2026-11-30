<?php

namespace App\Http\Middleware;

use App\Services\Accounts\RegistrationAgreement;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

final class RequireVerifiedRegistrationAgreement
{
    public function __construct(private readonly RegistrationAgreement $agreements) {}

    public function handle(Request $request, Closure $next): Response
    {
        $agreement = $this->agreements->current();
        if ($agreement === null) {
            return response()->json([
                'code' => 'REGISTRATION_AGREEMENT_UNAVAILABLE',
                'message' => '用户协议与隐私政策尚待核实，暂时无法注册。',
            ], 403);
        }

        $revision = $request->input('agreement_revision');
        if ($request->input('agreement_accepted') !== true || ! is_string($revision)) {
            return response()->json([
                'code' => 'REGISTRATION_AGREEMENT_ACCEPTANCE_REQUIRED',
                'message' => '请阅读并同意当前用户协议和隐私政策。',
            ], 422);
        }
        if (! hash_equals($agreement['revision'], $revision)) {
            return response()->json([
                'code' => 'REGISTRATION_AGREEMENT_CHANGED',
                'message' => '用户协议或隐私政策已更新，请重新阅读并确认。',
            ], 409);
        }

        $request->attributes->set('registration_agreement', $agreement);

        return $next($request);
    }
}
