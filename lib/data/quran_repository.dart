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
  Map<String, int>? _versePages;
  Map<String, String>? _normalizedVerses;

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
    _normalizedVerses = _verses!.map(
      (k, v) => MapEntry(k, normalizeArabic(v)),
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

    final versePages = <String, int>{};
    for (final page in _pages!) {
      for (final line in page.lines) {
        for (final word in line.words) {
          if (word.verseKey.isEmpty) continue;
          versePages.putIfAbsent(word.verseKey, () => page.number);
        }
      }
    }
    _versePages = versePages;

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

  int? pageForVerse(String key) => _versePages?[key];

  List<QuranSearchHit> search(String raw, {String languageCode = 'en'}) {
    final query = raw.trim();
    if (query.isEmpty) return const [];

    final hits = <QuranSearchHit>[];
    final seen = <String>{};

    void addHit(QuranSearchHit hit) {
      final id = '${hit.page}|${hit.verseKey ?? hit.title}';
      if (seen.add(id)) hits.add(hit);
    }

    final pageNumber = int.tryParse(_westernDigits(query));
    if (pageNumber != null && pageNumber >= 1 && pageNumber <= 604) {
      final surah = surahForPage(pageNumber);
      addHit(
        QuranSearchHit(
          page: pageNumber,
          title: surah?.nameFor(languageCode) ?? '',
          subtitle: '$pageNumber',
        ),
      );
    }

    final keyMatch = RegExp(r'^(\d{1,3})\s*[:：]\s*(\d{1,3})$').firstMatch(
      _westernDigits(query),
    );
    if (keyMatch != null) {
      final key = '${int.parse(keyMatch.group(1)!)}:${int.parse(keyMatch.group(2)!)}';
      final page = pageForVerse(key);
      final text = verseText(key);
      if (page != null && text != null) {
        addHit(
          QuranSearchHit(
            page: page,
            title: key,
            subtitle: text,
            verseKey: key,
          ),
        );
      }
    }

    final normalizedQuery = normalizeArabic(query).toLowerCase();
    for (final surah in surahs) {
      final names = [
        surah.arabic,
        surah.english,
        surah.kurdish,
        '${surah.number}',
      ];
      if (names.any((name) => normalizeArabic(name).toLowerCase().contains(normalizedQuery))) {
        addHit(
          QuranSearchHit(
            page: surah.page,
            title: surah.nameFor(languageCode),
            subtitle: surah.arabic,
          ),
        );
      }
    }

    if (normalizedQuery.length >= 2) {
      for (final entry in (_normalizedVerses ?? const <String, String>{}).entries) {
        if (!entry.value.contains(normalizedQuery) &&
            !entry.key.contains(query)) {
          continue;
        }
        final page = pageForVerse(entry.key);
        final text = verseText(entry.key);
        if (page == null || text == null) continue;
        addHit(
          QuranSearchHit(
            page: page,
            title: entry.key,
            subtitle: text,
            verseKey: entry.key,
          ),
        );
        if (hits.length >= 40) break;
      }
    }

    return hits.take(40).toList();
  }

  static String normalizeArabic(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if ((rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          (rune >= 0x06D6 && rune <= 0x06ED) ||
          rune == 0x0640) {
        continue;
      }
      var char = String.fromCharCode(rune);
      if ('أإآٱ'.contains(char)) char = 'ا';
      if (char == 'ة') char = 'ه';
      if (char == 'ى') char = 'ي';
      buffer.write(char);
    }
    return buffer.toString();
  }

  static String _westernDigits(String input) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final e = eastern.indexOf(char);
      final p = persian.indexOf(char);
      if (e >= 0) {
        buffer.write(e);
      } else if (p >= 0) {
        buffer.write(p);
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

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
