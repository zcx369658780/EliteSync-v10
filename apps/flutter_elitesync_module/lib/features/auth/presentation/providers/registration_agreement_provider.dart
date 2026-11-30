import 'package:flutter_elitesync_module/core/error/app_exception.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';
import 'package:flutter_elitesync_module/shared/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RegistrationDocument = ({String version, String body});

class RegistrationAgreement {
  const RegistrationAgreement({
    required this.revision,
    required this.userAgreement,
    required this.privacyPolicy,
  });

  final String revision;
  final RegistrationDocument userAgreement;
  final RegistrationDocument privacyPolicy;

  static RegistrationAgreement? fromJson(Map<String, dynamic> json) {
    final revision = json['revision'];
    if (json['available'] != true ||
        revision is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(revision)) {
      return null;
    }
    final agreement = _document(json['user_agreement']);
    final privacy = _document(json['privacy_policy']);
    if (agreement == null || privacy == null) return null;
    return RegistrationAgreement(
      revision: revision,
      userAgreement: agreement,
      privacyPolicy: privacy,
    );
  }

  static RegistrationDocument? _document(Object? value) {
    if (value case {
      'version': final String version,
      'body': final String body,
    } when version.isNotEmpty && body.trim().isNotEmpty) {
      return (version: version, body: body);
    }
    return null;
  }
}

final registrationAgreementProvider =
    FutureProvider.autoDispose<RegistrationAgreement?>((ref) async {
      final result = await ref
          .watch(apiClientProvider)
          .get('/api/v1/auth/registration-agreement');
      return switch (result) {
        NetworkSuccess(:final data) => RegistrationAgreement.fromJson(data),
        NetworkFailure(statusCode: 404) => null,
        NetworkFailure(:final message, :final statusCode) =>
          throw NetworkException(message, statusCode: statusCode),
      };
    });
