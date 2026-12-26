import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'adhkar/adhkar_screen.dart';
import 'home/home_screen.dart';
import 'qibla/qibla_screen.dart';
import 'quran/quran_screen.dart';
import 'settings/settings_screen.dart';

/// Bottom navigation host for Home, Quran, Adhkar, Qibla, and Settings.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    QuranScreen(),
    AdhkarScreen(),
    QiblaScreen(),
    SettingsScreen(),
  ];

  Future<void> _onBack() async {
    if (_index != 0) {
      setState(() => _index = 0);
      return;
    }

    final l10n = AppLocalizations.of(context);
    final shouldQuit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            // Second back while the quit prompt is open leaves the app.
            Navigator.of(dialogContext).pop(true);
          },
          child: AlertDialog(
            title: Text(l10n.quitTitle),
            content: Text(l10n.quitMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.quitCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.quitConfirm),
              ),
            ],
          ),
        );
      },
    );

    if (shouldQuit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onBack();
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.navGradient),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: l10n.quran,
              ),
              NavigationDestination(
                icon: const Icon(Icons.auto_stories_outlined),
                selectedIcon: const Icon(Icons.auto_stories),
                label: l10n.adhkar,
              ),
              NavigationDestination(
                icon: const Icon(Icons.explore_outlined),
                selectedIcon: const Icon(Icons.explore),
                label: l10n.qibla,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: l10n.settings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
