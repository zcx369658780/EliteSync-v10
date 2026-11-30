import '../entities/auth_session.dart';
import 'package:flutter_elitesync_module/features/auth/domain/repository/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String phone,
    required String password,
    String? nickname,
    String? agreementRevision,
  }) {
    return _repository.register(
      phone: phone,
      password: password,
      nickname: nickname,
      agreementRevision: agreementRevision,
    );
  }
}
