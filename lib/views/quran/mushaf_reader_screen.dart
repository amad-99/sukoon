import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/quran_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quran_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';

/// Madani Mushaf reader: swipe pages, 15 lines, tap a verse to copy.
class MushafReaderScreen extends StatefulWidget {
  const MushafReaderScreen({super.key, required this.initialPage});

  final int initialPage;

  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(1, 604);
    _controller = PageController(initialPage: _page - 1);
    _savePage(_page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefLastQuranPage, page);
  }

  Future<void> _copyVerse(String verseKey) async {
    final text = QuranRepository.instance.verseText(verseKey);
    if (text == null || text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: '$text [$verseKey]'));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.quranCopied(verseKey))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = QuranRepository.instance;
    final surah = repo.surahForPage(_page);

    return Scaffold(
      appBar: AppBar(
        title: Text(surah?.arabic ?? l10n.quran),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Text(
                l10n.quranPageJuz(_page, repo.juzForPage(_page)),
                style: TextStyle(color: AppColors.onPrimary),
              ),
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
          setState(() => _page = i + 1);
          _savePage(_page);
        },
        itemBuilder: (context, index) {
          return _MushafPageView(
            page: repo.page(index + 1),
            onCopyVerse: _copyVerse,
            hint: l10n.quranCopyHint,
          );
        },
      ),
    );
  }
}

class _MushafPageView extends StatefulWidget {
  const _MushafPageView({
    required this.page,
    required this.onCopyVerse,
    required this.hint,
  });

  final MushafPage page;
  final ValueChanged<String> onCopyVerse;
  final String hint;

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  @override
  void initState() {
    super.initState();
    // Remeasure once the Arabic font is ready so every line keeps the same size.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final onCopyVerse = widget.onCopyVerse;
    final hint = widget.hint;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.secondary.withValues(alpha: 0.8)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Text(
                hint,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final fontSize = _pageFontSize(
                      page: page,
                      maxWidth: constraints.maxWidth,
                      maxHeight: constraints.maxHeight,
                    );
                    return Column(
                      children: [
                        for (final line in page.lines)
                          Expanded(
                            child: _MushafLineView(
                              line: line,
                              fontSize: fontSize,
                              onCopyVerse: onCopyVerse,
                            ),
                          ),
                        // Keep a 15-line page rhythm even when a page has fewer lines.
                        for (var i = page.lines.length; i < 15; i++)
                          const Expanded(child: SizedBox.shrink()),
                      ],
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${page.number}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _wordGap = 3.0;
const _markerScale = 0.92;
const _markerGapScale = 0.12;

/// One size for the whole page, chosen so the longest line still fits.
double _pageFontSize({
  required MushafPage page,
  required double maxWidth,
  required double maxHeight,
}) {
  final usableWidth = math.max(0.0, maxWidth - 4);
  final maxByHeight = (maxHeight / 15) / 1.28;
  var hi = math.min(24.0, maxByHeight);
  var lo = 8.0;
  if (hi < lo) return math.max(9.0, hi);

  bool fits(double size) {
    for (final line in page.lines) {
      if (_lineWidth(line, size) > usableWidth) return false;
    }
    return true;
  }

  if (fits(hi)) return hi;
  for (var i = 0; i < 14; i++) {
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
  if (line.isHeader || line.isBasmala) {
    final painter = TextPainter(
      text: TextSpan(
        text: line.text,
        style: TextStyle(
          fontFamily: AppTheme.adhkarArabicFontFamily,
          fontSize: fontSize,
          fontWeight: line.isHeader ? FontWeight.w700 : FontWeight.w400,
          height: 1.15,
        ),
      ),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    return painter.width + (line.isHeader ? 20 : 0);
  }

  final style = TextStyle(
    fontFamily: AppTheme.adhkarArabicFontFamily,
    fontSize: fontSize,
    height: 1.15,
  );
  var width = 0.0;
  for (final word in line.words) {
    final (text, number) = _splitVerseNumber(word.text);
    if (text.isNotEmpty) {
      width += (TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout())
          .width;
    }
    width += _wordGap;
    if (number != null) {
      if (text.isNotEmpty) width += fontSize * _markerGapScale;
      width += fontSize * _markerScale;
    }
  }
  return width;
}

/// Splits a trailing ayah number off a mushaf word.
(String, String?) _splitVerseNumber(String raw) {
  final match = RegExp(r'^(.*?)[\s\u00A0]*([٠-٩]+)$').firstMatch(raw.trim());
  if (match == null) return (raw, null);
  final word = match.group(1)!.trim();
  final number = match.group(2)!;
  return (word, number);
}

class _MushafLineView extends StatelessWidget {
  const _MushafLineView({
    required this.line,
    required this.fontSize,
    required this.onCopyVerse,
  });

  final MushafLine line;
  final double fontSize;
  final ValueChanged<String> onCopyVerse;

  @override
  Widget build(BuildContext context) {
    if (line.isHeader) {
      return Center(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            line.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppTheme.adhkarArabicFontFamily,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (line.isBasmala) {
      return Center(
        child: Text(
          line.text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: AppTheme.adhkarArabicFontFamily,
            fontSize: fontSize,
            height: 1.15,
            color: AppColors.onSurface,
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final word in line.words)
              GestureDetector(
                onTap: () => onCopyVerse(word.verseKey),
                onLongPress: () => onCopyVerse(word.verseKey),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: _AyahWord(
                    text: word.text,
                    fontSize: fontSize,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AyahWord extends StatelessWidget {
  const _AyahWord({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (word, number) = _splitVerseNumber(text);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        if (word.isNotEmpty)
          Text(
            word,
            style: TextStyle(
              fontFamily: AppTheme.adhkarArabicFontFamily,
              fontSize: fontSize,
              height: 1.15,
              color: AppColors.onSurface,
            ),
          ),
        if (number != null) ...[
          SizedBox(width: fontSize * _markerGapScale),
          _AyahMarker(number: number, size: fontSize * _markerScale),
        ],
      ],
    );
  }
}

class _AyahMarker extends StatelessWidget {
  const _AyahMarker({required this.number, required this.size});

  final String number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final digitSize = size * (number.length > 2 ? 0.34 : number.length > 1 ? 0.40 : 0.46);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AyahMarkerPainter(
          ring: AppColors.deep,
          inner: AppColors.primary.withValues(alpha: 0.7),
        ),
        child: Center(
          child: Text(
            number,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.adhkarArabicFontFamily,
              fontSize: digitSize,
              height: 1,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahMarkerPainter extends CustomPainter {
  const _AyahMarkerPainter({required this.ring, required this.inner});

  final Color ring;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawCircle(
      center,
      radius - 0.7,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );
    canvas.drawCircle(
      center,
      radius - 2.5,
      Paint()
        ..color = inner
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _AyahMarkerPainter oldDelegate) {
    return ring != oldDelegate.ring || inner != oldDelegate.inner;
  }
}
