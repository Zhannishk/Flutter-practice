# Шпаргалка к защите Lab 2 — Wishly

> На защите: 10 минут, свой код, **без сети**, запуск `flutter run --dart-define=USE_FAKES=true`.
> Демо-логин и в фейках, и в реальном API: **emilys / emilyspass**.

---

## 0. Что сделать ДО защиты (по порядку)

1. Распаковать архив в репозиторий вместо старой папки `lab_02/` (там был черновик на REST Countries, он больше не нужен).
2. ```bash
   cd lab_02
   flutter pub get          # если ругается на pubspec.lock: rm pubspec.lock && flutter pub get
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   dart fix --apply         # сам расставит недостающие const и т.п.
   dart format .
   flutter analyze          # цель: No issues found!
   flutter test             # цель: All tests passed (51)
   ./tool/check_layers.sh   # цель: пустой вывод
   ```
   Если `analyze`/`test` что-то покажут — скиньте вывод, поправлю.
3. `flutter run --dart-define=USE_FAKES=true` → пройти все 7 экранов (см. раздел 2).
4. MockAPI (5 минут, инструкция в `docs/backend.md`) → вписать host в `env/dev.json` и `env/prod.json` →
   `flutter run --dart-define-from-file=env/dev.json`.
5. Релиз (R39–R43):
   ```bash
   keytool -genkey -v -keystore ~/wishly-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   cp android/key.properties.example android/key.properties   # вписать пароль и путь
   flutter build apk --release --split-per-abi --obfuscate \
     --split-debug-info=build/symbols/1.0.1+2 --dart-define-from-file=env/prod.json
   keytool -printcert -jarfile build/app/outputs/flutter-apk/app-arm64-v8a-release.apk > docs/keytool.txt
   adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```
   (Mac на Intel и x86_64-эмулятор → ставить `app-x86_64-release.apk`.)
6. Два скриншота в `docs/screenshots/` (catalogue.png, wishlist.png), четыре скриншота Postman в `docs/postman/`.
7. Вставить вывод `flutter analyze` и `dart format .` в README.

---

## 1. Что за приложение (рассказать за 30 секунд)

**Wishly — планировщик покупок.** Каталог товаров берём из публичного API **dummyjson.com**
(поиск, фильтр по категории, вложенные `dimensions` и `reviews`). Понравившийся товар добавляем в
**свой вишлист**: целевая цена, приоритет, «купить до», заметка, куплено. Вишлист хранится на
**MockAPI.io** с полным CRUD. Вход — настоящий JWT от `dummyjson.com/auth/login`.

| Ресурс | Откуда | Методы |
|---|---|---|
| Каталог `Product` | dummyjson.com | GET `/products`, `/products/search?q=`, `/products/category/{slug}`, `/products/{id}` |
| Вход | dummyjson.com | POST `/auth/login` → 200 + `accessToken` |
| Вишлист `Wish` (10 полей) | MockAPI.io | GET / POST(201) / PUT(200) / DELETE(200) `/api/v1/wishes` |

---

## 2. Семь экранов → файлы

| # | Экран | Файл | Что показать |
|---|---|---|---|
| 1 | Login | `features/account/screens/login_screen.dart` | валидация, кнопка disabled + спиннер, «Invalid credentials» от сервера |
| 2 | Catalogue | `features/catalogue/screens/catalogue_screen.dart` | 4 состояния, поиск с debounce, чипы категорий, pull-to-refresh, сетка ≥600px, баннер офлайна |
| 3 | Product detail | `features/catalogue/screens/product_detail_screen.dart` | вложенные dimensions/reviews, mailto у отзыва, ссылка https, «Add to my wishlist» |
| 4 | My wishlist | `features/wishlist/screens/wishlist_screen.dart` | 4 состояния, свайп/меню → удаление с диалогом |
| 5 | Wish form | `features/wishlist/screens/wish_form_screen.dart` | валидаторы, dropdown, date picker, PopScope, возвращает Wish |
| 6 | Settings | `features/account/screens/settings_screen.dart` + `widgets/profile_photo.dart` | тёмная тема, фильтр по умолчанию, фото + разрешение камеры, выход |
| 7 | About | `features/account/screens/about_screen.dart` | версия, режим сборки, ENV, оба host |

