import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms/services/api_cache.dart';

void main() {
  tearDown(ApiResponseCache.clearAll);

  test('Phân biệt cache theo phiên và tham số', () {
    final first = ApiResponseCache.buildKey(
      scope: 'a',
      path: '/test',
      queryParameters: {'uid': '1'},
    );
    final otherUser = ApiResponseCache.buildKey(
      scope: 'b',
      path: '/test',
      queryParameters: {'uid': '1'},
    );
    final otherBody = ApiResponseCache.buildKey(
      scope: 'a',
      path: '/test',
      queryParameters: {'uid': '2'},
    );
    expect(first, isNot(otherUser));
    expect(first, isNot(otherBody));
  });

  test('Request cũ hoàn tất không xóa request mới sau khi làm mới', () async {
    final oldRequest = Completer<Response>();
    final newRequest = Completer<Response>();
    final oldFuture = ApiResponseCache.runInFlight(
      'a::key',
      () => oldRequest.future,
    );
    ApiResponseCache.invalidateScope('a');
    final newFuture = ApiResponseCache.runInFlight(
      'a::key',
      () => newRequest.future,
    );
    oldRequest.complete(Response(requestOptions: RequestOptions(path: '/')));
    await oldFuture;
    final joined = ApiResponseCache.runInFlight(
      'a::key',
      () => throw StateError('Không được tạo request mới'),
    );
    expect(identical(joined, newFuture), isTrue);
    newRequest.complete(Response(requestOptions: RequestOptions(path: '/')));
    await newFuture;
  });
}
