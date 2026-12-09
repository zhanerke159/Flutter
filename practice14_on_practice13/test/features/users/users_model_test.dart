import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load -> items come from the repository', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(model.items, hasLength(2));
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('load -> NoConnection is stored as error', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.items, isEmpty);
      expect(model.loading, isFalse);
    });

    test('visible(city) keeps only that city', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();

      expect(model.visible('Wisokyburgh').single.name, 'Ervin Howell');
      expect(model.visible(null), hasLength(2));
      expect(model.cities, ['Gwenborough', 'Wisokyburgh']);
    });

    test('createUser puts the new user first', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();
      final draft = model.items.first;

      final created = await model.createUser(draft);

      expect(created.id, 11);
      expect(model.items.first.id, 11);
      expect(model.saving, isFalse);
    });
  });
}
