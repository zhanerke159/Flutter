import 'package:shared_preferences/shared_preferences.dart';

class FakePrefs implements SharedPreferencesAsync {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
