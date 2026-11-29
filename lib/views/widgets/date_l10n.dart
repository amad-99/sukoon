import 'package:hijri/hijri_calendar.dart';

import '../../l10n/app_localizations.dart';

/// Localized Gregorian + Hijri lines for the home hero.
String formatGregorianDate(AppLocalizations l10n, DateTime date) {
  return l10n.gregorianDateLine(
    _weekday(l10n, date.weekday),
    date.day,
    _gregorianMonth(l10n, date.month),
    date.year,
  );
}

String formatHijriDate(AppLocalizations l10n, DateTime date) {
  final h = HijriCalendar.fromDate(date);
  return l10n.hijriDateLine(
    h.hDay,
    _hijriMonth(l10n, h.hMonth),
    h.hYear,
  );
}

String _weekday(AppLocalizations l10n, int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return l10n.weekdayMonday;
    case DateTime.tuesday:
      return l10n.weekdayTuesday;
    case DateTime.wednesday:
      return l10n.weekdayWednesday;
    case DateTime.thursday:
      return l10n.weekdayThursday;
    case DateTime.friday:
      return l10n.weekdayFriday;
    case DateTime.saturday:
      return l10n.weekdaySaturday;
    case DateTime.sunday:
    default:
      return l10n.weekdaySunday;
  }
}

String _gregorianMonth(AppLocalizations l10n, int month) {
  switch (month) {
    case 1:
      return l10n.monthJanuary;
    case 2:
      return l10n.monthFebruary;
    case 3:
      return l10n.monthMarch;
    case 4:
      return l10n.monthApril;
    case 5:
      return l10n.monthMay;
    case 6:
      return l10n.monthJune;
    case 7:
      return l10n.monthJuly;
    case 8:
      return l10n.monthAugust;
    case 9:
      return l10n.monthSeptember;
    case 10:
      return l10n.monthOctober;
    case 11:
      return l10n.monthNovember;
    case 12:
    default:
      return l10n.monthDecember;
  }
}

String _hijriMonth(AppLocalizations l10n, int month) {
  switch (month) {
    case 1:
      return l10n.hijriMuharram;
    case 2:
      return l10n.hijriSafar;
    case 3:
      return l10n.hijriRabiAwwal;
    case 4:
      return l10n.hijriRabiThani;
    case 5:
      return l10n.hijriJumadaAwwal;
    case 6:
      return l10n.hijriJumadaThani;
    case 7:
      return l10n.hijriRajab;
    case 8:
      return l10n.hijriShaban;
    case 9:
      return l10n.hijriRamadan;
    case 10:
      return l10n.hijriShawwal;
    case 11:
      return l10n.hijriDhulQadah;
    case 12:
    default:
      return l10n.hijriDhulHijjah;
  }
}
