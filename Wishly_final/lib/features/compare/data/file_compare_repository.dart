import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../catalogue/models/product.dart';
import 'compare_repository.dart';

/// The picked products as a JSON file in the documents directory —
/// whole products, so the comparison opens offline after a restart.
/// (A list of ids in shared_preferences would need the network to show
/// anything; see docs/decisions.md.)
class FileCompareRepository implements CompareRepository {
  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/compare.json');

  @override
  Future<List<Product>> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return const [];
      return [
        for (final p in jsonDecode(await file.readAsString()) as List<dynamic>)
          Product.fromJson(p as Map<String, dynamic>),
      ];
    } on FormatException catch (e, st) {
      log('compare file corrupt', name: 'compare', error: e, stackTrace: st);
      return const [];
    } on TypeError catch (e, st) {
      log('compare file has an old shape',
          name: 'compare', error: e, stackTrace: st);
      return const [];
    } on FileSystemException catch (e, st) {
      log('compare read failed', name: 'compare', error: e, stackTrace: st);
      return const [];
    }
  }

  @override
  Future<void> save(List<Product> products) async {
    try {
      await (await _file())
          .writeAsString(jsonEncode([for (final p in products) p.toJson()]));
    } on FileSystemException catch (e, st) {
      log('compare write failed', name: 'compare', error: e, stackTrace: st);
    }
  }
}
