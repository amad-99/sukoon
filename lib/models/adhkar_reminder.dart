import 'dart:convert';

/// What a single reminder is about.
enum AdhkarReminderFocus {
  morning,
  evening,
  afterPrayer,
  custom,
}

/// One user-defined daily reminder: clock time + what to remind about.
class AdhkarReminderSlot {
  const AdhkarReminderSlot({
    required this.id,
    required this.hour,
    required this.minute,
    required this.focus,
    this.customNote = '',
  });

  final String id;
  final int hour;
  final int minute;
  final AdhkarReminderFocus focus;

  /// Free-text note shown in the notification (required for [custom], optional otherwise).
  final String customNote;

  int get totalMinutes => hour * 60 + minute;

  String get timeLabel {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  AdhkarReminderSlot copyWith({
    String? id,
    int? hour,
    int? minute,
    AdhkarReminderFocus? focus,
    String? customNote,
  }) {
    return AdhkarReminderSlot(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      focus: focus ?? this.focus,
      customNote: customNote ?? this.customNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'focus': focus.name,
        'customNote': customNote,
      };

  factory AdhkarReminderSlot.fromJson(Map<String, dynamic> json) {
    final focusName = json['focus'] as String? ?? 'morning';
    final focus = AdhkarReminderFocus.values.firstWhere(
      (f) => f.name == focusName,
      orElse: () => AdhkarReminderFocus.morning,
    );
    return AdhkarReminderSlot(
      id: json['id'] as String? ?? 'r_${json['hour']}_${json['minute']}',
      hour: (json['hour'] as num?)?.toInt().clamp(0, 23) ?? 7,
      minute: (json['minute'] as num?)?.toInt().clamp(0, 59) ?? 0,
      focus: focus,
      customNote: json['customNote'] as String? ?? '',
    );
  }

  static List<AdhkarReminderSlot> defaults() => const [
        AdhkarReminderSlot(
          id: 'default_morning',
          hour: 7,
          minute: 30,
          focus: AdhkarReminderFocus.morning,
        ),
        AdhkarReminderSlot(
          id: 'default_after',
          hour: 12,
          minute: 30,
          focus: AdhkarReminderFocus.afterPrayer,
        ),
        AdhkarReminderSlot(
          id: 'default_evening',
          hour: 17,
          minute: 30,
          focus: AdhkarReminderFocus.evening,
        ),
      ];

  static String encodeList(List<AdhkarReminderSlot> slots) =>
      jsonEncode(slots.map((s) => s.toJson()).toList());

  static List<AdhkarReminderSlot> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return defaults();
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map>()
          .map((e) => AdhkarReminderSlot.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (parsed.isEmpty) return defaults();
      parsed.sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));
      return parsed;
    } catch (_) {
      return defaults();
    }
  }
}
