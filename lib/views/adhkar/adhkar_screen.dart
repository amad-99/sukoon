import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/adhkar_models.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import 'adhkar_detail_screen.dart';
import 'adhkar_reminders_screen.dart';

/// Hub for morning / evening / after-prayer adhkar and reminder settings.
class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adhkar),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          Text(
            l10n.adhkarSubtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
          ),
          const SizedBox(height: 20),
          _AdhkarSectionCard(
            icon: Icons.wb_sunny_outlined,
            title: l10n.adhkarMorning,
            subtitle: l10n.adhkarMorningHint,
            onTap: () => _openDetail(context, AdhkarCategory.morning),
          ),
          const SizedBox(height: 12),
          _AdhkarSectionCard(
            icon: Icons.nights_stay_outlined,
            title: l10n.adhkarEvening,
            subtitle: l10n.adhkarEveningHint,
            onTap: () => _openDetail(context, AdhkarCategory.evening),
          ),
          const SizedBox(height: 12),
          _AdhkarSectionCard(
            icon: Icons.mosque_outlined,
            title: l10n.adhkarAfterPrayer,
            subtitle: l10n.adhkarAfterPrayerHint,
            onTap: () => _openDetail(context, AdhkarCategory.afterPrayer),
          ),
          const SizedBox(height: 12),
          _AdhkarSectionCard(
            icon: Icons.notifications_active_outlined,
            title: l10n.adhkarReminders,
            subtitle: l10n.adhkarRemindersHint,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AdhkarRemindersScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Consumer<SettingsProvider>(
            builder: (context, settings, _) {
              if (!settings.settings.adhkarRemindersEnabled) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.adhkarRemindersActive(
                    settings.settings.adhkarReminderConfig.activeCount,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, AdhkarCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdhkarDetailScreen(category: category),
      ),
    );
  }
}

class _AdhkarSectionCard extends StatelessWidget {
  const _AdhkarSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.cardHighlightGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.onSurfaceMuted),
            ],
          ),
        ),
      ),
    );
  }
}
