import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

import 'sample_users.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  Duration delay;


  List<User> get _users => [for (final j in sampleUsersJson) User.fromJson(j)];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: _users, fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return _users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return User.fromJson({...draft.toJson(), 'id': 11});
  }
}
