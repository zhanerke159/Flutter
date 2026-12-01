# users_api — Practice 13: Where Things Go

Practice 12 app, reorganised: feature-first folders, `UserRepository` interface
(`HttpUserRepository` in production, `FakeUserRepository` in tests), extracted
widgets, tests, `tool/check_layers.sh`.

Run: `flutter pub get && flutter run` · Tests: `flutter test`

Structure: see the tree in the assignment; `core/` has no feature imports, `features/*` talk to `core/` only.

## Quality checklist
<ЗАПУСТИ КОМАНДЫ И ВСТАВЬ СВОЙ РЕАЛЬНЫЙ ВЫВОД>

```
$ flutter analyze
No issues found!

$ dart format .
Formatted N files (0 changed)

$ flutter test
+<N>: All tests passed!

$ tool/check_layers.sh
$
```
