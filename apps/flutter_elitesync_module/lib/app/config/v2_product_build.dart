/// Production selects the integrated V2 journeys independently of QA transport.
abstract final class V2ProductBuild {
  static const production = bool.fromEnvironment(
    'ELITESYNC_V2_PRODUCTION_RELEASE',
  );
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

({String api, String ws}) resolveV2ProductionOrigins({
  required String api,
  required String ws,
  required Map<String, String> hostBootstrap,
}) {
  final dns = RegExp(r'(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}');
  final host = Uri.tryParse(api)?.host ?? '';
  if (host.length > 253 ||
      dns.stringMatch(host) != host ||
      const ['.localhost', '.local', '.internal'].any(host.endsWith) ||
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
