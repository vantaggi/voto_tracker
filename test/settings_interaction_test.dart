import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/app_settings_page.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/screens/settings_page.dart';

import 'home_test_utils.dart';

/// Impostazioni (S2): pagina sul telefono, finestra sul tablet, contatori,
/// e la Home resta usabile dopo la chiusura.
void main() {
  // Locale di test = en se non diversamente indicato.
  Future<ScrutinyProvider> pumpApp(
    WidgetTester tester,
    Size size, {
    String? locale,
  }) async {
    // MediaQuery segue la vista, non la superficie: si impostano entrambe.
    await tester.binding.setSurfaceSize(size);
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'locale': ?locale});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    return Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
  }

  testWidgets('telefono: pagina intera, chiusura con ×, Home interattiva', (
    tester,
  ) async {
    await pumpApp(tester, const Size(412, 915));
    await openHomeSettings(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 (di|of) 100 ')), findsNWidgets(2));
  });

  testWidgets('tablet: finestra', (tester) async {
    await pumpApp(tester, const Size(1280, 800));
    await openHomeSettings(tester);
    expect(
      find.ancestor(
        of: find.byType(SettingsPage),
        matching: find.byType(Dialog),
      ),
      findsOneWidget,
    );
  });

  testWidgets('i contatori cambiano votanti e candidati, Salva li applica', (
    tester,
  ) async {
    final p = await pumpApp(tester, const Size(412, 915));
    await openHomeSettings(tester);
    // Nessun campo prende il fuoco da solo (niente tastiera all'apertura).
    expect(
      FocusManager.instance.primaryFocus?.context?.widget,
      isNot(isA<EditableText>()),
    );

    await tester.tap(find.byTooltip('Increase Voters'));
    await tester.pump();
    await tester.tap(find.byTooltip('Increase Voters'));
    await tester.pump();
    await tester.tap(find.byTooltip('Decrease Candidates'));
    await tester.pumpAndSettle();
    expect(find.text('102'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byType(SettingsPage), findsNothing);
    expect(p.settings.totalVoters, 102);
    expect(p.settings.participantsCount, 3);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 (di|of) 102 ')), findsNWidgets(2));
  });

  testWidgets('il − dei candidati si ferma al minimo', (tester) async {
    await pumpApp(tester, const Size(412, 915));
    await openHomeSettings(tester);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byTooltip('Decrease Candidates'));
      await tester.pumpAndSettle();
    }
    final minus = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Decrease Candidates'),
        matching: find.byType(IconButton),
      ),
    );
    expect(minus.onPressed, isNull);
  });

  testWidgets('lingua: Impostazioni dell\'app dal menu della Home', (
    tester,
  ) async {
    await pumpApp(tester, const Size(412, 915));
    await tapHomeMenuItem(tester, Icons.tune);
    expect(find.byType(AppSettingsPage), findsOneWidget);

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text("Impostazioni dell'app"), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 di 100 ')), findsNWidgets(2));
  });

  testWidgets('Impostazioni dell\'app dal menu dell\'Archivio', (tester) async {
    await pumpApp(tester, const Size(412, 915), locale: 'it');
    await tester.tap(find.text('Archivio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Altre azioni dell\'archivio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Impostazioni dell'app"));
    await tester.pumpAndSettle();
    expect(find.byType(AppSettingsPage), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('marchio dello studio in fondo (${brightness.name})', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpApp(tester, const Size(412, 915), locale: 'it');
      await tester.tap(find.text('Archivio'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Altre azioni dell\'archivio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Impostazioni dell'app"));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text("un'app di Cioti"), 200);
      expect(find.text('Informazioni'), findsOneWidget);
      final image = tester.widget<Image>(
        find.byWidgetPredicate(
          (w) => w is Image && w.semanticLabel == 'Mad Town Apps',
        ),
      );
      final asset = (image.image as AssetImage).assetName;
      expect(
        asset,
        brightness == Brightness.dark
            ? 'assets/brand/mad_town_apps_su_scuro.png'
            : 'assets/brand/mad_town_apps.png',
      );
    });
  }

  // Controllo UI del 31/12, voci 23-25.
  testWidgets('telefono: la pagina sale dal basso sopra la Home', (
    tester,
  ) async {
    await pumpApp(tester, const Size(412, 915));
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final top = tester.getTopLeft(find.byType(SettingsPage)).dy;
    expect(top, greaterThan(100), reason: 'a metà apertura è ancora in basso');
    expect(
      find.byType(HomePage),
      findsOneWidget,
      reason: 'la Home resta sotto',
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(SettingsPage)).dy, 0);
  });

  testWidgets('la X con modifiche chiede prima di scartarle', (tester) async {
    final p = await pumpApp(tester, const Size(412, 915));
    await openHomeSettings(tester);
    // Senza modifiche si chiude subito.
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);

    await openHomeSettings(tester);
    await tester.tap(find.byTooltip('Increase Voters'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
    expect(p.settings.totalVoters, 100, reason: 'niente salvato');
  });

  testWidgets('Salva applica a pagina chiusa, senza ritardi fissi', (
    tester,
  ) async {
    final p = await pumpApp(tester, const Size(412, 915));
    await openHomeSettings(tester);
    await tester.tap(find.byTooltip('Increase Voters'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(p.settings.totalVoters, 100, reason: 'la pagina si sta chiudendo');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
    expect(p.settings.totalVoters, 101);
  });

  testWidgets('regola di vittoria: riga nome-valore con la spunta', (
    tester,
  ) async {
    await pumpApp(tester, const Size(412, 915), locale: 'it');
    await openHomeSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Regola di vittoria'),
      200,
      scrollable: settingsScrollable,
    );
    expect(find.byType(SegmentedButton<Object>), findsNothing);
    await tester.tap(find.text('Regola di vittoria'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text('Maggioranza assoluta').last);
    await tester.pumpAndSettle();
    expect(find.text('Metà più uno di'), findsOneWidget);
  });
}
