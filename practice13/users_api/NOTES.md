# NOTES — Practice 13: Where Things Go

## Level 2 — why the old model was untestable
I tried to write "UsersModel: NoConnection sets error" against the Practice 12
code. The first line I could not write was the **arrange** step: <ВПИШИ СВОЁ:
например — "UserRepository был конкретным классом с ApiClient и UsersCache внутри;
чтобы получить NoConnection, мне пришлось бы реально выключить Wi-Fi, а UsersCache
ещё и лез в path_provider, которого нет в тесте">.

## Level 4 — widget vs _buildHeader() method
A widget class can be `const` (Flutter skips rebuilding it), has its own rebuild
scope, shows up by name in DevTools and can be pumped and tested on its own; a
`_buildHeader()` method can do none of that — it is just part of the parent's
build and rebuilds with it.

## Level 5 — annotated trace
(Plant `'lat': -37.3159` in test/fakes/sample_users.dart, run in demo mode with
FakeUserRepository, paste YOUR real trace, restore the quotes.)

```
<ВСТАВЬ СВОЙ РЕАЛЬНЫЙ TRACE ИЗ КОНСОЛИ>
```

1. **The message:** `type 'double' is not a subtype of type 'String' in type cast`
   — a value arrived with one type where the code claimed another.
2. **My first frame:** `#0 Geo.fromJson (package:users_api/features/users/user.dart:<LL>:<CC>)`
   — the `json['lat'] as String` cast (подставь строку и колонку из своего трейса).
3. **The path:** `Geo.fromJson` → `Address.fromJson` → `User.fromJson` →
   `FakeUserRepository.getAll` → `UsersModel.load` (`<asynchronous suspension>`) →
   `main` (`unawaited(model.load())`).
4. **The data:** `address.geo.lat` of user 1 was the number `-37.3159`,
   not the string `"-37.3159"`.

**Why #0 is the right place to throw and the wrong place to fix:** the cast in
`Geo.fromJson` is exactly where the broken contract is detected, so it has to
throw — but `Geo` knows nothing about HTTP or screens. "Show 'Invalid response'
instead of crashing" is a decision for the layer that talks to the server:
`HttpUserRepository` maps the TypeError to `BadResponseException`
(see the test "lat as a number -> BadResponseException").
