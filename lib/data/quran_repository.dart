import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quran_models.dart';
import 'qcf4_fonts.dart';

/// Offline Madani Mushaf using the KFGQPC V4 1441H print layout.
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
    final layoutRaw = await rootBundle.loadString('assets/quran/qcf4_pages.json');
    final surahList = jsonDecode(surahRaw) as List<dynamic>;
    _surahs = surahList
        .map((e) => QuranSurah.fromJson(e as Map<String, dynamic>))
        .toList();

    final mushaf = jsonDecode(mushafRaw) as Map<String, dynamic>;
    _verses = (mushaf['verses'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as String),
    );

    final layout = jsonDecode(layoutRaw) as Map<String, dynamic>;
    _pages = (layout['pages'] as List<dynamic>).map((raw) {
      final map = raw as Map<String, dynamic>;
      final lines = (map['l'] as List<dynamic>).map((lineRaw) {
        final words = <MushafWord>[];
        for (final item in lineRaw as List<dynamic>) {
          final word = item as Map<String, dynamic>;
          words.add(
            MushafWord(
              verseKey: word['k'] as String? ?? '',
              text: word['t'] as String? ?? '',
              glyph: word['c'] as String? ?? '',
              font: word['f'] as String? ?? '',
              type: word['y'] as String? ?? 'word',
              surah: word['s'] as int? ?? 0,
            ),
          );
        }
        return MushafLine(
          type: _lineType(words),
          text: words.map((w) => w.text).join(' '),
          surah: words.isEmpty ? null : (words.first.surah == 0 ? null : words.first.surah),
          words: words,
        );
      }).toList();
      return MushafPage(
        number: map['p'] as int,
        font: map['f'] as String? ?? '',
        lines: lines,
      );
    }).toList();

    await Qcf4Fonts.ensure(Qcf4Fonts.qbsml);
  }

  static String _lineType(List<MushafWord> words) {
    if (words.length == 1 && words.first.isSurahHeader) return 'h';
    if (words.length == 1 && words.first.isBismillah) return 'b';
    return 'a';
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
