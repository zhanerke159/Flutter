# Как применить (Practice 13)

1. Скопируй `practice12/users_api` в `practice13/users_api`, затем скопируй поверх
   содержимое этого архива (lib/, test/, tool/, analysis_options.yaml, NOTES.md, README.md).
2. `git rm test/widget_test.dart` — его 2 теста уже в test/features/users/user_test.dart.
3. `flutter pub get && flutter analyze && dart format . && flutter test && ./tool/check_layers.sh`

## Что изменено в твоём коде
- core/api/api_client.dart: конструктор `ApiClient(store, {client, host})` — http.Client теперь
  необязательный, чтобы main.dart не импортировал package:http (иначе check_layers ругается).
- features/users/user_repository.dart: `abstract interface class UserRepository` + `HttpUserRepository`
  (логика твоя, без изменений).
- main.dart: `HttpUserRepository(api, UsersCache())` — единственное место; закомментирован demo-режим с Fake.
- users_screen.dart (88 -> 49 строк build) и new_user_screen.dart (79 -> ~35):
  виджеты вынесены в features/users/widgets/ (user_tile, offline_banner, error_view, empty_state,
  city_filter_row, users_app_bar, labeled_field, save_button). Добавлены EmptyState и CityFilterRow
  (раньше фильтр города из Settings был невидим на экране списка).
- Тесты: 15 штук, фейки в test/fakes/.

## Коммиты (Level 1 у тебя уже в основном сделан в P12 — структура папок совпала)
- add tool/check_layers.sh
- extract UserRepository interface
- test User.fromJson / UsersModel / HttpUserRepository
- extract users screen widgets
- widget test for offline view
- NOTES + README

## Level 5 (руками)
1. В test/fakes/sample_users.dart у user 1 поставь `'lat': -37.3159` (без кавычек).
2. В main.dart раскомментируй import и строку FakeUserRepository, закомментируй Http; flutter run.
3. Скопируй трейс в NOTES.md, разметь, верни кавычки, верни main.dart.
