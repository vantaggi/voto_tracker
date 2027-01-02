import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/screens/settings_page.dart';

/// ONB-001: a scrutinio vuoto il riepilogo dice candidati e schede con
/// "Cambia", e i nomi predefiniti dicono "Dai un nome". Al primo voto
/// spariscono senza spostare i + e i −; tornano se Annulla riporta a zero.
void main() {
  Future<ScrutinyProvider> pumpHome(
    WidgetTester tester, {
    Size size = const Size(360, 740),
    double textScale = 1,
    String locale = 'it',
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'locale': locale});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    p.updateSettings(Settings(totalVoters: 30));
    await tester.pumpAndSettle();
    return p;
  }

  List<Offset> buttonCenters(WidgetTester tester) => [
    for (final icon in [Icons.add, Icons.remove])
      ...tester
          .widgetList(find.byIcon(icon))
          .map((w) => tester.getCenter(find.byWidget(w))),
  ];

  final setupRow = find.byKey(const ValueKey('setupRow'));
  final hint = find.byKey(const ValueKey('nameHint'));

  testWidgets('riga e suggerimenti a zero voti, via al primo voto', (
    tester,
  ) async {
    final p = await pumpHome(tester);
    expect(setupRow, findsOneWidget);
    expect(find.text('4 candidati · 30 schede'), findsOneWidget);
    expect(find.text('Cambia'), findsOneWidget);
    expect(hint, findsNWidgets(4));

    p.renameCandidate(0, 'Giulia Rossi');
    await tester.pumpAndSettle();
    expect(hint, findsNWidgets(3));

    p.vote(1);
    await tester.pumpAndSettle();
    expect(setupRow, findsNothing);
    expect(hint, findsNothing);

    p.undo();
    await tester.pumpAndSettle();
    expect(setupRow, findsOneWidget);
    expect(hint, findsNWidgets(3));
  });

  testWidgets('anche una scheda bianca toglie la riga', (tester) async {
    final p = await pumpHome(tester);
    final blank = p.candidates.indexWhere((c) => c.isTechnical);
    p.vote(blank);
    await tester.pumpAndSettle();
    expect(setupRow, findsNothing);
  });

  testWidgets('Cambia apre le impostazioni', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Cambia'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('in inglese', (tester) async {
    await pumpHome(tester, locale: 'en');
    expect(find.text('4 candidates · 30 ballots'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(hint, findsNWidgets(4));
  });

  testWidgets('il lettore di schermo sente la riga e il nome da dare', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHome(tester);
    expect(
      find.bySemanticsLabel(RegExp('4 candidati, 30 schede attese')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Cambia numero di candidati e schede'),
      findsOneWidget,
    );
    final row = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Candidato 1:')),
    );
    expect(row.getSemanticsData().hint, 'Dai un nome');
    handle.dispose();
  });

  for (final (size, scale) in const [
    (Size(360, 740), 1.0),
    (Size(412, 915), 1.0),
    (Size(360, 740), 2.0),
    (Size(320, 700), 1.3),
  ]) {
    testWidgets('+ e − fermi fra zero voti, primo voto e annulla '
        '(${size.width.toInt()} dp, testo ${(scale * 100).toInt()}%)', (
      tester,
    ) async {
      final p = await pumpHome(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      final before = buttonCenters(tester);
      p.vote(0);
      await tester.pumpAndSettle();
      expect(buttonCenters(tester), orderedEquals(before));
      p.undo();
      await tester.pumpAndSettle();
      expect(buttonCenters(tester), orderedEquals(before));
      expect(tester.takeException(), isNull);
    });
  }
}
