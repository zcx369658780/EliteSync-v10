import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_elitesync_module/app/router/app_route_names.dart';
import 'package:flutter_elitesync_module/design_system/components/buttons/app_primary_button.dart';
import 'package:flutter_elitesync_module/design_system/components/buttons/app_secondary_button.dart';
import 'package:flutter_elitesync_module/design_system/components/fields/app_password_field.dart';
import 'package:flutter_elitesync_module/design_system/components/fields/app_text_field.dart';
import 'package:flutter_elitesync_module/design_system/components/layout/ui_s3_canvas.dart';
import '../providers/register_form_provider.dart';
import '../providers/registration_agreement_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _nickname = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _openDocument(String title, RegistrationDocument document) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .9,
        child: Column(
          children: [
            ListTile(
              title: Text(title),
              subtitle: Text('版本 ${document.version}'),
              trailing: IconButton(
                tooltip: '关闭',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [SelectableText(document.body)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _form(RegistrationAgreement agreement, {required bool loading}) {
    final state = ref.watch(registerFormProvider);
    final form = ref.read(registerFormProvider.notifier);
    final accepted = state.acceptedAgreementRevision == agreement.revision;
    final enabled = !state.isSubmitting && !loading;
    return [
      AppTextField(
        controller: _phone,
        label: '手机号',
        keyboardType: TextInputType.phone,
        enabled: enabled,
        onChanged: form.onPhoneChanged,
      ),
      const SizedBox(height: 12),
      AppPasswordField(
        controller: _password,
        label: '密码',
        helperText: '至少 8 个字符，包含字母和数字。',
        enabled: enabled,
        onChanged: form.onPasswordChanged,
      ),
      const SizedBox(height: 12),
      AppTextField(
        controller: _nickname,
        label: '昵称（选填）',
        enabled: enabled,
        onChanged: form.onNicknameChanged,
      ),
      Wrap(
        children: [
          TextButton(
            onPressed: () => _openDocument('用户协议', agreement.userAgreement),
            child: const Text('用户协议'),
          ),
          TextButton(
            onPressed: () => _openDocument('隐私政策', agreement.privacyPolicy),
            child: const Text('隐私政策'),
          ),
        ],
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text('我已阅读并同意用户协议和隐私政策'),
        value: accepted,
        onChanged: enabled
            ? (value) => form.onAgreementChanged(
                value == true ? agreement.revision : null,
              )
            : null,
      ),
      if (state.submitError case final String error)
        Semantics(liveRegion: true, child: Text(error)),
      const SizedBox(height: 12),
      AppPrimaryButton(
        label: state.isSubmitting ? '正在注册' : '完成注册',
        onPressed: enabled && accepted && state.canSubmit
            ? () async {
                if (await form.submit(agreement.revision) && mounted) {
                  _password.clear();
                }
              }
            : null,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = ref.watch(registrationAgreementProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('创建账号')),
      body: UiS3Canvas(
        kind: UiS3Backdrop.quiet,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              ...status.when(
                data: (agreement) => agreement == null
                    ? [
                        Text('暂时无法注册', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        const Text('用户协议与隐私政策的正文、来源和版本尚待核实。'),
                        const SizedBox(height: 24),
                        const AppPrimaryButton(label: '完成注册', onPressed: null),
                      ]
                    : _form(agreement, loading: status.isLoading),
                loading: () => [const Text('正在核实注册状态…')],
                error: (_, _) => [
                  const Text('无法核实注册状态，请稍后重试。'),
                  AppSecondaryButton(
                    label: '重试',
                    onPressed: () =>
                        ref.invalidate(registrationAgreementProvider),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppSecondaryButton(
                label: '返回登录',
                fullWidth: true,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRouteNames.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
