/// Production selects the integrated V2 journeys independently of QA transport.
abstract final class V2ProductBuild {
  static const production = bool.fromEnvironment(
    'ELITESYNC_V2_PRODUCTION_RELEASE',
  );
  static const liveRtcAvailable = !production;
  static const nativeVoiceMemoAvailable = !production;
  static const releaseChannel = String.fromEnvironment(
    'ELITESYNC_RELEASE_CHANNEL',
    defaultValue: 'stable',
  );
  static const currentDesign =
      production || bool.fromEnvironment('ELITESYNC_V2_FUNCTION_BUILD');
  static const integratedNavigation =
      production || bool.fromEnvironment('ELITESYNC_V1017_LOCAL_BUILD');
  static const liveProgress =
      production || bool.fromEnvironment('ELITESYNC_V1014_LOCAL_BUILD');
}

// Keep the special-use exclusions aligned with the Android host and release tools.
bool _isPublicIpv4(String host) {
  final parts = host.split('.');
  if (parts.length != 4) return false;
  final octet = RegExp(r'(?:0|[1-9][0-9]{0,2})');
  if (parts.any(
    (part) => octet.stringMatch(part) != part || int.parse(part) > 255,
  )) {
    return false;
  }
  final [a, b, c, _] = parts.map(int.parse).toList();
  return !const {0, 10, 127}.contains(a) &&
      a < 224 &&
      !(a == 100 && b >= 64 && b <= 127) &&
      !(a == 169 && b == 254) &&
      !(a == 172 && b >= 16 && b <= 31) &&
      !(a == 192 && b == 168) &&
      !(a == 198 && (b == 18 || b == 19)) &&
      !const {
        '192.0.0',
        '192.0.2',
        '192.31.196',
        '192.52.193',
        '192.88.99',
        '192.175.48',
        '198.51.100',
        '203.0.113',
      }.contains('$a.$b.$c');
}

({String api, String ws}) resolveV2ProductionOrigins({
  required String api,
  required String ws,
  required Map<String, String> hostBootstrap,
}) {
  final host = Uri.tryParse(api)?.host ?? '';
  if (!_isPublicIpv4(host) ||
      api != 'https://$host/' ||
      ws != 'wss://$host/' ||
      hostBootstrap['apiBaseUrl'] != api ||
      hostBootstrap['wsBaseUrl'] != ws ||
      hostBootstrap['debugBuild'] != 'false' ||
      (hostBootstrap['functionCertificate'] ?? '').isNotEmpty) {
    throw StateError('V2 Production requires matching secure release origins');
  }
  return (api: api, ws: ws);
}
