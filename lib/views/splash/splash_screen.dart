import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_id.dart';

/// Startup splash: theme Lottie (`navy_splash` / `rose_splash`) + localized app name.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static String lottieFor(AppThemeId themeId) {
    switch (themeId) {
      case AppThemeId.rose:
        return 'assets/lottie/rose_splash.json';
      case AppThemeId.navy:
        return 'assets/lottie/navy_splash.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final themeId = settings.settings.themeId;
    final assetPath = lottieFor(themeId);
    // Prefer l10n once delegates are ready; fall back by language code.
    final name = _localizedName(context, settings.languageCode);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.splashGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: Lottie.asset(
                  assetPath,
                  key: ValueKey(assetPath),
                  fit: BoxFit.contain,
                  repeat: true,
                  // Prefer a lighter decode path on cold start.
                  frameRate: FrameRate(60),
                  options: LottieOptions(enableMergePaths: false),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.onHero,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _localizedName(BuildContext context, String languageCode) {
    try {
      return AppLocalizations.of(context).appName;
    } catch (_) {
      switch (languageCode) {
        case 'ar':
          return 'سُكون';
        case 'ku':
          return 'سوکوون';
        default:
          return 'Sukoon';
      }
    }
  }
}
