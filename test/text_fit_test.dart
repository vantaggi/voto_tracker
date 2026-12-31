import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/screens/projector_mode_screen.dart';

import 'home_test_utils.dart';

/// Controllo UI del 31/12, voci 1-3: nessuna parola spezzata a metà, né nelle
/// righe dei candidati né nelle impostazioni, su un telefono piccolo e col
/// testo al 200%.
/// Il carattere di prova Ahem ha ogni lettera larga quanto alta, il doppio di
/// Roboto: qui servono le misure vere.
Future<void> _loadRoboto() async {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/artifacts/material_fonts').existsSync()) {
    dir = dir.parent;
  }
  final fonts = '${dir.path}/artifacts/material_fonts';
  for (final family in ['Roboto', 'Bitter']) {
    final loader = FontLoader(family);
    final files = family == 'Roboto'
        ? ['$fonts/Roboto-Regular.ttf', '$fonts/Roboto-Medium.ttf']
        : ['assets/fonts/Bitter-Regular.ttf', 'assets/fonts/Bitter-Bold.ttf'];
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.view(File(f).readAsBytesSync().buffer)),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadRoboto);

  const names = ['Maria Teresa Bianchi Esposito', 'Alessandro Esposito'];

  Future<ScrutinyProvider> pump(
    WidgetTester tester,
    Size size, {
    double textScale = 2,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    p.updateSettings(Settings(totalVoters: 300));
    p.renameCandidate(0, names[0]);
    p.renameCandidate(1, names[1]);
    p.vote(1);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    return p;
  }

  /// Le parole di [words] che, dove compaiono, finiscono su due righe.
  List<String> splitWords(WidgetTester tester, List<String> words) {
    final broken = <String>[];
    for (final element in find.byType(RichText).evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      for (final w in words) {
        final at = text.indexOf(w);
        if (at < 0) continue;
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + w.length),
        );
        final tops = boxes.map((b) => b.top.round()).toSet();
        // Una parola accorciata coi puntini non ha box per la parte tagliata:
        // conta solo se compare davvero su due righe diverse.
        if (tops.length > 1) broken.add('$w in «$text»');
      }
    }
    return broken;
  }

  testWidgets('nomi lunghi a 320 dp col testo al 200%', (tester) async {
    await pump(tester, const Size(320, 640));
    expect(splitWords(tester, ['Alessandro', 'Esposito', 'Teresa']), isEmpty);
  });

  // BUG-026: il proiettore tenuto in verticale spezzava i nomi ("Candida-te").
  for (final (label, size, scale) in [
    ('320 dp', const Size(320, 640), 1.0),
    ('320 dp col testo al 200%', const Size(320, 640), 2.0),
    ('360 dp col testo al 200%', const Size(360, 780), 2.0),
  ]) {
    testWidgets('proiettore in verticale, $label', (tester) async {
      await pump(tester, size, textScale: scale);
      await openHomeProjector(tester);
      expect(find.byType(ProjectorModeScreen), findsOneWidget);
      expect(
        splitWords(tester, ['Alessandro', 'Esposito', 'Maria', 'Teresa']),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('impostazioni col testo al 200%', (tester) async {
    await pump(tester, const Size(360, 780));
    await openHomeSettings(tester);
    expect(splitWords(tester, ['Votanti', 'Candidati', 'Almeno']), isEmpty);
  });
}
