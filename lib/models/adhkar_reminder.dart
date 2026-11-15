import 'dart:convert';

/// How often a custom reminder fires.
enum CustomReminderInterval {
  onceDaily,
  every30Minutes,
  everyHour,
  every2Hours,
}

extension CustomReminderIntervalX on CustomReminderInterval {
  int get stepMinutes => switch (this) {
        CustomReminderInterval.onceDaily => 0,
        CustomReminderInterval.every30Minutes => 30,
        CustomReminderInterval.everyHour => 60,
        CustomReminderInterval.every2Hours => 120,
      };

  bool get isRepeating => this != CustomReminderInterval.onceDaily;
}

/// Fixed daily reminder for morning / evening / after-prayer (not deletable).
class FixedAdhkarReminder {
  const FixedAdhkarReminder({
    this.enabled = true,
    required this.hour,
    required this.minute,
  });

  final bool enabled;
  final int hour;
  final int minute;

  String get timeLabel {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  FixedAdhkarReminder copyWith({bool? enabled, int? hour, int? minute}) {
    return FixedAdhkarReminder(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
      };

  factory FixedAdhkarReminder.fromJson(
    Map<String, dynamic>? json, {
    required int fallbackHour,
    required int fallbackMinute,
  }) {
    if (json == null) {
      return FixedAdhkarReminder(
        hour: fallbackHour,
        minute: fallbackMinute,
      );
    }
    return FixedAdhkarReminder(
      enabled: json['enabled'] as bool? ?? true,
      hour: (json['hour'] as num?)?.toInt().clamp(0, 23) ?? fallbackHour,
      minute: (json['minute'] as num?)?.toInt().clamp(0, 59) ?? fallbackMinute,
    );
  }
}

/// User-created reminder with optional repeating interval.
class CustomAdhkarReminder {
  const CustomAdhkarReminder({
    required this.id,
    this.enabled = true,
    this.note = '',
    this.interval = CustomReminderInterval.onceDaily,
    this.hour = 9,
    this.minute = 0,
    this.endHour = 21,
    this.endMinute = 0,
  });

  final String id;
  final bool enabled;
  final String note;
  final CustomReminderInterval interval;

  /// For [onceDaily]: fire time. For repeating: window start.
  final int hour;
  final int minute;

  /// Window end (repeating only).
  final int endHour;
  final int endMinute;

  String get startLabel {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get endLabel {
    final h = endHour.toString().padLeft(2, '0');
    final m = endMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  CustomAdhkarReminder copyWith({
    String? id,
    bool? enabled,
    String? note,
    CustomReminderInterval? interval,
    int? hour,
    int? minute,
    int? endHour,
    int? endMinute,
  }) {
    return CustomAdhkarReminder(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      note: note ?? this.note,
      interval: interval ?? this.interval,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'enabled': enabled,
        'note': note,
        'interval': interval.name,
        'hour': hour,
        'minute': minute,
        'endHour': endHour,
        'endMinute': endMinute,
      };

  factory CustomAdhkarReminder.fromJson(Map<String, dynamic> json) {
    final intervalName = json['interval'] as String? ?? 'onceDaily';
    final interval = CustomReminderInterval.values.firstWhere(
      (i) => i.name == intervalName,
      orElse: () => CustomReminderInterval.onceDaily,
    );
    return CustomAdhkarReminder(
      id: json['id'] as String? ?? 'c_${DateTime.now().millisecondsSinceEpoch}',
      enabled: json['enabled'] as bool? ?? true,
      note: json['note'] as String? ?? json['customNote'] as String? ?? '',
      interval: interval,
      hour: (json['hour'] as num?)?.toInt().clamp(0, 23) ?? 9,
      minute: (json['minute'] as num?)?.toInt().clamp(0, 59) ?? 0,
      endHour: (json['endHour'] as num?)?.toInt().clamp(0, 23) ?? 21,
      endMinute: (json['endMinute'] as num?)?.toInt().clamp(0, 59) ?? 0,
    );
  }

  /// Expand into concrete daily clock times for local notifications.
  List<({int hour, int minute})> expandDailyTimes({int maxTimes = 48}) {
    if (!enabled) return const [];
    if (!interval.isRepeating) {
      return [(hour: hour, minute: minute)];
    }

    final start = hour * 60 + minute;
    var end = endHour * 60 + endMinute;
    if (end < start) end += 24 * 60;

    final step = interval.stepMinutes;
    if (step <= 0) return [(hour: hour, minute: minute)];

    final out = <({int hour, int minute})>[];
    for (var t = start; t <= end && out.length < maxTimes; t += step) {
      final dayMins = t % (24 * 60);
      out.add((hour: dayMins ~/ 60, minute: dayMins % 60));
    }
    return out;
  }
}

/// Full adhkar reminder configuration.
class AdhkarReminderConfig {
  const AdhkarReminderConfig({
    this.morning = const FixedAdhkarReminder(hour: 7, minute: 30),
    this.evening = const FixedAdhkarReminder(hour: 17, minute: 30),
    this.afterPrayer = const FixedAdhkarReminder(hour: 12, minute: 30),
    this.custom = const [],
  });

  final FixedAdhkarReminder morning;
  final FixedAdhkarReminder evening;
  final FixedAdhkarReminder afterPrayer;
  final List<CustomAdhkarReminder> custom;

  static const maxCustom = 8;

  int get activeCount {
    var n = 0;
    if (morning.enabled) n++;
    if (evening.enabled) n++;
    if (afterPrayer.enabled) n++;
    n += custom.where((c) => c.enabled).length;
    return n;
  }

  AdhkarReminderConfig copyWith({
    FixedAdhkarReminder? morning,
    FixedAdhkarReminder? evening,
    FixedAdhkarReminder? afterPrayer,
    List<CustomAdhkarReminder>? custom,
  }) {
    return AdhkarReminderConfig(
      morning: morning ?? this.morning,
      evening: evening ?? this.evening,
      afterPrayer: afterPrayer ?? this.afterPrayer,
      custom: custom ?? this.custom,
    );
  }

  Map<String, dynamic> toJson() => {
        'version': 2,
        'morning': morning.toJson(),
        'evening': evening.toJson(),
        'afterPrayer': afterPrayer.toJson(),
        'custom': custom.map((c) => c.toJson()).toList(),
      };

  static String encode(AdhkarReminderConfig config) =>
      jsonEncode(config.toJson());

  static AdhkarReminderConfig decode(String? raw) {
    if (raw == null || raw.isEmpty) return const AdhkarReminderConfig();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return _fromLegacyList(decoded);
      }
      if (decoded is! Map) return const AdhkarReminderConfig();
      final json = Map<String, dynamic>.from(decoded);
      if (json['version'] == 2 ||
          json.containsKey('morning') ||
          json.containsKey('custom')) {
        final customRaw = json['custom'] as List<dynamic>? ?? const [];
        return AdhkarReminderConfig(
          morning: FixedAdhkarReminder.fromJson(
            _asMap(json['morning']),
            fallbackHour: 7,
            fallbackMinute: 30,
          ),
          evening: FixedAdhkarReminder.fromJson(
            _asMap(json['evening']),
            fallbackHour: 17,
            fallbackMinute: 30,
          ),
          afterPrayer: FixedAdhkarReminder.fromJson(
            _asMap(json['afterPrayer']),
            fallbackHour: 12,
            fallbackMinute: 30,
          ),
          custom: customRaw
              .whereType<Map>()
              .map((e) => CustomAdhkarReminder.fromJson(Map<String, dynamic>.from(e)))
              .take(maxCustom)
              .toList(growable: false),
        );
      }
      return const AdhkarReminderConfig();
    } catch (_) {
      return const AdhkarReminderConfig();
    }
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  /// Old flat slot list → fixed + custom.
  static AdhkarReminderConfig _fromLegacyList(List<dynamic> list) {
    var morning = const FixedAdhkarReminder(hour: 7, minute: 30, enabled: false);
    var evening =
        const FixedAdhkarReminder(hour: 17, minute: 30, enabled: false);
    var after =
        const FixedAdhkarReminder(hour: 12, minute: 30, enabled: false);
    final custom = <CustomAdhkarReminder>[];

    for (final item in list.whereType<Map>()) {
      final json = Map<String, dynamic>.from(item);
      final focus = json['focus'] as String? ?? '';
      final hour = (json['hour'] as num?)?.toInt() ?? 9;
      final minute = (json['minute'] as num?)?.toInt() ?? 0;
      final note = json['customNote'] as String? ?? '';
      switch (focus) {
        case 'morning':
          morning = FixedAdhkarReminder(
            enabled: true,
            hour: hour,
            minute: minute,
          );
        case 'evening':
          evening = FixedAdhkarReminder(
            enabled: true,
            hour: hour,
            minute: minute,
          );
        case 'afterPrayer':
          after = FixedAdhkarReminder(
            enabled: true,
            hour: hour,
            minute: minute,
          );
        default:
          custom.add(
            CustomAdhkarReminder(
              id: json['id'] as String? ??
                  'legacy_${custom.length}_$hour$minute',
              note: note,
              hour: hour,
              minute: minute,
            ),
          );
      }
    }

    if (!morning.enabled && !evening.enabled && !after.enabled) {
      morning = morning.copyWith(enabled: true);
      evening = evening.copyWith(enabled: true);
      after = after.copyWith(enabled: true);
    }

    return AdhkarReminderConfig(
      morning: morning,
      evening: evening,
      afterPrayer: after,
      custom: custom.take(maxCustom).toList(growable: false),
    );
  }
}
