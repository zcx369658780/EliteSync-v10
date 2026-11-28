import 'package:flutter_elitesync_module/app/config/v2_product_build.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const api = 'https://release.example.invalid/';
  const ws = 'wss://release.example.invalid/';
  const native = {'apiBaseUrl': api, 'wsBaseUrl': ws, 'debugBuild': 'false'};

  test(
    'checked release bootstrap uses the exact matching API and WSS origins',
    () {
      expect(
        resolveV2ProductionOrigins(api: api, ws: ws, hostBootstrap: native),
        (api: api, ws: ws),
      );
    },
  );

  test('release bootstrap rejects QA, cleartext and mismatched origins', () {
    for (final pair in [
      ('https://127.0.0.1:18444/', ws),
      ('http://release.example.invalid/', ws),
      (api, 'ws://release.example.invalid/'),
      (api, 'wss://different.example.invalid/'),
      (api, 'wss://release.example.invalid:1212/'),
    ]) {
      expect(
        () => resolveV2ProductionOrigins(
          api: pair.$1,
          ws: pair.$2,
          hostBootstrap: {
            ...native,
            'apiBaseUrl': pair.$1,
            'wsBaseUrl': pair.$2,
          },
        ),
        throwsStateError,
      );
    }
    for (final host in [
      {...native, 'functionCertificate': 'fixture'},
      {...native, 'apiBaseUrl': 'https://different.example.invalid/'},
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
