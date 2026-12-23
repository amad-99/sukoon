# Sukoon

Sukoon is an offline Islamic companion app for Android. It shows prayer times, a printed Madani mushaf, adhkar, Qibla, and home-screen widgets, and it can silence or vibrate the phone around salah.

The interface is available in **Kurdish (Sorani)**, **Arabic**, and **English**. Prayer times, Quran pages, city search, and settings all work without an internet connection. The release build does not request internet access.

## Screenshots

| Home | Quran | Mushaf |
| --- | --- | --- |
| ![Home prayer times](docs/screenshots/home.png) | ![Quran surah list](docs/screenshots/quran.png) | ![Madani mushaf page](docs/screenshots/mushaf-page.png) |

| Opening mushaf page | Adhkar | Qibla |
| --- | --- | --- |
| ![Al-Fatiha page](docs/screenshots/mushaf.png) | ![Adhkar categories](docs/screenshots/adhkar.png) | ![Qibla compass](docs/screenshots/qibla.png) |

| Settings | Auto-mute | Mute permission |
| --- | --- | --- |
| ![Language, theme, and location](docs/screenshots/settings.png) | ![Auto-mute switch](docs/screenshots/mute.png) | ![Do Not Disturb permission steps](docs/screenshots/mute-permission.png) |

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

## How to use

1. Install the app and open it. Allow location if you want GPS prayer times and Qibla.
2. On **Home**, check today's prayer times and the countdown to the next prayer.
3. Open **Settings** to choose language, theme, GPS or a city, and Auto-Mute.
4. Open **Quran** to read the mushaf, search, bookmark a page, or tap a verse to copy it.
5. Open **Adhkar** for morning, evening, and after-prayer remembrances, and turn on reminders if you want them.
6. Open **Qibla** and turn the phone until the compass points to the Kaaba.
7. Add the Sukoon widgets from the Android home screen to see the next prayer or today's full timetable.

If GPS is off, pick a city in Settings. Nearby Iraqi towns snap to the nearest city hub so the times match the local timetable.

## How mute and vibrate work

Auto-Mute is for prayer time. When it is on, Sukoon changes the phone ringer around each salah, then puts the previous sound mode back.

### Turn it on
1. Open **Settings**.
2. Turn on **Auto-Mute / Vibrate**.
3. Android asks for Do Not Disturb access. Tap **Allow in this app**, find **Sukoon** in the list, and turn it on.
4. Return to Sukoon. Auto-Mute continues by itself.
5. On some phones, also allow unrestricted battery so mute is not delayed until you open the app.

### Silent or vibrate
- **Silent**: the phone stays silent during the mute window.
- **Vibrate**: the phone vibrates instead of ringing.

Sunrise is not muted. Fajr, Dhuhr, Asr, Maghrib, and Isha are.

### Timing
- **Minutes before Adhan**: mute can start early. `0` means mute starts at Adhan time. You can set up to 60 minutes before.
- **Mute duration**: how long the phone stays silent or vibrating after mute starts. The slider goes up to 2 hours; a custom length can go up to 5 hours.
- **Friday noon**: Jumu'ah can use a separate duration, because Friday prayer is longer.

Example: Dhuhr is 12:04, mute starts 10 minutes before, and duration is 20 minutes. The phone mutes at 11:54 and restores at 12:14.

### What happens on the phone
1. Sukoon saves today's and tomorrow's prayer times and your mute settings.
2. Android alarms fire even if the app is closed.
3. At the start of the window, Sukoon remembers the current ringer mode, then switches to silent or vibrate.
4. A small background service keeps that mode in place until the window ends.
5. At the end, Sukoon restores Normal, Vibrate, or Silent, whichever you had before.
6. After reboot, the saved schedule is armed again.

You can use **Test mute now** in Settings to try this for 15 seconds.

If mute does not start on time, check Do Not Disturb access, exact alarm permission, and battery optimization. Auto-Mute only works on Android.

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
- `docs/screenshots/` — app screenshots used in this README

## Data sources

- Prayer times and locations come from the bundled offline `muslim_data_flutter` database
- Mushaf layout and QCF4 fonts follow the King Fahd Quran Complex Madinah Mushaf 1441 AH print, calligraphy by Uthman Taha
- QCF4 license text is in `third_party/qcf4/LICENSE.txt`
