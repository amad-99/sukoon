class QuranSurah {
  const QuranSurah({
    required this.number,
    required this.arabic,
    required this.english,
    required this.kurdish,
    required this.ayahCount,
    required this.page,
  });

  final int number;
  final String arabic;
  final String english;
  final String kurdish;
  final int ayahCount;
  final int page;

  String nameFor(String languageCode) {
    if (languageCode == 'ar') return arabic;
    if (languageCode == 'ku') return kurdish;
    return english;
  }

  factory QuranSurah.fromJson(Map<String, dynamic> json) {
    return QuranSurah(
      number: json['n'] as int,
      arabic: json['ar'] as String,
      english: json['en'] as String,
      kurdish: json['ku'] as String,
      ayahCount: json['ayahs'] as int,
      page: json['page'] as int,
    );
  }
}

class MushafWord {
  const MushafWord({required this.verseKey, required this.text});

  final String verseKey;
  final String text;
}

class MushafLine {
  const MushafLine({
    required this.type,
    required this.text,
    this.surah,
    this.verseRange,
    this.words = const [],
  });

  /// h = surah header, b = basmala, a = ayah text
  final String type;
  final String text;
  final int? surah;
  final String? verseRange;
  final List<MushafWord> words;

  bool get isHeader => type == 'h';
  bool get isBasmala => type == 'b';
  bool get isAyah => type == 'a';
}

class MushafPage {
  const MushafPage({required this.number, required this.lines});

  final int number;
  final List<MushafLine> lines;
}
