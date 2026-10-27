import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// Reading preferences and offline text helpers for the bundled Quran.
class QuranPrefs {
  QuranPrefs._();

  static const fontFamily = 'ScheherazadeNew';
  static const _fontSizeKey = 'quran_font_size';
  static const _lastSurahKey = 'quran_last_surah';
  static const defaultFontSize = 26.0;
  static const minFontSize = 20.0;
  static const maxFontSize = 44.0;

  static Future<double> loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getDouble(_fontSizeKey) ?? defaultFontSize;
    return stored.clamp(minFontSize, maxFontSize);
  }

  static Future<void> saveFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, size.clamp(minFontSize, maxFontSize));
  }

  static Future<int?> loadLastSurah() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(_lastSurahKey);
    if (stored == null || stored < 1 || stored > quran.totalSurahCount) {
      return null;
    }
    return stored;
  }

  static Future<void> saveLastSurah(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSurahKey, surahNumber);
  }
}

TextStyle quranTextStyle({
  required double fontSize,
  required Color color,
  double height = 2,
}) {
  return TextStyle(
    fontFamily: QuranPrefs.fontFamily,
    fontSize: fontSize,
    height: height,
    color: color,
  );
}

/// Basmala is ayah 1 of Al-Fatiha, and is omitted only in At-Tawbah.
bool showsBasmala(int surahNumber) => surahNumber != 1 && surahNumber != 9;

String revelationLabel(AppLocalizations l10n, int surahNumber) {
  return quran.getPlaceOfRevelation(surahNumber) == 'Madinah'
      ? l10n.medinan
      : l10n.meccan;
}

/// Vocalized Arabic ayah only (no end mark — mark is drawn in the UI).
String ayahBody(int surahNumber, int verseNumber) {
  return quran.getVerse(surahNumber, verseNumber);
}

/// Vocalized Arabic ayah plus the end-of-ayah mark, ready to copy.
String ayahText(int surahNumber, int verseNumber) {
  return '${ayahBody(surahNumber, verseNumber)} ${quran.getVerseEndSymbol(verseNumber)}';
}

String surahPlainText(int surahNumber) {
  final buffer = StringBuffer();
  if (showsBasmala(surahNumber)) {
    buffer.writeln(quran.getVerse(1, 1));
    buffer.writeln();
  }
  final count = quran.getVerseCount(surahNumber);
  for (var verse = 1; verse <= count; verse++) {
    buffer.writeln(ayahText(surahNumber, verse));
  }
  return buffer.toString().trimRight();
}
