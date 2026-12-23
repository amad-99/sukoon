import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/quran_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quran_models.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import 'mushaf_reader_screen.dart';

/// Surah index for the Madani Mushaf.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final Future<void> _load;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _load = QuranRepository.instance.ensureLoaded();
    _restoreLastPage();
  }

  Future<void> _restoreLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;
    });
  }

  Future<void> _openPage(int page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MushafReaderScreen(initialPage: page),
      ),
    );
    await _restoreLastPage();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = context.watch<SettingsProvider>().languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quran),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: FutureBuilder<void>(
        future: _load,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text(l10n.quranLoadError));
          }
          final surahs = QuranRepository.instance.surahs;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: surahs.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ContinueCard(
                  page: _lastPage,
                  label: l10n.quranContinue(_lastPage),
                  onTap: () => _openPage(_lastPage),
                );
              }
              final surah = surahs[index - 1];
              return _SurahTile(
                surah: surah,
                languageCode: lang,
                ayahLabel: l10n.quranAyahCount(surah.ayahCount),
                onTap: () => _openPage(surah.page),
              );
            },
          );
        },
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.page,
    required this.label,
    required this.onTap,
  });

  final int page;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.menu_book, color: AppColors.onPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.surah,
    required this.languageCode,
    required this.ayahLabel,
    required this.onTap,
  });

  final QuranSurah surah;
  final String languageCode;
  final String ayahLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.secondary.withValues(alpha: 0.7),
                foregroundColor: AppColors.ink,
                child: Text(
                  '${surah.number}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.nameFor(languageCode),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      ayahLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                surah.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
