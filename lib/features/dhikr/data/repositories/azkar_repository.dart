import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/azkar_model.dart';

class AzkarRepository {
  static final AzkarRepository _instance = AzkarRepository._internal();
  factory AzkarRepository() => _instance;
  AzkarRepository._internal();

  // In-memory cache — only set on successful load
  List<AzkarCategory>? _cachedCategories;

  /// Loads all Azkar categories from the JSON asset.
  /// Returns cached result on subsequent calls.
  /// On failure, returns empty list but does NOT cache, so next call retries.
  Future<List<AzkarCategory>> getCategories() async {
    if (_cachedCategories != null) return _cachedCategories!;

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/azkar.json',
      );
      // ignore: avoid_print
      print(
        '[AzkarRepository] JSON loaded OK (first 120 chars): '
        '${jsonString.substring(0, jsonString.length.clamp(0, 120))}',
      );
      final Map<String, dynamic> jsonMap =
          json.decode(jsonString) as Map<String, dynamic>;
      final List<dynamic> categoriesJson =
          jsonMap['categories'] as List<dynamic>;

      _cachedCategories = categoriesJson
          .map((cat) => AzkarCategory.fromJson(cat as Map<String, dynamic>))
          .toList();
      // ignore: avoid_print
      print('[AzkarRepository] Parsed ${_cachedCategories!.length} categories');
      return _cachedCategories!;
    } catch (e, stack) {
      // ignore: avoid_print
      print('[AzkarRepository] ERROR loading JSON: $e\n$stack');
      // Do NOT cache failures — return empty so caller can show error,
      // and the next call will retry loading from the asset bundle.
      return [];
    }
  }

  /// Clears the cache, forcing a fresh load on next [getCategories] call.
  void clearCache() {
    _cachedCategories = null;
  }

  /// Resets the counter state for all azkar (call when resetting daily wird).
  void resetAll() {
    if (_cachedCategories == null) return;
    for (final cat in _cachedCategories!) {
      for (final zikr in cat.azkar) {
        zikr.currentRepeat = 0;
      }
    }
  }
}
