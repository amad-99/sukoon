/// Categories shown on the Adhkar tab.
enum AdhkarCategory {
  morning,
  evening,
  afterPrayer,
}

/// One remembrance entry (Arabic + localized meaning + recommended repeats).
class AdhkarEntry {
  const AdhkarEntry({
    required this.id,
    required this.category,
    required this.arabic,
    required this.translations,
    this.repeatCount = 1,
    this.reference = '',
  });

  final String id;
  final AdhkarCategory category;
  final String arabic;
  final Map<String, String> translations;
  final int repeatCount;
  final String reference;

  String translationFor(String languageCode) {
    return translations[languageCode] ??
        translations['en'] ??
        (translations.isEmpty ? '' : translations.values.first);
  }
}
