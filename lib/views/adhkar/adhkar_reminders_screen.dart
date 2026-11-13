import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/adhkar_reminder.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';

/// Build custom daily reminders: each has its own time and focus.
class AdhkarRemindersScreen extends StatefulWidget {
  const AdhkarRemindersScreen({super.key});

  @override
  State<AdhkarRemindersScreen> createState() => _AdhkarRemindersScreenState();
}

class _AdhkarRemindersScreenState extends State<AdhkarRemindersScreen> {
  bool _busy = false;

  Future<void> _toggleEnabled(SettingsProvider settings, bool value) async {
    setState(() => _busy = true);
    try {
      if (value) {
        final notified = await Permission.notification.request();
        final granted =
            await settings.adhkarNotifications.requestPermission();
        if (!notified.isGranted && !granted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).adhkarPermissionNeeded),
            ),
          );
          return;
        }
      }
      await settings.setAdhkarRemindersEnabled(value);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? l10n.adhkarRemindersSaved : l10n.adhkarRemindersOff,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime(
    SettingsProvider settings,
    AdhkarReminderSlot slot,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: slot.hour, minute: slot.minute),
    );
    if (picked == null) return;
    await settings.upsertAdhkarReminder(
      slot.copyWith(hour: picked.hour, minute: picked.minute),
    );
  }

  Future<void> _addReminder(SettingsProvider settings) async {
    final slots = settings.settings.effectiveAdhkarReminders;
    if (slots.length >= 12) return;
    final now = TimeOfDay.now();
    final id = 'r_${DateTime.now().millisecondsSinceEpoch}';
    await settings.upsertAdhkarReminder(
      AdhkarReminderSlot(
        id: id,
        hour: now.hour,
        minute: now.minute,
        focus: AdhkarReminderFocus.morning,
      ),
    );
  }

  String _focusLabel(AppLocalizations l10n, AdhkarReminderFocus focus) {
    return switch (focus) {
      AdhkarReminderFocus.morning => l10n.adhkarMorning,
      AdhkarReminderFocus.evening => l10n.adhkarEvening,
      AdhkarReminderFocus.afterPrayer => l10n.adhkarAfterPrayer,
      AdhkarReminderFocus.custom => l10n.adhkarRemindCustom,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final s = settings.settings;
    final slots = s.effectiveAdhkarReminders;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adhkarReminders),
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.adhkarRemindersDescription,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.adhkarRemindersEnable),
            subtitle: Text(
              s.adhkarRemindersEnabled
                  ? l10n.adhkarRemindersActive(slots.length)
                  : l10n.adhkarRemindersOff,
            ),
            value: s.adhkarRemindersEnabled,
            onChanged: _busy
                ? null
                : (v) => unawaited(_toggleEnabled(settings, v)),
          ),
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l10n.adhkarRemindSchedule,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              l10n.adhkarRemindScheduleHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
            ),
          ),
          for (final slot in slots)
            _ReminderCard(
              slot: slot,
              enabled: s.adhkarRemindersEnabled && !_busy,
              canDelete: slots.length > 1,
              focusLabel: _focusLabel(l10n, slot.focus),
              noteHint: l10n.adhkarRemindNoteHint,
              timeLabel: l10n.adhkarRemindTime,
              aboutLabel: l10n.adhkarRemindAbout,
              noteLabel: l10n.adhkarRemindNote,
              onPickTime: () => unawaited(_pickTime(settings, slot)),
              onFocusChanged: (focus) => unawaited(
                settings.upsertAdhkarReminder(slot.copyWith(focus: focus)),
              ),
              onNoteChanged: (note) => unawaited(
                settings.upsertAdhkarReminder(slot.copyWith(customNote: note)),
              ),
              onDelete: () => unawaited(settings.removeAdhkarReminder(slot.id)),
              focusOptions: AdhkarReminderFocus.values
                  .map(
                    (f) => DropdownMenuItem(
                      value: f,
                      child: Text(_focusLabel(l10n, f)),
                    ),
                  )
                  .toList(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: OutlinedButton.icon(
              onPressed: !s.adhkarRemindersEnabled ||
                      _busy ||
                      slots.length >= 12
                  ? null
                  : () => unawaited(_addReminder(settings)),
              icon: const Icon(Icons.add_alarm),
              label: Text(l10n.adhkarRemindAdd),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatefulWidget {
  const _ReminderCard({
    required this.slot,
    required this.enabled,
    required this.canDelete,
    required this.focusLabel,
    required this.noteHint,
    required this.timeLabel,
    required this.aboutLabel,
    required this.noteLabel,
    required this.onPickTime,
    required this.onFocusChanged,
    required this.onNoteChanged,
    required this.onDelete,
    required this.focusOptions,
  });

  final AdhkarReminderSlot slot;
  final bool enabled;
  final bool canDelete;
  final String focusLabel;
  final String noteHint;
  final String timeLabel;
  final String aboutLabel;
  final String noteLabel;
  final VoidCallback onPickTime;
  final ValueChanged<AdhkarReminderFocus> onFocusChanged;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onDelete;
  final List<DropdownMenuItem<AdhkarReminderFocus>> focusOptions;

  @override
  State<_ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends State<_ReminderCard> {
  late final TextEditingController _noteController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.slot.customNote);
  }

  @override
  void didUpdateWidget(covariant _ReminderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.id != widget.slot.id ||
        (oldWidget.slot.customNote != widget.slot.customNote &&
            widget.slot.customNote != _noteController.text)) {
      _noteController.text = widget.slot.customNote;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  void _onNoteTyped(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      widget.onNoteChanged(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.focusLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  if (widget.canDelete)
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: widget.enabled ? widget.onDelete : null,
                      icon: Icon(Icons.delete_outline, color: AppColors.onSurfaceMuted),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.timeLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  onPressed: widget.enabled ? widget.onPickTime : null,
                  icon: const Icon(Icons.schedule),
                  label: Text(widget.slot.timeLabel),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.aboutLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<AdhkarReminderFocus>(
                // ignore: deprecated_member_use
                value: widget.slot.focus,
                items: widget.focusOptions,
                onChanged: !widget.enabled
                    ? null
                    : (v) {
                        if (v != null) widget.onFocusChanged(v);
                      },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.noteLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                enabled: widget.enabled,
                maxLines: 2,
                onChanged: _onNoteTyped,
                decoration: InputDecoration(
                  hintText: widget.noteHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