---

## 3. Как устроен код (это спрашивают всегда)

```
UI (screens/widgets)  --watch/read/select-->  ChangeNotifier (state/)
                                                   | через конструктор
                                                   v
                                    abstract interface class Repository (data/)
                                          /                        \
                                 Http…Repository               Fake…Repository
                                       |                    (USE_FAKES, тесты)
                                   ApiClient  ← единственное место с package:http
                                       |
                              SecureStore (токен)
```

- **main.dart = composition root (R19).** Только он знает классы `Http…`/`Fake…`. Флаг `Env.useFakes` выбирает,
  какие создать. Настройки читаются **до** `runApp` → тема не мигает (R20).
- **ApiClient (R5)**: `_send` → таймаут 10 с; `SocketException`/`TimeoutException`/`ClientException` → `NoConnectionException`;
  `_check` → 401/404/4xx/5xx; `_decode` → `FormatException` → `BadResponseException`. Логирует метод, путь, статус и время
  только в debug (R11), токен не логирует.
- **Токен (R9)**: `ApiClient.signIn()` сам кладёт `accessToken` в `SecureStore` и возвращает ответ **без** токена.
  Заголовок `Authorization: Bearer …` добавляет `_headers()`. Ни репозиторий, ни экран токена не видят.
- **sealed ApiException (R6)**: 6 подклассов — NoConnection, Unauthorized, NotFound, Request(4xx), Server(5xx), BadResponse.
  `switch` без `default` в `core/ui/describe_error.dart` и `core/ui/error_view.dart`.
- **json.read<T>('поле') (R14/R15)** в `core/json_read.dart`: если тип не тот, бросает `FieldTypeError`
  («field "price" expected num, got String»). Репозиторий ловит `TypeError` и превращает его в
  `BadResponseException('products[3]: field "price"…')`.
- **4 состояния (R21)**: один виджет `core/ui/list_state_view.dart` для обоих списков.

### Кто что защищает
- **Дарын**: `core/api`, `core/ui`, `catalogue`, `main.dart`/`app.dart`/`env.dart`, релиз.
- **Жания**: `core/storage`, `wishlist`, `account` (login, settings, фото, About), документы.

---

## 4. Пул задач на защите — готовые решения

### 1. Новое nullable-поле у товара
Пример: `returnPolicy` (у dummyjson оно реально есть).
```dart
// product.dart: поле, параметр конструктора, fromJson, toJson
final String? returnPolicy;
this.returnPolicy,                                         // в конструкторе
returnPolicy: json.read<String?>('returnPolicy'),          // fromJson
'returnPolicy': returnPolicy,                              // toJson
// copyWith: returnPolicy: returnPolicy,
```
```dart
// product_facts.dart
_row(Icons.assignment_return_outlined, 'Return policy', product.returnPolicy),
```
```dart
// test/features/catalogue/models/product_test.dart
test('returnPolicy present', () {
  final json = productJson()..['returnPolicy'] = '30 days';
  expect(Product.fromJson(json).returnPolicy, '30 days');
});
test('returnPolicy absent → null', () {
  expect(Product.fromJson(productJson()).returnPolicy, isNull);
});
```

### 2. Статус 429 → новое исключение
```dart
// api_exception.dart
class TooManyRequestsException extends ApiException {
  const TooManyRequestsException();
}
// api_client.dart, в _check ПЕРЕД строкой `if (status >= 400)`
if (status == 429) throw const TooManyRequestsException();
```
После этого **проект не компилируется**: `describe_error.dart` и `error_view.dart` требуют новую ветку (так и должно быть, это и есть
смысл sealed). Добавляем:
```dart
TooManyRequestsException() => 'Too many requests. Wait a moment and retry.',   // describe_error
TooManyRequestsException() => (Icons.hourglass_top, 'Too many requests'),     // error_view
```
Retry уже есть: ErrorView показывает кнопку для любой ошибки.

