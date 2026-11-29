import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_elitesync_module/core/network/api_client.dart';
import 'package:flutter_elitesync_module/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_elitesync_module/core/network/network_result.dart';

/// HTTP reads scoped to a single peer and the caller's current authority.
class LiveChatReader {
  const LiveChatReader({
    required this.apiClient,
    required this.privateMediaClient,
    required this.peerId,
    required this.cancelToken,
    required this.isCurrent,
  });

  static const pageSize = 100;

  final ApiClient apiClient;
  final Dio Function() privateMediaClient;
  final int peerId;
  final CancelToken cancelToken;
  final bool Function() isCurrent;

  Future<NetworkResult<Map<String, dynamic>>> latest() => _read('latest', 1);

  Future<NetworkResult<Map<String, dynamic>>> before(int id) =>
      _read('before_id', id);

  Future<NetworkResult<Map<String, dynamic>>> after(int id) =>
      _read('after_id', id);

  /// Confirmation uses a separate request even when the timeline is current.
  Future<NetworkResult<Map<String, dynamic>>> confirmation() =>
      _read('latest', 1, confirmation: true);

  Future<NetworkResult<Map<String, dynamic>>> _read(
    String window,
    int value, {
    bool confirmation = false,
  }) => apiClient.get(
    '/api/v1/messages',
    query: {'peer_id': peerId, 'limit': pageSize, window: value},
    cancelToken: cancelToken,
    options: Options(
      headers: confirmation ? {'Cache-Control': 'no-cache, no-store'} : null,
      extra: {requestSessionGuardKey: isCurrent},
    ),
  );

  Future<Map<int, Uint8List>> images(
    List<Map<String, dynamic>> messages, {
    Map<int, Uint8List> reusable = const {},
  }) async {
    final images = <int, Uint8List>{};
    for (final message in messages) {
      for (final attachment in (message['attachments'] as List? ?? [])) {
        final asset = attachment['media_asset'];
        if (asset is! Map || asset['media_type'] != 'image') continue;
        final id = (asset['id'] as num).toInt();
        if (images.containsKey(id)) continue;
        if (!isCurrent()) return {};
        final response = await privateMediaClient().get<List<int>>(
          '/api/v1/media/$id/content',
          cancelToken: cancelToken,
          options: Options(
            responseType: ResponseType.bytes,
            extra: {requestSessionGuardKey: isCurrent},
          ),
        );
        if (!isCurrent()) return {};
        final incoming = response.data ?? const <int>[];
        final previous = reusable[id];
        // The authenticated GET precedes reuse of any decoded image input.
        images[id] = previous != null && listEquals(previous, incoming)
            ? previous
            : Uint8List.fromList(incoming);
      }
    }
    return images;
  }
}
