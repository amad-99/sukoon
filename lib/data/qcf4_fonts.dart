import 'woff2/woff_loader.dart';

/// Loads KFGQPC QCF4 (Madani 1441H) page fonts on demand.
class Qcf4Fonts {
  Qcf4Fonts._();

  static const qbsml = 'QCF4_QBSML';
  static final _loaded = <String>{};
  static final _pending = <String, Future<void>>{};

  static bool isLoaded(String family) => _loaded.contains(family);

  static String assetFor(String family) {
    if (family == qbsml) return 'assets/quran/qcf4/QCF4_QBSML.woff2';
    return 'assets/quran/qcf4/${family}_W.woff2';
  }

  static Future<void> ensure(String family) {
    if (family.isEmpty || _loaded.contains(family)) {
      return Future<void>.value();
    }
    return _pending.putIfAbsent(family, () async {
      final loaded = await loadWoffFontFromAsset(
        fontFamily: family,
        assetPath: assetFor(family),
      );
      if (!loaded) {
        _pending.remove(family);
        throw StateError('Could not load Quran font $family');
      }
      _loaded.add(family);
      _pending.remove(family);
    });
  }

  static Future<void> ensurePage(String pageFont) {
    return ensureAll([qbsml, pageFont]);
  }

  /// Loads every QCF family a page actually draws, including Bismillah.
  /// Bismillah glyphs live in [QCF4_Hafs_01] even when the page font differs;
  /// skipping that family paints a missing-glyph box under the surah name.
  static Future<void> ensureAll(Iterable<String> families) {
    return Future.wait([
      for (final family in families.toSet())
        if (family.isNotEmpty) ensure(family),
    ]);
  }
}
