import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/qcf4_fonts.dart';
import '../../data/quran_bookmarks.dart';
import '../../data/quran_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quran_models.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';

const _paper = Color(0xFFF7F3E8);
const _ink = Color(0xFF1A1A1A);

Color _readableTheme(Color color) {
  if (color.computeLuminance() <= 0.42) return color;
  return Color.lerp(color, AppColors.ink, 0.5)!;
}

Color get _themeColor => _readableTheme(AppColors.primary);
Color get _highlightColor => AppColors.secondary.withValues(alpha: 0.72);

/// Madani Mushaf reader using the KFGQPC V4 1441H print layout.
class MushafReaderScreen extends StatefulWidget {
  const MushafReaderScreen({super.key, required this.initialPage});

  final int initialPage;

  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  static const _screenChannel = MethodChannel('sukoon/screen');

  late final PageController _controller;
  late int _page;
  String? _highlightedVerse;
  List<int> _bookmarks = const [];

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(1, 604);
    _controller = PageController(initialPage: _page - 1);
    _savePage(_page);
    _preloadAround(_page);
    _loadBookmarks();
    _keepScreenOn(true);
  }

  @override
  void dispose() {
    _keepScreenOn(false);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _keepScreenOn(bool on) async {
    try {
      await _screenChannel.invokeMethod<void>('setKeepScreenOn', {'on': on});
    } catch (_) {}
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefLastQuranPage, page);
  }

  Future<void> _loadBookmarks() async {
    final pages = await QuranBookmarks.load();
    if (!mounted) return;
    setState(() => _bookmarks = pages);
  }

  void _preloadAround(int page) {
    final repo = QuranRepository.instance;
    for (final n in [page - 1, page, page + 1]) {
      if (n < 1 || n > 604) continue;
      Qcf4Fonts.ensureAll(_fontsForPage(repo.page(n)));
    }
  }

  static Iterable<String> _fontsForPage(MushafPage page) sync* {
    yield page.font;
    for (final line in page.lines) {
      for (final word in line.words) {
        yield word.font;
      }
    }
  }

  Future<void> _copyVerse(String verseKey) async {
    if (verseKey.isEmpty) return;
    // Holding the same verse again clears the highlight.
    if (_highlightedVerse == verseKey) {
      setState(() => _highlightedVerse = null);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return;
    }
    final text = QuranRepository.instance.verseText(verseKey);
    if (text == null || text.isEmpty) return;
    setState(() => _highlightedVerse = verseKey);
    await Clipboard.setData(ClipboardData(text: '$text [$verseKey]'));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.quranCopied(verseKey))),
    );
  }

  Future<void> _toggleBookmark() async {
    final result = await QuranBookmarks.toggle(_page);
    if (!mounted) return;
    setState(() => _bookmarks = result.pages);
    final l10n = AppLocalizations.of(context);
    final message = switch (result.action) {
      'removed' => l10n.quranBookmarkRemoved,
      'replaced' => l10n.quranBookmarkReplaced(_page),
      _ => l10n.quranBookmarkSaved(_page),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    context.watch<SettingsProvider>();
    final repo = QuranRepository.instance;
    final bookmarked = _bookmarks.contains(_page);

    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _themeColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            onPressed: _toggleBookmark,
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _themeColor,
            ),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        // Madani pages turn toward the left in every language.
        reverse: Directionality.of(context) == TextDirection.ltr,
        itemCount: 604,
        onPageChanged: (i) {
          setState(() {
            _page = i + 1;
            _highlightedVerse = null;
          });
          _savePage(_page);
          _preloadAround(_page);
        },
        itemBuilder: (context, index) {
          final pageNumber = index + 1;
          final surah = repo.surahForPage(pageNumber);
          return _MushafPageView(
            page: repo.page(pageNumber),
            surahName: surah?.arabic ?? '',
            juz: repo.juzForPage(pageNumber),
            highlightedVerse: _highlightedVerse,
            onCopyVerse: _copyVerse,
          );
        },
      ),
    );
  }
}

class _MushafPageView extends StatefulWidget {
  const _MushafPageView({
    required this.page,
    required this.surahName,
    required this.juz,
    required this.highlightedVerse,
    required this.onCopyVerse,
  });

  final MushafPage page;
  final String surahName;
  final int juz;
  final String? highlightedVerse;
  final ValueChanged<String> onCopyVerse;

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  late Future<void> _fonts;

  @override
  void initState() {
    super.initState();
    _fonts = Qcf4Fonts.ensureAll(
      _MushafReaderScreenState._fontsForPage(widget.page),
    );
  }

