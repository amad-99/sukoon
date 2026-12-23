import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quran_models.dart';

/// Offline Madani Mushaf (Uthmani, 15 lines on standard pages).
class QuranRepository {
  QuranRepository._();
  static final QuranRepository instance = QuranRepository._();

  List<QuranSurah>? _surahs;
  List<MushafPage>? _pages;
  Map<String, String>? _verses;

  static const juzStartPages = <int>[
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  Future<void> ensureLoaded() async {
    if (_pages != null) return;
    final surahRaw = await rootBundle.loadString('assets/quran/surahs.json');
    final mushafRaw = await rootBundle.loadString('assets/quran/mushaf_pages.json');
    final surahList = jsonDecode(surahRaw) as List<dynamic>;
    _surahs = surahList
        .map((e) => QuranSurah.fromJson(e as Map<String, dynamic>))
        .toList();

    final mushaf = jsonDecode(mushafRaw) as Map<String, dynamic>;
    _verses = (mushaf['verses'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as String),
    );
    _pages = (mushaf['pages'] as List<dynamic>).map((raw) {
      final map = raw as Map<String, dynamic>;
      final lines = (map['l'] as List<dynamic>).map((lineRaw) {
        final line = lineRaw as Map<String, dynamic>;
        final words = <MushafWord>[];
        final rawWords = line['w'] as List<dynamic>?;
        if (rawWords != null) {
          for (final w in rawWords) {
            final pair = w as List<dynamic>;
            words.add(
              MushafWord(
                verseKey: pair[0] as String,
                text: pair[1] as String,
              ),
            );
          }
        }
        return MushafLine(
          type: line['t'] as String,
          text: line['x'] as String? ?? '',
          surah: line['s'] as int?,
          verseRange: line['r'] as String?,
          words: words,
        );
      }).toList();
      return MushafPage(number: map['p'] as int, lines: lines);
    }).toList();
  }

  List<QuranSurah> get surahs => _surahs ?? const [];
  List<MushafPage> get pages => _pages ?? const [];

  MushafPage page(int number) => pages[number.clamp(1, 604) - 1];

  String? verseText(String key) => _verses?[key];

  int juzForPage(int page) {
    var juz = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (page >= juzStartPages[i]) juz = i + 1;
    }
    return juz;
  }

  QuranSurah? surahForPage(int page) {
    QuranSurah? current;
    for (final s in surahs) {
      if (s.page <= page) current = s;
    }
    return current;
  }
}
