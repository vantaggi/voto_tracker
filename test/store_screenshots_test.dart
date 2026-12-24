import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/ballot_reading_screen.dart';
import 'package:voto_tracker/screens/home_page.dart';

/// Screenshot per la scheda del Play Store (1080 x 2340, 9:19,5), con i font
/// veri e le ombre. Non fanno parte della suite: girano solo su Linux e solo
/// se richiesti esplicitamente.
///
/// Rigenera con:
///   flutter test --update-goldens --dart-define=STORE_SHOTS=true \
///     test/store_screenshots_test.dart
/// I PNG finiscono in `store/screenshots/`.
const _enabled = bool.fromEnvironment('STORE_SHOTS');

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// Cartella dei font Material dentro l'SDK Flutter che sta eseguendo i test:
/// risale dall'eseguibile (dart o flutter_tester) fino a `bin/cache`.
String _materialFontsDir() {
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    final fonts = Directory('${dir.path}/artifacts/material_fonts');
    if (fonts.existsSync()) return '${fonts.path}/';
    dir = dir.parent;
  }
  throw StateError('Font Material non trovati nell\'SDK Flutter');
}

const _names = ['Giulia Rossi', 'Marco Bianchi', 'Sara Verdi', 'Luca Neri'];

Future<ScrutinyProvider> _start(
  WidgetTester tester, {
  required Brightness brightness,
}) async {
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.binding.setSurfaceSize(const Size(360, 780));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'locale': 'it'});
  await tester.pumpWidget(const VotoTrackerApp());
  await tester.pumpAndSettle();
  return Provider.of<ScrutinyProvider>(
    tester.element(find.byType(HomePage)),
    listen: false,
  );
}

Future<void> _fill(
  WidgetTester tester,
  ScrutinyProvider p, {
  required int total,
  required List<int> votes,
  String title = 'Rappresentanti 3ª B',
}) async {
  p.updateSettings(Settings(totalVoters: total));
  await p.renameScrutiny(p.currentScrutinyId!, title);
  for (var i = 0; i < _names.length; i++) {
    p.renameCandidate(i, _names[i]);
  }
  for (final i in votes) {
    p.vote(i);
  }
  // Lascia sparire la barra "Annulla" prima dello scatto.
  await tester.pumpAndSettle(const Duration(seconds: 6));
}

Future<void> _shot(WidgetTester tester, String name) => expectLater(
  find.byType(VotoTrackerApp),
  matchesGoldenFile('../store/screenshots/$name.png'),
);

const _inCorso = [0, 1, 2, 1, 3, 0, 1, 4, 1, 1, 0, 1, 2];
const _eletto = [0, 1, 1, 2, 1, 3, 1, 0, 1, 4, 1, 1];

void main() {
  final skip = !_enabled || !Platform.isLinux;

  setUpAll(() async {
    if (skip) return;
    final dir = _materialFontsDir();
    final roboto = [
      '${dir}Roboto-Regular.ttf',
      '${dir}Roboto-Medium.ttf',
      '${dir}Roboto-Bold.ttf',
    ];
    await _loadFont('Roboto', roboto);
    await _loadFont('MaterialIcons', ['${dir}MaterialIcons-Regular.otf']);
    await _loadFont('Bitter', [
      'assets/fonts/Bitter-Regular.ttf',
      'assets/fonts/Bitter-SemiBold.ttf',
      'assets/fonts/Bitter-Bold.ttf',
    ]);
  });

  testWidgets('01_in_corso', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.light);
    await _fill(tester, p, total: 30, votes: _inCorso);
    await _shot(tester, '01_in_corso');
  });

  testWidgets('02_eletto', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.light);
    await _fill(tester, p, total: 12, votes: _eletto);
    await _shot(tester, '02_eletto');
  });

  testWidgets('03_lettura_schede', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.light);
    await _fill(tester, p, total: 30, votes: _inCorso);
    await tester.tap(find.byIcon(Icons.ballot_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(BallotReadingScreen), findsOneWidget);
    await _shot(tester, '03_lettura_schede');
  });

  testWidgets('04_archivio', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.light);
    await _fill(tester, p, total: 12, votes: _eletto);
    await p.newScrutiny();
    await _fill(
      tester,
      p,
      total: 30,
      votes: _inCorso,
      title: 'Consiglio d\'istituto',
    );
    await tester.tap(find.byIcon(Icons.inventory_2_outlined).first);
    await tester.pumpAndSettle();
    await _shot(tester, '04_archivio');
  });

  testWidgets('05_condividi', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.light);
    await _fill(tester, p, total: 12, votes: _eletto);
    await tester.tap(find.byIcon(Icons.ios_share).first);
    await tester.pumpAndSettle();
    await _shot(tester, '05_condividi');
  });

  testWidgets('06_scuro', skip: skip, (tester) async {
    final p = await _start(tester, brightness: Brightness.dark);
    await _fill(tester, p, total: 30, votes: _inCorso);
    await _shot(tester, '06_scuro');
  });
}
