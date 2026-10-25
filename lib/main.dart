import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/prayer_provider.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final settingsProvider = SettingsProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
        ),
        ChangeNotifierProxyProvider<SettingsProvider, PrayerProvider>(
          create: (context) => PrayerProvider(
            settingsProvider: context.read<SettingsProvider>(),
          ),
          update: (context, settings, previous) =>
              previous ?? PrayerProvider(settingsProvider: settings),
        ),
      ],
      child: const AppBootstrap(),
    ),
  );
}
