import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dbm/providers/settings_provider.dart';
import 'package:dbm/utils/localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Kinyarwanda is the default language', () async {
    final settings = SettingsProvider();
    await settings.load();

    expect(settings.language, SettingsProvider.kinyarwanda);
    expect(
      DbLocalizations.translate('Total Debt', language: settings.language),
      'Amadeni yose',
    );
  });

  test('language selection persists across provider instances', () async {
    final settings = SettingsProvider();
    await settings.load();
    await settings.setLanguage(SettingsProvider.english);

    final reloaded = SettingsProvider();
    await reloaded.load();

    expect(reloaded.language, SettingsProvider.english);
    expect(
      DbLocalizations.translate('Total Debt', language: reloaded.language),
      'Total Debt',
    );
  });

  test('translations interpolate dynamic values', () {
    expect(
      DbLocalizations.translate(
        'Across {count} customers',
        language: SettingsProvider.kinyarwanda,
        arguments: {'count': 8},
      ),
      'Ku bakiriya 8',
    );
  });

  testWidgets('changing language updates visible text immediately', (
    tester,
  ) async {
    final settings = SettingsProvider();
    await settings.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(body: Text(context.tr('Customers'))),
          ),
        ),
      ),
    );

    expect(find.text('Abakiriya'), findsOneWidget);
    await settings.setLanguage(SettingsProvider.english);
    await tester.pump();
    expect(find.text('Customers'), findsOneWidget);
  });
}