### 3. Таймаут 5 секунд в одном месте + тест
```dart
// api_client.dart — единственное место
static const defaultTimeout = Duration(seconds: 5);
```
```dart
// test/core/api/api_client_test.dart
import 'dart:async';
test('no answer → NoConnectionException', () async {
  final never = Completer<http.Response>();           // никогда не завершится
  final api = ApiClient(MockClient((_) => never.future),
      host: 'x.test', timeout: const Duration(milliseconds: 50));
  await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
});
test('the default timeout is 5 s', () {
  expect(ApiClient.defaultTimeout, const Duration(seconds: 5));
});
```
Короткий таймаут в тесте нужен, чтобы тест не ждал 5 секунд. Сам механизм тот же.

### 4. Фильтр вишлиста по статусу (getter + ChoiceChip + тест)
```dart
// wishlist_notifier.dart
WishStatus? _filter;
WishStatus? get filter => _filter;
void setFilter(WishStatus? value) { _filter = value; notifyListeners(); }
List<Wish> filtered(DateTime now) =>
    [for (final w in visible) if (_filter == null || w.status(now) == _filter) w];
```
```dart
// wishlist_screen.dart: в build вместо model.visible
final items = model.filtered(now);
// над списком:
Wrap(spacing: 6, children: [
  for (final s in <WishStatus?>[null, ...WishStatus.values])
    ChoiceChip(
      label: Text(s?.name ?? 'all'),
      selected: model.filter == s,
      onSelected: (_) => context.read<WishlistNotifier>().setFilter(s),
    ),
]),
```
```dart
// тест
test('filter bought', () async {
  final repo = FakeWishRepository(seed: [
    _draft(1, 'A').copyWith(id: '1', bought: true),
    _draft(2, 'B').copyWith(id: '2'),
  ]);
  final m = WishlistNotifier(repo);
  await m.load();
  m.setFilter(WishStatus.bought);
  expect(m.filtered(DateTime(2026, 12, 13)).map((w) => w.title), ['A']);
});
```

### 5. Сортировка по дате, а не по имени
В `wishlist_notifier.dart` поменять компаратор в `visible`:
```dart
List<Wish> get visible => [..._items]..sort((a, b) => a.deadline.compareTo(b.deadline));
```
`[..._items]` — это **копия**, порядок сервера в `_items` не меняется. Тест:
```dart
test('sorted by deadline, server order untouched', () async {
  final late = _draft(1, 'Late').copyWith(id: '1', deadline: DateTime(2027, 3, 1));
  final soon = _draft(2, 'Soon').copyWith(id: '2', deadline: DateTime(2027, 1, 1));
  final repo = FakeWishRepository(seed: [late, soon]);
  final m = WishlistNotifier(repo);
  await m.load();
  expect(m.visible.map((w) => w.title), ['Soon', 'Late']);
  expect((await repo.getAll()).map((w) => w.title), ['Late', 'Soon']);
});
```

### 6. Валидатор, зависящий от другого поля
**Уже есть**: целевая цена не может быть выше текущей цены. `WishValidators.targetPrice(v, _price.text)` в `wish_form_screen.dart`,
ошибка показывается под полем Target price. Тест: `wish_validators_test.dart`.
Если попросят «дата конца после даты начала», схема та же: `validator: (v) => rule(v, _otherController.text)`.

### 7. «Duplicate» у элемента вишлиста
В меню `WishTile` добавить пункт `duplicate`, по нему вызвать:
```dart
Future<void> _duplicate(Wish wish) async {
  final saved = await Navigator.pushNamed<Wish>(context, Routes.wishForm,
      arguments: WishFormArgs(wish: wish.copyWith(id: '', title: '${wish.title} (copy)'), isNew: true));
  if (saved == null || !mounted) return;
  showMessage(context, 'Duplicated');
}
```
**Подвох**: наше правило «нельзя добавить товар дважды» не даст сохранить копию (409). Есть два честных решения:
добавить параметр `create(Wish draft, {bool allowSameProduct = false})` или объяснить, что дубликат товара противоречит правилу
предметной области. Скажите, какое решение выбрали и почему.

### 8. «saved 2 h ago» в баннере
**Уже сделано.** `FileProductCache.save` пишет `{"savedAt": ..., "items": [...]}`, `load` разбирает его обратно,
репозиторий отдаёт `savedAt`, `StaleBanner.age()` форматирует. Тест: `http_product_repository_test.dart`
(«offline with a cache … with its time»).

