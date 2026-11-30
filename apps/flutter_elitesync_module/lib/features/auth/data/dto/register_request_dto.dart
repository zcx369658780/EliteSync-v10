class RegisterRequestDto {
  const RegisterRequestDto({
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
    required this.realnameVerified,
    this.nickname,
    this.deviceId,
    this.agreementRevision,
  });

  final String phone;
  final String password;
  final String passwordConfirmation;
  final bool realnameVerified;
  final String? nickname;
  final String? deviceId;
  final String? agreementRevision;

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
      'password_confirmation': passwordConfirmation,
      // Backend current key is `name`; keep nickname as fallback compatibility.
      'name': nickname,
      'nickname': nickname,
      if (deviceId != null) 'device_id': deviceId,
      if (agreementRevision != null) ...{
        'agreement_accepted': true,
        'agreement_revision': agreementRevision,
      },
    };
  }
}
