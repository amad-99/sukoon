import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/quran_bookmarks.dart';
import '../../data/quran_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quran_models.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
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
  final _searchController = TextEditingController();
  int _lastPage = 1;
  List<int> _bookmarks = const [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load = QuranRepository.instance.ensureLoaded();
    _restoreReadingState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _restoreReadingState() async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = await QuranBookmarks.load();
    if (!mounted) return;
    setState(() {
      _lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;
      _bookmarks = bookmarks;
    });
  }

  Future<void> _openPage(int page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MushafReaderScreen(initialPage: page),
      ),
    );
    await _restoreReadingState();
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

          final searching = _query.trim().isNotEmpty;
          final hits = searching
              ? QuranRepository.instance.search(_query, languageCode: lang)
              : const <QuranSearchHit>[];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.quranSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searching
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.95),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: searching
                    ? _SearchResults(
                        hits: hits,
                        emptyLabel: l10n.quranSearchEmpty,
                        pageLabel: l10n.quranSearchPage,
                        onOpen: _openPage,
                      )
                    : _SurahIndex(
                        lastPage: _lastPage,
                        bookmarks: _bookmarks,
                        languageCode: lang,
                        continueLabel: l10n.quranContinue(_lastPage),
                        bookmarksLabel: l10n.quranBookmarks,
                        emptyBookmarkLabel: l10n.quranBookmarkEmpty,
                        ayahLabelFor: l10n.quranAyahCount,
                        onOpen: _openPage,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SurahIndex extends StatelessWidget {
  const _SurahIndex({
    required this.lastPage,
    required this.bookmarks,
    required this.languageCode,
    required this.continueLabel,
    required this.bookmarksLabel,
    required this.emptyBookmarkLabel,
    required this.ayahLabelFor,
    required this.onOpen,
  });

  final int lastPage;
  final List<int> bookmarks;
  final String languageCode;
  final String continueLabel;
  final String bookmarksLabel;
  final String emptyBookmarkLabel;
  final String Function(int count) ayahLabelFor;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final surahs = QuranRepository.instance.surahs;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: surahs.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _ContinueCard(
            label: continueLabel,
            onTap: () => onOpen(lastPage),
          );
        }
        if (index == 1) {
          return _BookmarkRow(
            title: bookmarksLabel,
            bookmarks: bookmarks,
            emptyLabel: emptyBookmarkLabel,
            languageCode: languageCode,
            onOpen: onOpen,
          );
        }
        final surah = surahs[index - 2];
        return _SurahTile(
          surah: surah,
          languageCode: languageCode,
          ayahLabel: ayahLabelFor(surah.ayahCount),
          onTap: () => onOpen(surah.page),
        );
      },
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.hits,
    required this.emptyLabel,
    required this.pageLabel,
    required this.onOpen,
  });

  final List<QuranSearchHit> hits;
  final String emptyLabel;
  final String Function(int page) pageLabel;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    if (hits.isEmpty) {
      return Center(child: Text(emptyLabel));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: hits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final hit = hits[index];
        return Material(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => onOpen(hit.page),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hit.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      hit.subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppTheme.adhkarArabicFontFamily,
                        fontSize: 20,
                        height: 1.7,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pageLabel(hit.page),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.label,
    required this.onTap,
  });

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

class _BookmarkRow extends StatelessWidget {
  const _BookmarkRow({
    required this.title,
    required this.bookmarks,
    required this.emptyLabel,
    required this.languageCode,
    required this.onOpen,
  });

  final String title;
  final List<int> bookmarks;
  final String emptyLabel;
  final String languageCode;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < QuranBookmarks.maxCount; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _BookmarkCard(
                  page: i < bookmarks.length ? bookmarks[i] : null,
                  emptyLabel: emptyLabel,
                  languageCode: languageCode,
                  onOpen: onOpen,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({
    required this.page,
    required this.emptyLabel,
    required this.languageCode,
    required this.onOpen,
  });

  final int? page;
  final String emptyLabel;
  final String languageCode;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final repo = QuranRepository.instance;
    final surah = page == null ? null : repo.surahForPage(page!);
    return Material(
      color: page == null
          ? Colors.white.withValues(alpha: 0.7)
          : AppColors.secondary.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: page == null ? null : () => onOpen(page!),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            children: [
              Icon(
                page == null ? Icons.bookmark_border : Icons.bookmark,
                color: AppColors.primary,
              ),
              const SizedBox(height: 6),
              Text(
                page == null ? emptyLabel : '$page',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (surah != null)
                Text(
                  surah.nameFor(languageCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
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
