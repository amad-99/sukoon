import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Three saved mushaf pages for resuming reading.
class QuranBookmarks {
  QuranBookmarks._();

  static const maxCount = 3;

  static Future<List<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefQuranBookmarks);
    if (raw == null || raw.isEmpty) return <int>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <int>[];
    return decoded
        .whereType<num>()
        .map((n) => n.toInt().clamp(1, 604))
        .toSet()
        .take(maxCount)
        .toList();
  }

  static Future<void> save(List<int> pages) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefQuranBookmarks,
      jsonEncode(pages.take(maxCount).toList()),
    );
  }

  /// Adds [page], removes it if already saved, or replaces the oldest bookmark.
  static Future<({List<int> pages, String action})> toggle(int page) async {
    final pages = await load();
    if (pages.contains(page)) {
      pages.remove(page);
      await save(pages);
      return (pages: pages, action: 'removed');
    }
    var action = 'saved';
    if (pages.length >= maxCount) {
      pages.removeLast();
      action = 'replaced';
    }
    pages.insert(0, page);
    await save(pages);
    return (pages: pages, action: action);
  }
}
