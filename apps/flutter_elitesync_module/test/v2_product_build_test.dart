import 'dart:convert';
import 'dart:io';

import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const api = 'https://8.8.4.4/';
  const ws = 'wss://8.8.4.4/';
  const native = {'apiBaseUrl': api, 'wsBaseUrl': ws, 'debugBuild': 'false'};

  ({String api, String ws}) resolve(String api, String ws) =>
      resolveV2ProductionOrigins(
        api: api,
        ws: ws,
        hostBootstrap: {
          'apiBaseUrl': api,
          'wsBaseUrl': ws,
          'debugBuild': 'false',
        },
      );

  test('production uses the shared canonical public IPv4 policy', () {
    final cases =
        jsonDecode(
              File(
                '../../tools/android-release/ipv4-policy-fixtures.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    for (final host in cases['public'] as List) {
      expect(resolve('https://$host/', 'wss://$host/').api, 'https://$host/');
    }
    for (final host in [
      ...cases['blocked'] as List,
      ...cases['malformed'] as List,
    ]) {
      expect(
        () => resolve('https://$host/', 'wss://$host/'),
        throwsStateError,
        reason: '$host',
      );
    }
  });

  test('release bootstrap rejects QA, cleartext and noncanonical origins', () {
    for (final pair in [
      ('http://8.8.4.4/', ws),
      (api, 'ws://8.8.4.4/'),
      (api, 'wss://1.1.1.1/'),
      (api, 'wss://8.8.4.4:443/'),
      (api, 'wss://8.8.4.4:1212/'),
      ('https://8.8.4.4/api', ws),
      ('https://8.8.4.4/?x=1', ws),
      ('https://8.8.4.4/#tag', ws),
      ('https://user@8.8.4.4/', ws),
      ('https://release.example.invalid/', 'wss://release.example.invalid/'),
    ]) {
      expect(() => resolve(pair.$1, pair.$2), throwsStateError);
    }
    for (final host in [
      {...native, 'functionCertificate': 'fixture'},
      {...native, 'apiBaseUrl': 'https://1.1.1.1/'},
      {...native, 'debugBuild': 'true'},
      <String, String>{},
    ]) {
      expect(
        () => resolveV2ProductionOrigins(api: api, ws: ws, hostBootstrap: host),
        throwsStateError,
      );
    }
  });

  test('production selects V2 product routes without QA or dev defines', () {
    if (!V2ProductBuild.production) return;
    expect(const bool.fromEnvironment('ELITESYNC_V2_FUNCTION_BUILD'), isFalse);
    expect(const bool.fromEnvironment('ELITESYNC_V1017_LOCAL_BUILD'), isFalse);
    expect(V2ProductBuild.currentDesign, isTrue);
    expect(V2ProductBuild.integratedNavigation, isTrue);
    expect(V2ProductBuild.liveProgress, isTrue);
  });
}
