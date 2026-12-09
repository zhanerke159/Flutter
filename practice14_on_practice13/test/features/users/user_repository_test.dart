import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/fake_users_cache.dart';
import '../../fakes/user1_json.dart';

HttpUserRepository _repo(MockClientHandler handler, {UsersCache? cache}) =>
    HttpUserRepository(
      ApiClient(FakeSecureStore(), client: MockClient(handler)),
      cache ?? FakeUsersCache(),
    );

Map<String, dynamic> _user({Object? lat}) {
  final json = jsonDecode(user1Json) as Map<String, dynamic>;
  if (lat != null) {
    ((json['address'] as Map<String, dynamic>)['geo']
            as Map<String, dynamic>)['lat'] =
        lat;
  }
  return json;
}

void main() {
  group('status mapping', () {
    test('404 -> NotFoundException', () {
      final repo = _repo((_) async => http.Response('{"error":"gone"}', 404));

      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () {
      final repo = _repo((_) async => http.Response('boom', 500));

      expect(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException -> NoConnectionException', () {
      final repo = _repo((_) async => throw const SocketException('down'));

      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });
  });

  group('contract with the server', () {
    test('lat as a number -> BadResponseException, not a crash', () {
      final body = jsonEncode([_user(lat: -37.3159)]);
      final repo = _repo((_) async => http.Response(body, 200));

      expect(repo.getAll(), throwsA(isA<BadResponseException>()));
    });

    test('valid list parses and is saved to the cache', () async {
      final cache = FakeUsersCache();
      final body = jsonEncode([_user()]);
      final repo = _repo((_) async => http.Response(body, 200), cache: cache);

      final result = await repo.getAll();

      expect(result.fromCache, isFalse);
      expect(result.items.single.address.geo.lat, -37.3159);
      expect(cache.saved, hasLength(1));
    });
  });

  group('offline cache', () {
    test('NoConnection + saved data -> fromCache: true', () async {
      final saved = User.fromJson(_user());
      final repo = _repo(
        (_) async => throw const SocketException('down'),
        cache: FakeUsersCache([saved]),
      );

      final result = await repo.getAll();

      expect(result.fromCache, isTrue);
      expect(result.items.single.name, 'Leanne Graham');
    });

    test('NoConnection + nothing saved -> the error is rethrown', () {
      final repo = _repo((_) async => throw const SocketException('down'));

      expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
    });
  });
}
