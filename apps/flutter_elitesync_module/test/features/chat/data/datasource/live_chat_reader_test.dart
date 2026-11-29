import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_elitesync_module/core/network/api_client.dart';
import 'package:flutter_elitesync_module/core/network/interceptors/auth_interceptor.dart';
import 'package:flutter_elitesync_module/features/chat/data/datasource/live_chat_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Dio dio;
  late LiveChatReader reader;
  late List<RequestOptions> requests;
  late CancelToken cancellation;
  late bool current;
  Future<void> Function(RequestOptions)? beforeResponse;

  setUp(() {
    requests = [];
    cancellation = CancelToken();
    current = true;
    beforeResponse = null;
    dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) async {
            requests.add(request);
            await beforeResponse?.call(request);
            handler.resolve(
              Response<Object>(
                requestOptions: request,
                data: request.responseType == ResponseType.bytes
                    ? <int>[1, 2, 3]
                    : <String, dynamic>{'items': []},
              ),
            );
          },
        ),
      );
    reader = LiveChatReader(
      apiClient: ApiClient(dio: dio),
      privateMediaClient: () => dio,
      peerId: 7,
      cancelToken: cancellation,
      isCurrent: () => current,
    );
  });

  tearDown(() => dio.close());

  test(
    'latest, cursor and confirmation reads preserve request semantics',
    () async {
      await reader.latest();
      await reader.before(12);
      await reader.after(34);
      await reader.confirmation();

      expect(
        requests.map((request) => request.path),
        everyElement('/api/v1/messages'),
      );
      expect(requests.map((request) => request.queryParameters), [
        {'peer_id': 7, 'limit': 100, 'latest': 1},
        {'peer_id': 7, 'limit': 100, 'before_id': 12},
        {'peer_id': 7, 'limit': 100, 'after_id': 34},
        {'peer_id': 7, 'limit': 100, 'latest': 1},
      ]);
      expect(
        requests.map((request) => request.cancelToken),
        everyElement(same(cancellation)),
      );
      expect(
        requests.take(3).map((request) => request.headers['Cache-Control']),
        everyElement(isNull),
      );
      expect(requests.last.headers['Cache-Control'], 'no-cache, no-store');
      final guard =
          requests.last.extra[requestSessionGuardKey] as bool Function();
      expect(guard(), isTrue);
      current = false;
      expect(guard(), isFalse);
    },
  );

  test(
    'private images are reauthorized and repeated assets are fetched once',
    () async {
      final previous = Uint8List.fromList([1, 2, 3]);
      final result = await reader.images(
        [
          {
            'attachments': [
              {
                'media_asset': {'id': 5, 'media_type': 'image'},
              },
              {
                'media_asset': {'id': 5, 'media_type': 'image'},
              },
              {
                'media_asset': {'id': 6, 'media_type': 'video'},
              },
            ],
          },
        ],
        reusable: {5: previous},
      );

      expect(requests.single.path, '/api/v1/media/5/content');
      expect(requests.single.cancelToken, same(cancellation));
      expect(result[5], same(previous));
    },
  );

  test('losing authority during an image read discards the batch', () async {
    final started = Completer<void>();
    final resume = Completer<void>();
    beforeResponse = (request) async {
      if (request.path != '/api/v1/media/5/content') return;
      started.complete();
      await resume.future;
    };
    final images = reader.images([
      {
        'attachments': [
          {
            'media_asset': {'id': 5, 'media_type': 'image'},
          },
          {
            'media_asset': {'id': 6, 'media_type': 'image'},
          },
        ],
      },
    ]);

    await started.future;
    current = false;
    resume.complete();
    expect(await images, isEmpty);
    expect(requests.map((request) => request.path), [
      '/api/v1/media/5/content',
    ]);
  });
}
