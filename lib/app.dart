import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'l10n/fallback_localizations.dart';
import 'providers/prayer_provider.dart';
import 'providers/settings_provider.dart';
import 'theme/app_theme.dart';
import 'views/main_shell.dart';
import 'views/splash/splash_screen.dart';

class SukoonApp extends StatelessWidget {
  const SukoonApp({super.key, this.showSplash = false});

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final locale = Locale(settings.languageCode);
    final isRtl = settings.isRtl;

    return MaterialApp(
      title: 'Sukoon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forId(
        settings.settings.themeId,
        languageCode: settings.languageCode,
      ),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: showSplash
          ? const SplashScreen()
          : settings.isLoaded
              ? const MainShell()
              : const SplashScreen(),
    );
  }
}

/// Root bootstrap: splash → load prefs/prayer → home.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap>
    with WidgetsBindingObserver {
  bool _ready = false;
  /// Brief brand beat if data loads instantly; never pad when load is slow.
  static const _minSplash = Duration(milliseconds: 280);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_bootstrap());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_ready) return;
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(context.read<PrayerProvider>().onAppResumed());
      });
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      context.read<PrayerProvider>().onAppPaused();
    }
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    final settings = context.read<SettingsProvider>();
    await settings.load();
    if (!mounted) return;

    // Stay on splash until prayer times are ready for the home screen.
    await context.read<PrayerProvider>().init();
    if (!mounted) return;

    final elapsed = DateTime.now().difference(started);
    if (elapsed < _minSplash) {
      await Future<void>.delayed(_minSplash - elapsed);
    }
    if (!mounted) return;
    setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    return SukoonApp(showSplash: !_ready);
  }
}