### 9. Бейдж с количеством через select
**Уже сделано**: `features/wishlist/widgets/wishlist_badge_button.dart`. Чтобы доказать отсутствие лишних rebuild, добавить в build
`debugPrint('badge build: $count');`, открыть товар → «Add» (пока идёт сохранение, `saving` меняется, notifyListeners вызывается),
а в консоли badge печатается только когда меняется число.

### 10. Тест ошибки 503 в списке каталога
**Уже есть**: `test/features/catalogue/screens/catalogue_screen_test.dart` → «ServerException(503) → the status is in the text».

### 11. «Open in browser» по Uri(scheme:, host:, path:)
**Уже есть**: `_webUri` в `product_detail_screen.dart`, открывается через `openLink()` (`core/ui/open_link.dart`).
Если `launchUrl` вернул `false` или бросил `PlatformException`, показываем SnackBar.

### 12. Перенести настройку в «правильное» место
Правило:
- **секрет** (токен, пароль) → `flutter_secure_storage` (Keychain/Keystore, зашифровано);
- **маленькая несекретная настройка** (тема, фильтр, путь к фото) → `shared_preferences`;
- **данные/файлы** (кэш, фото) → файл в `getApplicationDocumentsDirectory()`;
- **ничего** пользовательского не храним в `getTemporaryDirectory()`: ОС может его очистить.

Если попросят перенести, например, «фильтр по умолчанию» в secure storage, отвечайте так: это можно сделать, но неправильно,
потому что значение не секретное, а secure storage медленнее и плохо переживает бэкапы.

### 13. ENV на About и переключатель host только в debug
ENV уже показывается (строка Environment). Переключателя host у нас нет, так что в release показывать нечего.
Если попросят добавить: `if (kDebugMode) ListTile(...)`. `kDebugMode` — это const, в release компилятор вырезает такую ветку.

### 14. Найти посаженный дефект по симптому
| Симптом | Дефект | Где смотреть / слайд |
|---|---|---|
| ошибка «молча» пропала | `catch (e) {}` | `grep -rn "catch (e)" lib/` → ловить `on ApiException catch (e)` |
| `type 'int' is not a subtype of 'double'` | `as double` вместо `num` | fromJson → `json.read<num>(..).toDouble()` |
| список перерисовывается бесконечно / лишние запросы | `context.read` в build или `watch` в колбэке | build → `watch`, onPressed → `read` |
| `setState() called after dispose()` | нет `if (!mounted) return;` после `await` | экраны с async |
| запрос уходит на каждый rebuild | `Future` создан в build | создать в `initState`/поле State |
| фото/кэш исчезли после перезапуска | `getTemporaryDirectory()` | `getApplicationDocumentsDirectory()` |

### 15. Тест, который поймал бы дефект (сначала красный)
Пишем тест **до** исправления, запускаем и видим, что он падает. Потом исправляем код, тест зеленеет. Примеры:
- `as double`: тест fromJson, где `price: 10` (int), уже есть: «a number sent as int still becomes a double»;
- нет mounted: widget-тест «pop во время загрузки», `tester.pageBack()` до завершения фейка, потом `expect(tester.takeException(), isNull)`.

### 16. Bump версии + релиз + показать в About
```bash
# pubspec.yaml: version: 1.0.2+3
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols/1.0.2+3 --dart-define-from-file=env/prod.json
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```
About покажет `1.0.2 (3) · release · prod`. versionName/versionCode берутся из pubspec через `flutter.versionName/versionCode`
в `android/app/build.gradle.kts`.

---

## 5. Частые теоретические вопросы

- **watch vs read vs select?** `watch` подписывает виджет на изменения, используется только в build. `read` берёт значение один раз
  без подписки, используется в колбэках и в initState. `select` подписывает на одно значение: виджет перестраивается, только когда
  меняется именно оно (бейдж, тема в `app.dart`, `saving` в форме).
- **Зачем sealed?** Компилятор знает все подклассы, поэтому `switch` без `default` обязан перечислить каждый. Новый тип ошибки ломает
  сборку, пока его не обработают.
