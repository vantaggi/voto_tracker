import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/appearance_provider.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/app_settings_page.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/services/app_haptics.dart';

/// Impostazioni dell'app (controllo UI, voci 7, 8, 17): tema Automatico /
/// Chiaro / Scuro, sezione Dati, interruttore della vibrazione.
void main() {
  tearDown(() => AppHaptics.enabled = true);

  Future<void> openApp(WidgetTester tester, Map<String, Object> prefs) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it', ...prefs});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
  }

  Future<void> openAppSettings(WidgetTester tester) async {
    AppSettingsPage.open(tester.element(find.byType(HomePage)));
    await tester.pumpAndSettle();
  }

  ThemeMode themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  test('il tema parte da Automatico e la scelta resta', () async {
    SharedPreferences.setMockInitialValues({});
    final p = AppearanceProvider();
    await Future<void>.delayed(Duration.zero);
    expect(p.themeMode, ThemeMode.system);
    await p.setThemeMode(ThemeMode.dark);
    final reloaded = AppearanceProvider();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(reloaded.themeMode, ThemeMode.dark);
  });

  testWidgets('scegliere Scuro cambia il tema dell\'app', (tester) async {
    await openApp(tester, {});
    expect(themeMode(tester), ThemeMode.system);
    // Col testo ad alto contrasto del telefono l'app usa i suoi temi più
    // marcati (voce 22).
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.highContrastTheme, isNotNull);
    expect(app.highContrastDarkTheme, isNotNull);
    await openAppSettings(tester);
    expect(find.text('Automatico'), findsOneWidget);
    await tester.tap(find.text('Scuro'));
    await tester.pumpAndSettle();
    expect(themeMode(tester), ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
  });

  testWidgets('la sezione Dati dice dove stanno e offre la copia', (
    tester,
  ) async {
    await openApp(tester, {});
    await openAppSettings(tester);
    await tester.scrollUntilVisible(find.text('Importa da file'), 200);
    expect(find.text('Dati'), findsOneWidget);
    expect(find.textContaining('solo su questo telefono'), findsOneWidget);
    expect(find.text('Esporta archivio'), findsOneWidget);
  });

  testWidgets('con la vibrazione spenta il + non vibra', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add('vibrate');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await openApp(tester, {'haptics': false});
    expect(AppHaptics.enabled, isFalse);
    Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    ).updateSettings(Settings(totalVoters: 9));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(calls, isEmpty);

    await openAppSettings(tester);
    await tester.scrollUntilVisible(find.text('Vibrazione'), 200);
    await tester.tap(find.text('Vibrazione'));
    await tester.pumpAndSettle();
    expect(AppHaptics.enabled, isTrue);
  });

  testWidgets('l\'ultimo voto dà due impulsi', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add('vibrate');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await openApp(tester, {});
    Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    ).updateSettings(Settings(totalVoters: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(calls, hasLength(1));
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(calls, hasLength(3), reason: 'uno + due a scrutinio completo');
  });
}
