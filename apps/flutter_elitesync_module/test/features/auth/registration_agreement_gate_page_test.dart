import 'package:flutter/material.dart';
import 'package:flutter_elitesync_module/design_system/theme/app_theme.dart';
import 'package:flutter_elitesync_module/features/auth/presentation/pages/register_page.dart';
import 'package:flutter_elitesync_module/features/auth/presentation/providers/registration_agreement_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'registration with an unverified agreement offers no consent or submission',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            registrationAgreementProvider.overrideWith((_) async => null),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const RegisterPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('暂时无法注册'), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);
      expect(find.byType(TextField), findsNothing);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '完成注册'),
      );
      expect(button.onPressed, isNull);
    },
  );

  testWidgets(
    'verified documents can be opened and require an explicit choice',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            registrationAgreementProvider.overrideWith(
              (_) async => const RegistrationAgreement(
                revision: 'fixture-revision',
                userAgreement: (
                  version: 'fixture-terms-1',
                  body: 'Synthetic terms body',
                ),
                privacyPolicy: (
                  version: 'fixture-privacy-1',
                  body: 'Synthetic privacy body',
                ),
              ),
            ),
          ],
          child: MaterialApp(theme: AppTheme.light, home: const RegisterPage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '19900118002');
      await tester.enterText(find.byType(TextField).at(1), 'FictionalExample9');
      final terms = find.widgetWithText(TextButton, '用户协议');
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic terms body'), findsOneWidget);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pumpAndSettle();
      final privacy = find.widgetWithText(TextButton, '隐私政策');
      await tester.ensureVisible(privacy);
      await tester.tap(privacy);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic privacy body'), findsOneWidget);
      await tester.tap(find.byTooltip('关闭'));
      await tester.pumpAndSettle();
      expect(find.text('19900118002'), findsOneWidget);
      final consent = find.byType(Checkbox);
      final submit = find.widgetWithText(FilledButton, '完成注册');
      expect(tester.widget<Checkbox>(consent).value, isFalse);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.ensureVisible(consent);
      await tester.tap(consent);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    },
  );
}
