import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/product.dart';

typedef CachedProducts = ({List<Product> items, DateTime savedAt});

/// R30: the last good catalogue list, for an offline start.
/// Real: [FileProductCache]. Tests: an in-memory fake.
abstract interface class ProductCache {
  Future<void> save(List<Product> items);
  Future<CachedProducts?> load();
}

/// A JSON file in getApplicationDocumentsDirectory() — survives restarts,
/// is not wiped by the OS like getTemporaryDirectory() (R32).
/// The file keeps the time it was written: {"savedAt": "...", "items": [...]}.
class FileProductCache implements ProductCache {
  FileProductCache({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  Future<File> _file() async => File(
      '${(await getApplicationDocumentsDirectory()).path}/catalogue_cache.json');

  @override
  Future<void> save(List<Product> items) async {
    try {
      await (await _file()).writeAsString(jsonEncode({
        'savedAt': _clock().toIso8601String(),
        'items': [for (final p in items) p.toJson()],
      }));
    } on FileSystemException catch (e, st) {
      // A full disk must not break a successful network answer.
      log('cache write failed', name: 'cache', error: e, stackTrace: st);
    }
  }

  @override
  Future<CachedProducts?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return (
        savedAt: DateTime.parse(json['savedAt'] as String),
        items: [
          for (final p in json['items'] as List<dynamic>)
            Product.fromJson(p as Map<String, dynamic>),
        ],
      );
    } on FormatException catch (e, st) {
      log('cache corrupt', name: 'cache', error: e, stackTrace: st);
      return null;
    } on TypeError catch (e, st) {
      log('cache has an old shape', name: 'cache', error: e, stackTrace: st);
      return null;
    } on FileSystemException catch (e, st) {
      log('cache read failed', name: 'cache', error: e, stackTrace: st);
      return null;
    }
  }
}
