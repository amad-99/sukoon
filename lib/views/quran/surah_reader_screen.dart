import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran/quran.dart' as quran;

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'quran_prefs.dart';

/// Full offline reader for one surah. Arabic text is selectable and copiable.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({super.key, required this.surahNumber});

  final int surahNumber;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  double _fontSize = QuranPrefs.defaultFontSize;

  @override
  void initState() {
    super.initState();
    unawaited(_prepare());
  }

  Future<void> _prepare() async {
    final size = await QuranPrefs.loadFontSize();
    await QuranPrefs.saveLastSurah(widget.surahNumber);
    if (!mounted) return;
    setState(() => _fontSize = size);
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).copied),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openFontSize() {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        var size = _fontSize;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.fontSize,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    quran.getVerse(1, 1),
                    locale: const Locale('ar'),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: quranTextStyle(
                      fontSize: size,
                      color: AppColors.ink,
                    ),
                  ),
                  Slider(
                    min: QuranPrefs.minFontSize,
                    max: QuranPrefs.maxFontSize,
                    value: size,
                    onChanged: (value) {
                      setSheetState(() => size = value);
                      setState(() => _fontSize = value);
                    },
                    onChangeEnd: (value) {
                      unawaited(QuranPrefs.saveFontSize(value));
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _goTo(int surahNumber) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(surahNumber: surahNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final surahNumber = widget.surahNumber;
    final verseCount = quran.getVerseCount(surahNumber);
    final headerBasmala = showsBasmala(surahNumber);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              quran.getSurahNameArabic(surahNumber),
              locale: const Locale('ar'),
              style: quranTextStyle(
                fontSize: 24,
                color: AppColors.onHero,
                height: 1.5,
              ),
            ),
            Text(
              '${l10n.verseCount(verseCount)} · ${revelationLabel(l10n, surahNumber)}',
              style: TextStyle(
                color: AppColors.onHero.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        toolbarHeight: 84,
        foregroundColor: AppColors.onHero,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
        actions: [
          IconButton(
            tooltip: l10n.fontSize,
            onPressed: _openFontSize,
            icon: const Icon(Icons.format_size),
          ),
          IconButton(
            tooltip: l10n.copySurah,
            onPressed: () => _copy(surahPlainText(surahNumber)),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 28),
        itemCount: verseCount + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return headerBasmala
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: SelectableText.rich(
                      TextSpan(
                        text: quran.getVerse(1, 1),
                        locale: const Locale('ar'),
                        style: quranTextStyle(
                          fontSize: _fontSize + 2,
                          color: AppColors.ink,
                        ),
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox(height: 8);
          }
          if (index == verseCount + 1) {
            return _SurahPager(
              previousLabel: l10n.previousSurah,
              nextLabel: l10n.nextSurah,
              onPrevious: surahNumber > 1
                  ? () => _goTo(surahNumber - 1)
                  : null,
              onNext: surahNumber < quran.totalSurahCount
                  ? () => _goTo(surahNumber + 1)
                  : null,
            );
          }

          final verseNumber = index;
          final text = ayahText(surahNumber, verseNumber);
          final sajdah = quran.isSajdahVerse(surahNumber, verseNumber);
          return _AyahBlock(
            text: text,
            fontSize: _fontSize,
            sajdahLabel: sajdah ? l10n.sajdah : null,
            copyTooltip: l10n.copyAyah,
            onCopy: () => _copy(text),
          );
        },
      ),
    );
  }
}

class _AyahBlock extends StatelessWidget {
  const _AyahBlock({
    required this.text,
    required this.fontSize,
    required this.copyTooltip,
    required this.onCopy,
    this.sajdahLabel,
  });

  final String text;
  final double fontSize;
  final String copyTooltip;
  final VoidCallback onCopy;
  final String? sajdahLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.85),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SelectableText.rich(
                      TextSpan(
                        text: text,
                        locale: const Locale('ar'),
                        style: quranTextStyle(
                          fontSize: fontSize,
                          color: AppColors.ink,
                        ),
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  IconButton(
                    tooltip: copyTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: onCopy,
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (sajdahLabel != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '۩  $sajdahLabel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.deep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SurahPager extends StatelessWidget {
  const _SurahPager({
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onPrevious,
              child: Text(previousLabel, textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton(
              onPressed: onNext,
              child: Text(nextLabel, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}
