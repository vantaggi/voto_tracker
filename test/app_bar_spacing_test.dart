import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/screens/settings_page.dart';

import 'home_test_utils.dart';

/// UI-014: nelle Impostazioni dello scrutinio il titolo non deve toccare
/// «Salva» (segnalato da un tester su Pixel 6), con schermi stretti e testo
/// ingrandito. Il titolo, se non ci sta, si accorcia con i puntini.
///
/// Servono i font veri (Bitter e Roboto): con il font dei test, dove ogni
/// lettera è un quadrato, il titolo non ci sta mai e il difetto non compare.
Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  const minGap = 8.0;

  setUpAll(() async {
    await _loadFont('Bitter', [
      'assets/fonts/Bitter-Regular.ttf',
      'assets/fonts/Bitter-SemiBold.ttf',
      'assets/fonts/Bitter-Bold.ttf',
    ]);
    await _loadFont('Roboto', [
      'assets/fonts/Roboto-Regular.ttf',
      'assets/fonts/Roboto-Bold.ttf',
    ]);
  });

  // Il difetto compare solo quando il titolo ci sta per pochi dp: si prova
  // ogni larghezza del telefono da 320 a 599 dp (da 600 è una finestra).
  for (final scale in const [1.0, 1.15, 1.3, 2.0]) {
    testWidgets('spazio tra titolo e Salva, 320-599 dp, testo x$scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({'locale': 'it'});

      Future<void> resize(double width) async {
        final size = Size(width, 900);
        await tester.binding.setSurfaceSize(size);
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        await tester.pumpAndSettle();
      }

      await resize(412);
      await tester.pumpWidget(const VotoTrackerApp());
      await tester.pumpAndSettle();
      await openHomeSettings(tester);
      expect(find.byType(SettingsPage), findsOneWidget);

      for (var width = 320.0; width < 600; width++) {
        await resize(width);
        final title = tester.getRect(find.text('Impostazioni'));
        // La Home resta sotto la pagina (che sale dal basso): solo i
        // pulsanti delle impostazioni.
        final save = tester.getRect(
          find.descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(FilledButton),
          ),
        );
        final close = tester.getRect(find.byType(CloseButton));
        expect(
          save.left - title.right,
          greaterThanOrEqualTo(minGap),
          reason: '${width.toInt()} dp: titolo $title, Salva $save',
        );
        expect(
          title.left,
          greaterThanOrEqualTo(close.right),
          reason: '${width.toInt()} dp: titolo $title, chiudi $close',
        );
        expect(tester.takeException(), isNull);
      }
    });
  }
}
