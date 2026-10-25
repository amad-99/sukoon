import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sukoon/app.dart';
import 'package:sukoon/providers/prayer_provider.dart';
import 'package:sukoon/providers/settings_provider.dart';

void main() {
  testWidgets('Sukoon app boots with providers', (tester) async {
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(
            create: (_) => PrayerProvider(settingsProvider: settings),
          ),
        ],
        child: const SukoonApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(SukoonApp), findsOneWidget);
  });
}
