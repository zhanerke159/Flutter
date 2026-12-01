import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fakes/user1_json.dart';

Map<String, dynamic> _json() => jsonDecode(user1Json) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('parses user 1', () {
      final user = User.fromJson(_json());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
      expect(user.company.name, 'Romaguera-Crona');
    });

    test('id as a String is a TypeError (a cast is a claim)', () {
      final json = _json()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('lat as a number is a TypeError (the planted bug)', () {
      final geo = {'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(geo), throwsA(isA<TypeError>()));
    });

    test('survives the JSON round trip used by UsersCache', () {
      final user = User.fromJson(_json());
      final again = User.fromJson(user.toJson());

      expect(again.id, 1);
      expect(again.address.city, 'Gwenborough');
      expect(again.company.name, 'Romaguera-Crona');
    });

    test('phoneDigits keeps digits and drops the extension', () {
      expect(User.fromJson(_json()).phoneDigits, '17707368031');
    });
  });
}
