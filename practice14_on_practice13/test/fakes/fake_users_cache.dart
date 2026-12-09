import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

class FakeUsersCache extends UsersCache {
  FakeUsersCache([this.saved]);

  List<User>? saved;

  @override
  Future<void> save(List<User> list) async => saved = list;

  @override
  Future<List<User>?> load() async => saved;
}