  @override
  void didUpdateWidget(covariant _MushafPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page.number != widget.page.number) {
      _fonts = Qcf4Fonts.ensureAll(
        _MushafReaderScreenState._fontsForPage(widget.page),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _fonts,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const ColoredBox(color: _paper);
        }
        return _MushafPageBody(
          page: widget.page,
          surahName: widget.surahName,
          juz: widget.juz,
          highlightedVerse: widget.highlightedVerse,
          onCopyVerse: widget.onCopyVerse,
        );
      },
    );
  }
}

class _MushafPageBody extends StatelessWidget {
  const _MushafPageBody({
    required this.page,
    required this.surahName,
    required this.juz,
    required this.highlightedVerse,
    required this.onCopyVerse,
  });

  final MushafPage page;
  final String surahName;
  final int juz;
  final String? highlightedVerse;
  final ValueChanged<String> onCopyVerse;

  @override
  Widget build(BuildContext context) {
    final openingPage = page.lines.length < 15;

    return ColoredBox(
      color: _paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  Text(
                    surahName.isEmpty ? '' : 'سورة $surahName',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppTheme.quranFontFamily,
                      fontSize: 15,
                      color: _themeColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'الجزء ${_arabicIndic(juz)}',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppTheme.quranFontFamily,
                      fontSize: 15,
                      color: _themeColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fontSize = _pageFontSize(
                    page: page,
                    maxWidth: constraints.maxWidth,
                    maxHeight: constraints.maxHeight,
                    openingPage: openingPage,
                  );
                  final headerCount =
                      page.lines.where((line) => line.isHeader).length;
                  final ayahCount = page.lines.length - headerCount;
                  const headerFactor = 1.58 * 0.75;
                  // Header banner is taller than an ayah line so the full
                  // surah name sits inside with padding above and below.
                  final lineHeight = openingPage
                      ? fontSize * 1.9
                      : constraints.maxHeight /
                          (ayahCount + headerCount * headerFactor);
                  final headerHeight = lineHeight * headerFactor;
                  final lines = [
                    for (var i = 0; i < page.lines.length; i++)
                      _MushafLineView(
                        page: page,
                        line: page.lines[i],
                        fontSize: fontSize,
                        maxWidth: constraints.maxWidth,
                        maxHeight: page.lines[i].isHeader
                            ? headerHeight
                            : lineHeight,
                        highlightedVerse: highlightedVerse,
                        onCopyVerse: onCopyVerse,
                      ),
                  ];

                  if (openingPage) {
                    return Column(
                      children: [
                        const Spacer(flex: 1),
                        for (var i = 0; i < lines.length; i++)
                          SizedBox(
                            height: page.lines[i].isHeader
                                ? headerHeight
                                : lineHeight,
                            child: lines[i],
                          ),
                        const Spacer(flex: 3),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      for (var i = 0; i < lines.length; i++)
                        if (page.lines[i].isHeader)
                          SizedBox(height: headerHeight, child: lines[i])
                        else
                          Expanded(child: lines[i]),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Text(
                _arabicIndic(page.number),
                style: TextStyle(
                  fontFamily: AppTheme.quranFontFamily,
                  fontSize: 14,
                  color: _themeColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double _pageFontSize({
  required MushafPage page,
  required double maxWidth,
  required double maxHeight,
  required bool openingPage,
}) {
  final usableWidth = math.max(0.0, maxWidth - 6);
  final slots = openingPage ? page.lines.length.clamp(1, 15) : 15;
  final maxByHeight = (maxHeight / slots) / (openingPage ? 1.9 : 1.28);
  var hi = math.min(openingPage ? 34.0 : 28.0, maxByHeight);
  var lo = 10.0;
  if (hi < lo) return math.max(11.0, hi);

  bool fits(double size) {
    for (final line in page.lines) {
      if (line.isHeader) continue;
      if (_lineWidth(line, size) > usableWidth) return false;
    }
    return true;
  }

  if (fits(hi)) return hi;
  for (var i = 0; i < 16; i++) {
    final mid = (lo + hi) / 2;
    if (fits(mid)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

double _lineWidth(MushafLine line, double fontSize) {
  var width = 0.0;
  for (final word in line.words) {
    width += _glyphWidth(word, fontSize);
  }
  return width;
}

final _glyphWidthAt100 = <String, double>{};

double _glyphWidth(MushafWord word, double fontSize) {
  final key = '${word.font}|${word.glyph}';
  final at100 = _glyphWidthAt100.putIfAbsent(key, () {
    return (TextPainter(
      text: TextSpan(
        text: word.glyph,
        style: TextStyle(
          fontFamily: word.font,
          fontSize: 100,
          height: 1,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout())
        .width;
  });
  return at100 * fontSize / 100;
}

String _arabicIndic(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((d) => digits[int.parse(d)]).join();
}

class _MushafLineView extends StatelessWidget {
  const _MushafLineView({
    required this.page,
    required this.line,
    required this.fontSize,
    required this.maxWidth,
    required this.maxHeight,
    required this.highlightedVerse,
    required this.onCopyVerse,
  });

  final MushafPage page;
  final MushafLine line;
  final double fontSize;
  final double maxWidth;
  final double maxHeight;
  final String? highlightedVerse;
  final ValueChanged<String> onCopyVerse;

  @override
  Widget build(BuildContext context) {
    if (line.isHeader) {
      return _SurahHeaderGlyph(
        word: line.words.first,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
    }

    if (line.isBasmala) {
      final word = line.words.first;
      return Center(
        child: Text(
          word.glyph,
          textDirection: TextDirection.rtl,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: word.font,
            fontSize: fontSize * 1.05,
            height: 1,
            letterSpacing: 0,
            color: _ink,
          ),
        ),
      );
    }

    final natural = _lineWidth(line, fontSize);
    final openingPage = page.lines.length < 15;
    final justify = !openingPage &&
        line.words.length > 1 &&
        natural >= maxWidth * 0.78 &&
        natural <= maxWidth;

    final words = [
      for (final word in line.words)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onCopyVerse(word.verseKey),
          onLongPress: () => onCopyVerse(word.verseKey),
          child: ColoredBox(
            color: highlightedVerse != null &&
                    highlightedVerse == word.verseKey
                ? _highlightColor
                : Colors.transparent,
            child: Text(
              word.glyph,
              textDirection: TextDirection.rtl,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: word.font,
                fontSize: fontSize,
                height: 1,
                letterSpacing: 0,
                color: word.isEnd ? _themeColor : _ink,
              ),
            ),
          ),
        ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: justify
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              textDirection: TextDirection.rtl,
              children: words,
            )
          : Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl,
                children: words,
              ),
            ),
    );
  }
}

class _SurahHeaderGlyph extends StatelessWidget {
  const _SurahHeaderGlyph({
    required this.word,
    required this.maxWidth,
    required this.maxHeight,
  });

  final MushafWord word;
  final double maxWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    // Printed Madani headers span the full text width; the red surah name
    // sits in the centre of that banner at the same height as the frame.
    final bannerHeight = maxHeight;
    return SizedBox(
      width: maxWidth,
      height: bannerHeight,
      child: CustomPaint(
        painter: _MushafSurahBannerPainter(color: _themeColor),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: bannerHeight * 0.72,
            vertical: bannerHeight * 0.20,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: Text(
                word.glyph,
                textDirection: TextDirection.rtl,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: word.font,
                  fontSize: 100,
                  height: 1,
                  letterSpacing: 0,
                  color: _themeColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width ornamental surah banner, matching a printed Mushaf heading.
class _MushafSurahBannerPainter extends CustomPainter {
  const _MushafSurahBannerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outerStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round;
    final innerStroke = Paint()
      ..color = color.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeJoin = StrokeJoin.round;

    final outer = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.8, 0.8, size.width - 1.6, size.height - 1.6),
      const Radius.circular(2),
    );
    final inner = outer.deflate(3.1);
    canvas.drawRRect(outer, outerStroke);
    canvas.drawRRect(inner, innerStroke);

    final midY = size.height / 2;
    final ornamentR = size.height * 0.28;
    _drawSideOrnament(canvas, Offset(size.height * 0.52, midY), ornamentR, outerStroke, innerStroke);
    _drawSideOrnament(
      canvas,
      Offset(size.width - size.height * 0.52, midY),
      ornamentR,
      outerStroke,
      innerStroke,
    );
  }

  void _drawSideOrnament(
    Canvas canvas,
    Offset center,
    double radius,
    Paint outer,
    Paint inner,
  ) {
    canvas.drawCircle(center, radius, outer);
    canvas.drawCircle(center, radius * 0.58, inner);
    final diamond = Path()
      ..moveTo(center.dx, center.dy - radius * 0.34)
      ..lineTo(center.dx + radius * 0.34, center.dy)
      ..lineTo(center.dx, center.dy + radius * 0.34)
      ..lineTo(center.dx - radius * 0.34, center.dy)
      ..close();
    canvas.drawPath(diamond, inner);
  }

  @override
  bool shouldRepaint(covariant _MushafSurahBannerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
