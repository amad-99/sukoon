import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../theme/app_colors.dart';

/// Startup splash with Lottie animation (`assets/lottie/loading.json`).
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.assetPath = 'assets/lottie/loading.json',
  });

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.splashGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: Lottie.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  repeat: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sukoon',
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
}