- **Зачем Fake-репозитории?** Защита без сети, тесты без сети, детерминированность. Плюс можно уронить запрос по требованию:
  `repo.failWith = const ServerException(500)`.
- **Почему токен не в shared_preferences?** Это открытый XML/plist. Secure storage шифрует данные через Keychain/Keystore.
- **Как защищены от двойного тапа?** Кнопка disabled, пока `saving == true` (`BusyButton`). Плюс notifier возвращает тот же
  `Future` (`_pendingSave`), так что на сервер уходит один POST. Тест: «a double tap on Save sends ONE request».
- **R12: уход с экрана во время запроса?** Экран детали обновляет товар в фоне. После `await` стоит `if (!mounted) return;`,
  ответ игнорируется, и в консоли пишется «answer ignored». В каталоге старые ответы поиска отбрасываются по номеру запроса
  (`_ticket`).
- **Почему удалённая строка исчезает не сразу?** Список показывает ответ сервера, а не локальную догадку (R23). Если сервер
  ответил ошибкой, элемент остаётся и появляется SnackBar.
- **10.0.2.2?** Так эмулятор Android видит localhost ноутбука. Нужно только для локального mock (Mockoon), у нас https MockAPI.
- **--dart-define?** Это константы времени компиляции, они вшиваются в бинарник. Поменять их во время работы приложения нельзя.
  Поэтому `fromEnvironment` вызывается только в `env.dart`.
- **Почему кэш в documents, а не в temp?** Temp ОС может очистить в любой момент.
- **Зачем `--obfuscate --split-debug-info`?** Имена в бинарнике запутываются, а символы лежат отдельно и позволяют расшифровать
  стек-трейс из релиза (`flutter symbolize`).
- **Почему keystore нельзя коммитить?** Кто угодно с ключом и applicationId сможет выпустить «обновление» вашего приложения.

---

## 6. Карта требований → где в коде

| R | Где |
|---|---|
| R5 | `core/api/api_client.dart` |
| R6 | `core/api/api_exception.dart`, `core/ui/describe_error.dart`, `core/ui/error_view.dart` |
| R7 | `features/*/data/*_repository.dart`, `fake_*_repository.dart` |
| R8 | `features/wishlist/data/http_wish_repository.dart`, TEAM.md |
| R9 | `ApiClient._headers`, `ApiClient.signIn` |
| R10 | `tool/check_layers.sh` |
| R11 | `ApiClient._log` |
| R12 | `product_detail_screen.dart` (`_refresh`), `CatalogueNotifier._ticket` |
| R13–R15 | `models/*.dart`, `core/json_read.dart`, `_parse` в репозиториях |
| R16 | `Product.finalPrice`, `Wish.daysLeft/status/statusLabel/isGoodDeal` |
| R17 | `features/*/state/*_notifier.dart` |
| R18 | `wishlist_badge_button.dart`, `app.dart`, `wish_form_screen.dart` (`select`) |
| R19 | `main.dart` |
| R20 | `SettingsNotifier.load` в `main.dart` |
| R21 | `core/ui/list_state_view.dart` |
| R22 | `catalogue_screen.dart` (debounce 500 мс, onSubmitted), `HttpProductRepository._fetch` |
| R23 | `wishlist_screen.dart` (`_confirm`, `_delete`), `WishlistNotifier.delete` |
| R24–R25 | `wish_form_screen.dart` |
| R26 | `core/ui/busy_button.dart`, `WishlistNotifier._save` |
| R27 | `product_grid.dart` (LayoutBuilder 600), `open_link.dart`, `review_tile.dart` (mailto) |
| R28 | `core/ui/routes.dart`, `app.dart` (`initialRoute` по токену) |
| R29 | `core/storage/secure_store.dart` |
| R30 | `product_cache.dart`, `HttpProductRepository.search`, `stale_banner.dart` |
| R31–R32 | `account/widgets/profile_photo.dart`, AndroidManifest (CAMERA), Info.plist |
| R33 | `docs/packages.md`, `pubspec.lock` |
| R35–R36 | `test/` — 51 тест |
| R39–R44 | `android/app/build.gradle.kts`, `pubspec.yaml` (1.0.1+2), README checklist, CHANGELOG |
| R41 | `core/env.dart`, `env/*.json`, About |
