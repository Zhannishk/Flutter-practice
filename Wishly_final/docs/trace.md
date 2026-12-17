# A planted crash, annotated (R38)

How to produce it (then revert!): in `lib/features/catalogue/state/catalogue_notifier.dart`,
inside `load()`, right after `_items = result.items;` add

```dart
final planted = _items.where((p) => p.id < 0).first; // StateError: No element
```

Run, open the catalogue. `load()` catches only `ApiException`, so the `StateError` escapes and the
console prints an unhandled exception with its stack trace. Paste it here and annotate it:

```
<paste>
```

| What | Value |
|---|---|
| Message | `Bad state: No element` |
| First own frame (file:line:column) | `package:wishlist_app/features/catalogue/state/catalogue_notifier.dart:<line>:<col>` |
| Path | `CatalogueScreen.initState` → `CatalogueNotifier.load` → `Iterable.first` |
| Fix | remove the line (or use `firstOrNull` and handle null) |
