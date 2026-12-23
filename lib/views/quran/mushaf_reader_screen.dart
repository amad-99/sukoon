import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/quran_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quran_models.dart';
import '../../theme/app_theme.dart';
import '../../utils/constants.dart';

const _paper = Color(0xFFF7F3E8);
const _ink = Color(0xFF1A1A1A);
const _muted = Color(0xFF6E6A62);
const _bannerInk = Color(0xFF2C2C2C);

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
    final repo = QuranRepository.instance;

    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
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
          final pageNumber = index + 1;
          final surah = repo.surahForPage(pageNumber);
          return _MushafPageView(
            page: repo.page(pageNumber),
            surahName: surah?.arabic ?? '',
            juz: repo.juzForPage(pageNumber),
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
    required this.onCopyVerse,
  });

  final MushafPage page;
  final String surahName;
  final int juz;
  final ValueChanged<String> onCopyVerse;

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final openingPage = page.lines.length < 15;

    return ColoredBox(
      color: _paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  Text(
                    widget.surahName.isEmpty ? '' : 'سورة ${widget.surahName}',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: AppTheme.quranFontFamily,
                      fontSize: 15,
                      color: _muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'الجزء ${_arabicIndic(widget.juz)}',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: AppTheme.quranFontFamily,
                      fontSize: 15,
                      color: _muted,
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
                  final lines = [
                    for (var i = 0; i < page.lines.length; i++)
                      _MushafLineView(
                        line: page.lines[i],
                        fontSize: fontSize,
                        maxWidth: constraints.maxWidth,
                        centerLine: _centerLine(page, i),
                        onCopyVerse: widget.onCopyVerse,
                      ),
                  ];

                  if (openingPage) {
                    return Column(
                      children: [
                        const Spacer(flex: 1),
                        for (final line in lines)
                          SizedBox(height: fontSize * 1.85, child: line),
                        const Spacer(flex: 3),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      for (final line in lines) Expanded(child: line),
                      for (var i = page.lines.length; i < 15; i++)
                        const Expanded(child: SizedBox.shrink()),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Text(
                _arabicIndic(page.number),
                style: const TextStyle(
                  fontFamily: AppTheme.quranFontFamily,
                  fontSize: 14,
                  color: _muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _wordGap = 2.4;
const _markerScale = 1.02;
const _markerGapScale = 0.10;

bool _centerLine(MushafPage page, int index) {
  if (page.number == 1) return true;
  final line = page.lines[index];
  if (!line.isAyah) return true;
  final next = index + 1 < page.lines.length ? page.lines[index + 1] : null;
  if (next != null && next.isHeader) return true;
  if (index == page.lines.length - 1) {
    final lastKey = line.words.isEmpty ? null : line.words.last.verseKey;
    if (lastKey != null) {
      final parts = lastKey.split(':');
      final surah = int.tryParse(parts[0]);
      final ayah = int.tryParse(parts[1]);
      QuranSurah? info;
      for (final surahInfo in QuranRepository.instance.surahs) {
        if (surahInfo.number == surah) info = surahInfo;
      }
      if (info != null && ayah == info.ayahCount) return true;
    }
  }
  return false;
}

double _pageFontSize({
  required MushafPage page,
  required double maxWidth,
  required double maxHeight,
  required bool openingPage,
}) {
  final usableWidth = math.max(0.0, maxWidth - 2);
  final slots = openingPage ? page.lines.length.clamp(1, 15) : 15;
  final maxByHeight = (maxHeight / slots) / (openingPage ? 1.85 : 1.42);
  var hi = math.min(openingPage ? 30.0 : 26.0, maxByHeight);
  var lo = 10.0;
  if (hi < lo) return math.max(11.0, hi);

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
    return _textWidth(line.text, fontSize) + (line.isHeader ? 28 : 0);
  }

  var width = 0.0;
  for (final word in line.words) {
    width += _wordWidth(word.text, fontSize);
  }
  return width;
}

(String, String?) _splitVerseNumber(String raw) {
  final match = RegExp(r'^(.*?)[\s\u00A0]*([٠-٩]+)$').firstMatch(raw.trim());
  if (match == null) return (raw, null);
  return (match.group(1)!.trim(), match.group(2)!);
}

String _arabicIndic(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((d) => digits[int.parse(d)]).join();
}

class _MushafLineView extends StatelessWidget {
  const _MushafLineView({
    required this.line,
    required this.fontSize,
    required this.maxWidth,
    required this.centerLine,
    required this.onCopyVerse,
  });

  final MushafLine line;
  final double fontSize;
  final double maxWidth;
  final bool centerLine;
  final ValueChanged<String> onCopyVerse;

  @override
  Widget build(BuildContext context) {
    if (line.isHeader) {
      return _SurahBanner(title: line.text, fontSize: fontSize);
    }

    if (line.isBasmala) {
      return Center(
        child: Text(
          line.text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: AppTheme.quranFontFamily,
            fontSize: fontSize,
            height: 1.2,
            color: _ink,
          ),
        ),
      );
    }

    final natural = _lineWidth(line, fontSize);
    final justified = centerLine || natural < maxWidth * 0.62
        ? _JustifiedLine(
            words: [for (final word in line.words) word.text],
            fillWidth: false,
          )
        : _justifyAyahLine(
            line: line,
            fontSize: fontSize,
            maxWidth: maxWidth,
          );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Align(
        alignment: justified.fillWidth ? Alignment.center : Alignment.center,
        child: Row(
          mainAxisSize: justified.fillWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: justified.fillWidth
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.center,
          children: [
            for (var i = 0; i < line.words.length; i++)
              GestureDetector(
                onTap: () => onCopyVerse(line.words[i].verseKey),
                onLongPress: () => onCopyVerse(line.words[i].verseKey),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.2),
                  child: _AyahWord(
                    text: justified.words[i],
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

class _SurahBanner extends StatelessWidget {
  const _SurahBanner({required this.title, required this.fontSize});

  final String title;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: CustomPaint(
        painter: const _SurahBannerPainter(),
        child: SizedBox(
          width: double.infinity,
          height: math.max(34.0, fontSize * 1.7),
          child: Center(
            child: Text(
              title,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppTheme.quranFontFamily,
                fontSize: fontSize * 0.92,
                color: _bannerInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahBannerPainter extends CustomPainter {
  const _SurahBannerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(3),
    );
    final stroke = Paint()
      ..color = _bannerInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(outer, stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3, 3, size.width - 6, size.height - 6),
        const Radius.circular(2),
      ),
      stroke..strokeWidth = 0.8,
    );

    final ornament = Paint()
      ..color = _bannerInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final dx in [18.0, size.width - 18.0]) {
      canvas.drawCircle(Offset(dx, size.height / 2), 7.5, ornament);
      canvas.drawCircle(Offset(dx, size.height / 2), 3.2, ornament);
    }

    final fill = Paint()..color = _bannerInk.withValues(alpha: 0.08);
    canvas.drawRect(Rect.fromLTWH(0, 0, 32, size.height), fill);
    canvas.drawRect(Rect.fromLTWH(size.width - 32, 0, 32, size.height), fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _JustifiedLine {
  const _JustifiedLine({required this.words, required this.fillWidth});

  final List<String> words;
  final bool fillWidth;
}

_JustifiedLine _justifyAyahLine({
  required MushafLine line,
  required double fontSize,
  required double maxWidth,
}) {
  final words = [for (final word in line.words) word.text];
  final natural = _lineWidth(line, fontSize);
  if (natural >= maxWidth - 0.5) {
    return _JustifiedLine(words: words, fillWidth: true);
  }

  final stretched = [...words];
  final stretchable = <int>[];
  for (var i = 0; i < stretched.length; i++) {
    final (text, _) = _splitVerseNumber(stretched[i]);
    if (_kashidaInsertIndexes(text).isNotEmpty) stretchable.add(i);
  }

  var width = natural;
  var cursor = 0;
  var added = 0;
  var attempts = 0;
  final usedOnWord = <int, int>{};
  const maxKashida = 48;
  const maxPerWord = 5;
  while (width < maxWidth - 1 &&
      stretchable.isNotEmpty &&
      added < maxKashida &&
      attempts < 96) {
    attempts++;
    final wordIndex = stretchable[cursor % stretchable.length];
    cursor++;
    if ((usedOnWord[wordIndex] ?? 0) >= maxPerWord) {
      if (stretchable.every((i) => (usedOnWord[i] ?? 0) >= maxPerWord)) break;
      continue;
    }
    final (text, number) = _splitVerseNumber(stretched[wordIndex]);
    final indexes = _kashidaInsertIndexes(text);
    if (indexes.isEmpty) continue;
    final insertAt = indexes[(usedOnWord[wordIndex] ?? 0) % indexes.length];
    final nextText = '${text.substring(0, insertAt)}\u0640${text.substring(insertAt)}';
    final nextWord = number == null ? nextText : '$nextText $number';
    final before = _wordWidth(stretched[wordIndex], fontSize);
    final after = _wordWidth(nextWord, fontSize);
    if (after <= before) {
      usedOnWord[wordIndex] = maxPerWord;
      continue;
    }
    if (width + (after - before) > maxWidth + 0.4) break;
    stretched[wordIndex] = nextWord;
    width += after - before;
    usedOnWord[wordIndex] = (usedOnWord[wordIndex] ?? 0) + 1;
    added++;
  }

  return _JustifiedLine(words: stretched, fillWidth: true);
}

double _wordWidth(String raw, double fontSize) {
  final (text, number) = _splitVerseNumber(raw);
  var width = 0.0;
  if (text.isNotEmpty) width += _textWidth(text, fontSize);
  width += _wordGap;
  if (number != null) {
    if (text.isNotEmpty) width += fontSize * _markerGapScale;
    width += fontSize * _markerScale;
  }
  return width;
}

double _textWidth(String text, double fontSize) {
  return (TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: AppTheme.quranFontFamily,
        fontSize: fontSize,
        height: 1.2,
      ),
    ),
    textDirection: TextDirection.rtl,
    maxLines: 1,
  )..layout())
      .width;
}

List<int> _kashidaInsertIndexes(String word) {
  final indexes = <int>[];
  final units = word.codeUnits;
  for (var i = 0; i < units.length; i++) {
    final current = units[i];
    if (!_isArabicLetter(current) || !_connectsToNext(current)) continue;
    var j = i + 1;
    while (j < units.length && _isCombiningMark(units[j])) {
      j++;
    }
    if (j >= units.length) continue;
    final next = units[j];
    if (_isArabicLetter(next) && _connectsToPrev(next)) {
      indexes.add(j);
    }
  }
  return indexes;
}

bool _isArabicLetter(int code) {
  return (code >= 0x0621 && code <= 0x064A) ||
      code == 0x0640 ||
      (code >= 0x066E && code <= 0x06D3) ||
      code == 0x06D5 ||
      code == 0x06EE ||
      code == 0x06EF ||
      code == 0x06FF;
}

bool _isCombiningMark(int code) {
  return (code >= 0x064B && code <= 0x065F) ||
      code == 0x0670 ||
      (code >= 0x06D6 && code <= 0x06ED) ||
      (code >= 0x08D3 && code <= 0x08FF);
}

bool _connectsToNext(int code) {
  const rightJoining = {
    0x0621,
    0x0622,
    0x0623,
    0x0624,
    0x0625,
    0x0627,
    0x0629,
    0x062F,
    0x0630,
    0x0631,
    0x0632,
    0x0648,
    0x0649,
    0x0671,
    0x0672,
    0x0673,
    0x0675,
    0x0690,
    0x06C0,
    0x06D2,
    0x06D3,
  };
  return _isArabicLetter(code) && !rightJoining.contains(code);
}

bool _connectsToPrev(int code) {
  return _isArabicLetter(code) && code != 0x0621;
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
              fontFamily: AppTheme.quranFontFamily,
              fontSize: fontSize,
              height: 1.2,
              color: _ink,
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
    final digitSize = size * (number.length > 2 ? 0.32 : number.length > 1 ? 0.38 : 0.44);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _AyahMarkerPainter(),
        child: Center(
          child: Text(
            number,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.quranFontFamily,
              fontSize: digitSize,
              height: 1,
              color: _ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahMarkerPainter extends CustomPainter {
  const _AyahMarkerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final stroke = Paint()
      ..color = const Color(0xFF5C5C5C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;

    canvas.drawCircle(center, radius - 0.6, Paint()..color = _paper);
    for (var i = 0; i < 12; i++) {
      final angle = (i / 12) * math.pi * 2;
      final petal = Offset(
        center.dx + math.cos(angle) * (radius - 1.7),
        center.dy + math.sin(angle) * (radius - 1.7),
      );
      canvas.drawCircle(petal, radius * 0.16, stroke);
    }
    canvas.drawCircle(center, radius - 2.6, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
