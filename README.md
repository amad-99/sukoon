# Sukoon

Sukoon is an offline Islamic companion app for Android. It shows prayer times, a printed Madani mushaf, adhkar, Qibla, and home-screen widgets, and it can silence or vibrate the phone around salah.

The interface is available in **Kurdish (Sorani)**, **Arabic**, and **English**. Prayer times, Quran pages, city search, and settings all work without an internet connection. The release build does not request internet access.

## Features

### Prayer times
- Daily Fajr, sunrise, Dhuhr, Asr, Maghrib, and Isha times, with a countdown to the next prayer
- Gregorian and Hijri dates
- GPS location, or a city chosen from the offline city list
- Nearby Iraqi towns use the timetable of the nearest Iraqi city hub, so places such as Tasluja follow Sulaymaniyah
- Cities with a fixed timetable use that table; other places are calculated with the Muslim World League method

### Auto-mute
- Automatically switch the phone to silent or vibrate around prayer times
- Choose how many minutes before Adhan mute starts, and how long it lasts
- Friday noon (Jumu'ah) can use its own mute duration
- After the mute period, Sukoon restores the previous sound mode
- Mute and widgets keep working after reboot, including when the app is closed

### Quran
- Full Madani mushaf, 604 pages, in the KFGQPC V4 1441H print layout
- Cream page, 15 lines on standard pages, with the opening pages laid out as in the printed mushaf
- Verse text and Bismillah stay black; surah name, header, footer, verse numbers, and page number follow the app theme
- Tap a verse to copy it
- Search by surah name, verse text, verse key such as `2:255`, or page number
- Continue from the last page, and save up to 3 bookmarks

### Adhkar
- Morning, evening, and after-prayer remembrances, with Arabic text, translation, tap counters, and references
- Optional reminders for morning, evening, and after prayer
- Custom reminders that can run once a day, every 30 minutes, every hour, or every 2 hours

### Qibla
- Compass pointing toward the Kaaba, using the phone's location and compass sensor

### Home-screen widgets
- Next prayer and remaining time
- Today's full prayer timetable

### Appearance
- Navy and rose themes
- Kurdish, Arabic, and English, with right-to-left layout for Kurdish and Arabic

## Requirements

- Flutter 3.50 or compatible
- Android device or emulator
- Location permission for GPS prayer times and Qibla
- Do Not Disturb access if Auto-Mute is enabled
- Notification permission for adhkar reminders

## Run

```bash
flutter pub get
flutter run
```

## Release APK

```bash
flutter build apk --release --target-platform android-arm64 --obfuscate --split-debug-info=./debug-info --tree-shake-icons
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Project layout

- `lib/` — Flutter app: prayer times, Quran, adhkar, Qibla, and settings
- `android/` — widgets, mute scheduling, and background prayer guard
- `assets/quran/` — mushaf layout, verse text, and QCF4 page fonts
- `packages/muslim_data_flutter/` — offline prayer-time and location database

## Data sources

- Prayer times and locations come from the bundled offline `muslim_data_flutter` database
- Mushaf layout and QCF4 fonts follow the King Fahd Quran Complex Madinah Mushaf 1441 AH print, calligraphy by Uthman Taha
- QCF4 license text is in `third_party/qcf4/LICENSE.txt`
