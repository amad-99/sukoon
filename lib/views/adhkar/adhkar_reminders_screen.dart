import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/adhkar_reminder.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';

/// Fixed morning/evening/after toggles + custom repeating reminders.
class AdhkarRemindersScreen extends StatefulWidget {
  const AdhkarRemindersScreen({super.key});

  @override
  State<AdhkarRemindersScreen> createState() => _AdhkarRemindersScreenState();
}

class _AdhkarRemindersScreenState extends State<AdhkarRemindersScreen> {
  bool _busy = false;

  Future<void> _toggleMaster(SettingsProvider settings, bool value) async {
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

  Future<TimeOfDay?> _pickTime(TimeOfDay initial) {
    return showTimePicker(context: context, initialTime: initial);
  }

  Future<void> _addCustom(SettingsProvider settings) async {
    final customs = settings.settings.adhkarReminderConfig.custom;
    if (customs.length >= AdhkarReminderConfig.maxCustom) return;
    final now = TimeOfDay.now();
    await settings.upsertCustomAdhkarReminder(
      CustomAdhkarReminder(
        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
        hour: now.hour,
        minute: now.minute,
        endHour: (now.hour + 12).clamp(0, 23),
        note: '',
        interval: CustomReminderInterval.onceDaily,
      ),
    );
  }

  String _intervalLabel(AppLocalizations l10n, CustomReminderInterval i) {
    return switch (i) {
      CustomReminderInterval.onceDaily => l10n.adhkarIntervalOnceDaily,
      CustomReminderInterval.every30Minutes => l10n.adhkarIntervalEvery30,
      CustomReminderInterval.everyHour => l10n.adhkarIntervalEveryHour,
      CustomReminderInterval.every2Hours => l10n.adhkarIntervalEvery2Hours,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsProvider>();
    final s = settings.settings;
    final config = s.adhkarReminderConfig;
    final interactive = s.adhkarRemindersEnabled && !_busy;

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
                  ? l10n.adhkarRemindersActive(config.activeCount)
                  : l10n.adhkarRemindersOff,
            ),
            value: s.adhkarRemindersEnabled,
            onChanged:
                _busy ? null : (v) => unawaited(_toggleMaster(settings, v)),
          ),
          const Divider(height: 24),
          _SectionTitle(title: l10n.adhkarFixedReminders),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.adhkarFixedRemindersHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
            ),
          ),
          _FixedReminderTile(
            title: l10n.adhkarMorning,
            reminder: config.morning,
            enabledControls: interactive,
            onToggle: (v) => unawaited(
              settings.updateFixedMorning(config.morning.copyWith(enabled: v)),
            ),
            onPickTime: () async {
              final picked = await _pickTime(
                TimeOfDay(
                  hour: config.morning.hour,
                  minute: config.morning.minute,
                ),
              );
              if (picked == null) return;
              await settings.updateFixedMorning(
                config.morning.copyWith(
                  hour: picked.hour,
                  minute: picked.minute,
                ),
              );
            },
          ),
          _FixedReminderTile(
            title: l10n.adhkarEvening,
            reminder: config.evening,
            enabledControls: interactive,
            onToggle: (v) => unawaited(
              settings.updateFixedEvening(config.evening.copyWith(enabled: v)),
            ),
            onPickTime: () async {
              final picked = await _pickTime(
                TimeOfDay(
                  hour: config.evening.hour,
                  minute: config.evening.minute,
                ),
              );
              if (picked == null) return;
              await settings.updateFixedEvening(
                config.evening.copyWith(
                  hour: picked.hour,
                  minute: picked.minute,
                ),
              );
            },
          ),
          _FixedReminderTile(
            title: l10n.adhkarAfterPrayer,
            reminder: config.afterPrayer,
            enabledControls: interactive,
            onToggle: (v) => unawaited(
              settings.updateFixedAfterPrayer(
                config.afterPrayer.copyWith(enabled: v),
              ),
            ),
            onPickTime: () async {
              final picked = await _pickTime(
                TimeOfDay(
                  hour: config.afterPrayer.hour,
                  minute: config.afterPrayer.minute,
                ),
              );
              if (picked == null) return;
              await settings.updateFixedAfterPrayer(
                config.afterPrayer.copyWith(
                  hour: picked.hour,
                  minute: picked.minute,
                ),
              );
            },
          ),
          const Divider(height: 28),
          _SectionTitle(title: l10n.adhkarCustomReminders),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.adhkarCustomRemindersHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
            ),
          ),
          for (final custom in config.custom)
            _CustomReminderCard(
              reminder: custom,
              enabledControls: interactive,
              intervalLabel: _intervalLabel(l10n, custom.interval),
              noteLabel: l10n.adhkarRemindNote,
              noteHint: l10n.adhkarRemindNoteHint,
              intervalTitle: l10n.adhkarRemindInterval,
              startLabel: l10n.adhkarRemindStartTime,
              endLabel: l10n.adhkarRemindEndTime,
              timeLabel: l10n.adhkarRemindTime,
              intervalOptions: CustomReminderInterval.values
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(_intervalLabel(l10n, i)),
                    ),
                  )
                  .toList(),
              onToggle: (v) => unawaited(
                settings.upsertCustomAdhkarReminder(
                  custom.copyWith(enabled: v),
                ),
              ),
              onIntervalChanged: (i) => unawaited(
                settings.upsertCustomAdhkarReminder(
                  custom.copyWith(interval: i),
                ),
              ),
              onNoteChanged: (note) => unawaited(
                settings.upsertCustomAdhkarReminder(
                  custom.copyWith(note: note),
                  // Typing must stay smooth: save text only, don't rebuild UI
                  // or reschedule every notification on each keystroke.
                  rescheduleNotifications: false,
                  notify: false,
                ),
              ),
              onNoteCommit: (note) => unawaited(
                settings.upsertCustomAdhkarReminder(
                  custom.copyWith(note: note),
                  rescheduleNotifications: true,
                  notify: true,
                ),
              ),
              onPickStart: () async {
                final picked = await _pickTime(
                  TimeOfDay(hour: custom.hour, minute: custom.minute),
                );
                if (picked == null) return;
                await settings.upsertCustomAdhkarReminder(
                  custom.copyWith(hour: picked.hour, minute: picked.minute),
                );
              },
              onPickEnd: () async {
                final picked = await _pickTime(
                  TimeOfDay(hour: custom.endHour, minute: custom.endMinute),
                );
                if (picked == null) return;
                await settings.upsertCustomAdhkarReminder(
                  custom.copyWith(
                    endHour: picked.hour,
                    endMinute: picked.minute,
                  ),
                );
              },
              onDelete: () => unawaited(
                settings.removeCustomAdhkarReminder(custom.id),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: OutlinedButton.icon(
              onPressed: !interactive ||
                      config.custom.length >= AdhkarReminderConfig.maxCustom
                  ? null
                  : () => unawaited(_addCustom(settings)),
              icon: const Icon(Icons.add_alarm),
              label: Text(l10n.adhkarRemindAdd),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _FixedReminderTile extends StatelessWidget {
  const _FixedReminderTile({
    required this.title,
    required this.reminder,
    required this.enabledControls,
    required this.onToggle,
    required this.onPickTime,
  });

  final String title;
  final FixedAdhkarReminder reminder;
  final bool enabledControls;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(reminder.timeLabel),
                value: reminder.enabled,
                onChanged: enabledControls ? onToggle : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: FilledButton.tonalIcon(
                    onPressed: enabledControls && reminder.enabled
                        ? onPickTime
                        : null,
                    icon: const Icon(Icons.schedule),
                    label: Text(reminder.timeLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomReminderCard extends StatefulWidget {
  const _CustomReminderCard({
    required this.reminder,
    required this.enabledControls,
    required this.intervalLabel,
    required this.noteLabel,
    required this.noteHint,
    required this.intervalTitle,
    required this.startLabel,
    required this.endLabel,
    required this.timeLabel,
    required this.intervalOptions,
    required this.onToggle,
    required this.onIntervalChanged,
    required this.onNoteChanged,
    required this.onNoteCommit,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onDelete,
  });

  final CustomAdhkarReminder reminder;
  final bool enabledControls;
  final String intervalLabel;
  final String noteLabel;
  final String noteHint;
  final String intervalTitle;
  final String startLabel;
  final String endLabel;
  final String timeLabel;
  final List<DropdownMenuItem<CustomReminderInterval>> intervalOptions;
  final ValueChanged<bool> onToggle;
  final ValueChanged<CustomReminderInterval> onIntervalChanged;
  final ValueChanged<String> onNoteChanged;
  final ValueChanged<String> onNoteCommit;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onDelete;

  @override
  State<_CustomReminderCard> createState() => _CustomReminderCardState();
}

class _CustomReminderCardState extends State<_CustomReminderCard> {
  late final TextEditingController _noteController;
  late final FocusNode _noteFocus;
  Timer? _debounce;
  bool _editingNote = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.reminder.note);
    _noteFocus = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant _CustomReminderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Never stomp text while the user is typing.
    if (_editingNote || _noteFocus.hasFocus) return;
    if (oldWidget.reminder.id != widget.reminder.id ||
        (oldWidget.reminder.note != widget.reminder.note &&
            widget.reminder.note != _noteController.text)) {
      _noteController.text = widget.reminder.note;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    // Soft-save only — avoid notify/rebuild while this card is leaving the tree.
    widget.onNoteChanged(_noteController.text);
    _noteFocus.removeListener(_onFocusChanged);
    _noteFocus.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_noteFocus.hasFocus) {
      _editingNote = true;
      return;
    }
    _editingNote = false;
    _flushNote(commit: true);
  }

  void _onNoteTyped(String value) {
    _editingNote = true;
    _debounce?.cancel();
    // Soft-save prefs only (no UI rebuild / notification reschedule).
    _debounce = Timer(const Duration(milliseconds: 700), () {
      widget.onNoteChanged(value);
    });
  }

  void _flushNote({required bool commit}) {
    _debounce?.cancel();
    final text = _noteController.text;
    if (commit) {
      widget.onNoteCommit(text);
    } else {
      widget.onNoteChanged(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repeating = widget.reminder.interval.isRepeating;
    final bodyStyle = Theme.of(context).textTheme.bodyMedium;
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
                      widget.intervalLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Switch(
                    value: widget.reminder.enabled,
                    onChanged:
                        widget.enabledControls ? widget.onToggle : null,
                  ),
                  IconButton(
                    onPressed:
                        widget.enabledControls ? widget.onDelete : null,
                    icon: Icon(
                      Icons.delete_outline,
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
              Text(
                widget.noteLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                focusNode: _noteFocus,
                enabled: widget.enabledControls && widget.reminder.enabled,
                maxLines: 2,
                style: bodyStyle,
                onChanged: _onNoteTyped,
                onEditingComplete: () {
                  _flushNote(commit: true);
                  _noteFocus.unfocus();
                },
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: widget.noteHint,
                  hintStyle: bodyStyle?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.intervalTitle,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<CustomReminderInterval>(
                // ignore: deprecated_member_use
                value: widget.reminder.interval,
                items: widget.intervalOptions,
                onChanged: !(widget.enabledControls && widget.reminder.enabled)
                    ? null
                    : (v) {
                        if (v != null) widget.onIntervalChanged(v);
                      },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                repeating ? widget.startLabel : widget.timeLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  onPressed: widget.enabledControls && widget.reminder.enabled
                      ? widget.onPickStart
                      : null,
                  icon: const Icon(Icons.schedule),
                  label: Text(widget.reminder.startLabel),
                ),
              ),
              if (repeating) ...[
                const SizedBox(height: 12),
                Text(
                  widget.endLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    onPressed:
                        widget.enabledControls && widget.reminder.enabled
                            ? widget.onPickEnd
                            : null,
                    icon: const Icon(Icons.event_available),
                    label: Text(widget.reminder.endLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
