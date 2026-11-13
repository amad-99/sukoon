import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/adhkar_catalog.dart';
import '../../l10n/app_localizations.dart';
import '../../models/adhkar_models.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Scrollable list of adhkar with tap-to-count repeats.
class AdhkarDetailScreen extends StatefulWidget {
  const AdhkarDetailScreen({super.key, required this.category});

  final AdhkarCategory category;

  @override
  State<AdhkarDetailScreen> createState() => _AdhkarDetailScreenState();
}

class _AdhkarDetailScreenState extends State<AdhkarDetailScreen> {
  late final List<AdhkarEntry> _entries;
  late final Map<String, int> _remaining;

  @override
  void initState() {
    super.initState();
    _entries = AdhkarCatalog.forCategory(widget.category);
    _remaining = {
      for (final e in _entries) e.id: e.repeatCount,
    };
  }

  String _title(AppLocalizations l10n) {
    return switch (widget.category) {
      AdhkarCategory.morning => l10n.adhkarMorning,
      AdhkarCategory.evening => l10n.adhkarEvening,
      AdhkarCategory.afterPrayer => l10n.adhkarAfterPrayer,
    };
  }

  void _tap(AdhkarEntry entry) {
    final left = _remaining[entry.id] ?? 0;
    if (left <= 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _remaining[entry.id] = left - 1;
    });
  }

  void _resetAll() {
    setState(() {
      for (final e in _entries) {
        _remaining[e.id] = e.repeatCount;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = context.watch<SettingsProvider>().languageCode;
    final doneCount =
        _entries.where((e) => (_remaining[e.id] ?? 0) <= 0).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title(l10n)),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
        actions: [
          IconButton(
            tooltip: l10n.adhkarReset,
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.adhkarProgress(doneCount, _entries.length),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                  ),
                ),
                Text(
                  l10n.adhkarTapToCount,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: _entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = _entries[index];
                final left = _remaining[entry.id] ?? 0;
                final done = left <= 0;
                return _AdhkarCard(
                  entry: entry,
                  translation: entry.translationFor(lang),
                  remaining: left,
                  done: done,
                  repeatLabel: l10n.adhkarRepeat(entry.repeatCount),
                  onTap: () => _tap(entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AdhkarCard extends StatelessWidget {
  const _AdhkarCard({
    required this.entry,
    required this.translation,
    required this.remaining,
    required this.done,
    required this.repeatLabel,
    required this.onTap,
  });

  final AdhkarEntry entry;
  final String translation;
  final int remaining;
  final bool done;
  final String repeatLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: done
          ? AppColors.secondary.withValues(alpha: 0.35)
          : Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: done ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppTheme.adhkarArabicFontFamily,
                        fontSize: 26,
                        height: 1.85,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _CountBadge(
                    remaining: remaining,
                    total: entry.repeatCount,
                    done: done,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                translation,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    repeatLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (entry.reference.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.reference,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.remaining,
    required this.total,
    required this.done,
  });

  final int remaining;
  final int total;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : AppColors.secondary.withValues(alpha: 0.7),
      ),
      child: done
          ? Icon(Icons.check, color: AppColors.onPrimary, size: 22)
          : Text(
              '$remaining',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: total >= 100 ? 14 : 16,
              ),
            ),
    );
  }
}
