import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';

/// ONB-002: a scrutinio vuoto i nomi si danno di fila con "Avanti".
/// ONB-003: una regola non predefinita si legge nel riepilogo prima di contare.
void main() {
  Future<ScrutinyProvider> pumpHome(
    WidgetTester tester, {
    String locale = 'it',
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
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

  Finder nameField() => find.byType(TextField).first;

  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(nameField()).controller!.text;

  testWidgets('Avanti e Invio danno i nomi di fila fino all\'ultimo', (
    tester,
  ) async {
    final p = await pumpHome(tester);
    await tester.tap(find.text('Candidato 1'));
    await tester.pumpAndSettle();
    expect(find.text('ne mancano 4'), findsOneWidget);
    expect(find.text('Avanti'), findsOneWidget);
    expect(inDialog('Annulla'), findsNothing);

    await tester.enterText(nameField(), 'Giulia Rossi');
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    expect(p.candidates[0].name, 'Giulia Rossi');
    expect(find.text('ne mancano 3'), findsOneWidget);
    expect(fieldText(tester), 'Candidato 2');
    // Il nome predefinito è selezionato: si scrive sopra.
    final sel = tester.widget<TextField>(nameField()).controller!.selection;
    expect((sel.start, sel.end), (0, 'Candidato 2'.length));

    // Invio della tastiera = Avanti.
    await tester.enterText(nameField(), 'Marco Bianchi');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(p.candidates[1].name, 'Marco Bianchi');

    await tester.enterText(nameField(), 'Sara Verdi');
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();
    expect(find.text('ultimo nome da dare'), findsOneWidget);
    expect(find.text('Avanti'), findsNothing);
    expect(inDialog('Annulla'), findsOneWidget);

    await tester.enterText(nameField(), 'Luca Neri');
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(p.candidates.take(4).map((c) => c.name), [
      'Giulia Rossi',
      'Marco Bianchi',
      'Sara Verdi',
      'Luca Neri',
    ]);
  });

  testWidgets('Fine salva e chiude; fuori dal riquadro non salva', (
    tester,
  ) async {
    final p = await pumpHome(tester);
    await tester.tap(find.text('Candidato 1'));
    await tester.pumpAndSettle();
    await tester.enterText(nameField(), 'Giulia Rossi');
    await tester.tap(find.text('Fine'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(p.candidates[0].name, 'Giulia Rossi');
    expect(p.candidates[1].name, 'Candidato 2');

    await tester.tap(find.text('Candidato 2'));
    await tester.pumpAndSettle();
    await tester.enterText(nameField(), 'Marco Bianchi');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(p.candidates[1].name, 'Candidato 2');
  });

  testWidgets('con un voto il riquadro è quello di sempre', (tester) async {
    final p = await pumpHome(tester);
    p.vote(1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Candidato 1'));
    await tester.pumpAndSettle();
    expect(find.text('Avanti'), findsNothing);
    expect(find.textContaining('ne mancano'), findsNothing);
    expect(inDialog('Annulla'), findsOneWidget);
    expect(find.text('Salva'), findsOneWidget);
  });

  testWidgets('in inglese', (tester) async {
    await pumpHome(tester, locale: 'en');
    await tester.tap(find.text('Candidate 1'));
    await tester.pumpAndSettle();
    expect(find.text('4 left'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('testo al 200%: niente sbordi nel riquadro', (tester) async {
    await pumpHome(tester, textScale: 2);
    await tester.tap(find.text('Candidato 1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Avanti'), findsOneWidget);
  });

  testWidgets('regola non predefinita nel riepilogo vuoto, + fermi', (
    tester,
  ) async {
    final p = await pumpHome(tester);
    expect(find.text('Tocca + per contare la prima scheda.'), findsOneWidget);

    p.updateSettings(
      Settings(
        totalVoters: 30,
        victoryRule: VictoryRule.absoluteMajority,
        eligibleVoters: 40,
        quorumPercent: 50,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Maggioranza assoluta · quorum 50%'), findsOneWidget);
    final before = [
      for (final w in tester.widgetList(find.byIcon(Icons.add)))
        tester.getCenter(find.byWidget(w)),
    ];

    p.vote(0);
    await tester.pumpAndSettle();
    expect(find.text('Maggioranza assoluta · quorum 50%'), findsNothing);
    final after = [
      for (final w in tester.widgetList(find.byIcon(Icons.add)))
        tester.getCenter(find.byWidget(w)),
    ];
    expect(after, orderedEquals(before));
  });

  testWidgets('maggioranza dei voti validi', (tester) async {
    final p = await pumpHome(tester);
    p.updateSettings(
      Settings(
        totalVoters: 30,
        victoryRule: VictoryRule.absoluteMajority,
        majorityBase: MajorityBase.validVotes,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Maggioranza assoluta dei voti validi'), findsOneWidget);
  });
}
