import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_prefs.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('offline with nothing saved: error view, Retry -> loading', (
    tester,
  ) async {
    final repo = FakeUserRepository(fail: true);
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UsersModel>.value(value: model),
          ChangeNotifierProvider<SettingsModel>(
            create: (_) => SettingsModel(FakePrefs(), dark: false),
          ),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    expect(find.text('Offline and nothing saved yet'), findsOneWidget);

    // Make the retry slow enough to observe the loading state.
    repo.delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2)); // let the fake finish
  });
}
