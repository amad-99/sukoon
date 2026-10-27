import 'dart:async';

import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'quran_prefs.dart';
import 'surah_reader_screen.dart';

/// Offline index of all 114 surahs.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _search = TextEditingController();
  String _query = '';
  int? _lastSurah;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLastSurah());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadLastSurah() async {
    final last = await QuranPrefs.loadLastSurah();
    if (!mounted) return;
    setState(() => _lastSurah = last);
  }

  Future<void> _open(int surahNumber) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(surahNumber: surahNumber),
      ),
    );
    await _loadLastSurah();
  }

  bool _matches(int surahNumber, String query) {
    if (query.isEmpty) return true;
    if ('$surahNumber'.contains(query)) return true;
    if (quran.getSurahNameArabic(surahNumber).contains(query)) return true;
    final folded = query.toLowerCase();
    if (quran.getSurahName(surahNumber).toLowerCase().contains(folded)) {
      return true;
    }
    return quran
        .getSurahNameEnglish(surahNumber)
        .toLowerCase()
        .contains(folded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim();
    final surahs = <int>[
      for (var n = 1; n <= quran.totalSurahCount; n++)
        if (_matches(n, query)) n,
    ];
    final showContinue =
        _lastSurah != null && query.isEmpty && surahs.contains(_lastSurah);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quran),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchSurah,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.92),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: surahs.isEmpty
                ? Center(child: Text(l10n.surahSearchEmpty))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: surahs.length + (showContinue ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (showContinue && index == 0) {
                        return _ContinueCard(
                          surahNumber: _lastSurah!,
                          label: l10n.continueReading,
                          onTap: () => _open(_lastSurah!),
                        );
                      }
                      final surahNumber =
                          surahs[showContinue ? index - 1 : index];
                      return _SurahTile(
                        surahNumber: surahNumber,
                        subtitle: _subtitle(l10n, surahNumber),
                        onTap: () => _open(surahNumber),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _subtitle(AppLocalizations l10n, int surahNumber) {
    final count = l10n.verseCount(quran.getVerseCount(surahNumber));
    final place = revelationLabel(l10n, surahNumber);
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == 'en') {
      return '${quran.getSurahName(surahNumber)} · $count · $place';
    }
    return '$count · $place';
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.surahNumber,
    required this.label,
    required this.onTap,
  });

  final int surahNumber;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.menu_book, color: AppColors.deep),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.onSurfaceMuted,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        quran.getSurahNameArabic(surahNumber),
                        locale: const Locale('ar'),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: quranTextStyle(
                          fontSize: 26,
                          color: AppColors.ink,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.surahNumber,
    required this.subtitle,
    required this.onTap,
  });

  final int surahNumber;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _SurahBadge(number: surahNumber),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      quran.getSurahNameArabic(surahNumber),
                      locale: const Locale('ar'),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: quranTextStyle(
                        fontSize: 28,
                        color: AppColors.ink,
                        height: 1.7,
                      ),
                    ),
                    Text(
                      subtitle,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: AppColors.onSurfaceMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahBadge extends StatelessWidget {
  const _SurahBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: AppColors.deep,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
