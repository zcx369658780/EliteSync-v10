import 'package:flutter_elitesync_module/features/auth/presentation/state/login_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('login accepts existing six-character credentials', () {
    const state = LoginFormState(phone: '10000061201');

    expect(state.copyWith(password: '12345').canSubmit, isFalse);
    expect(state.copyWith(password: '123456').canSubmit, isTrue);
    expect(state.copyWith(password: 'Abc12345Abc12345Abc12').canSubmit, isTrue);
  });
}
