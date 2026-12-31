import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/ballot_reading_screen.dart';
import 'package:voto_tracker/screens/home_page.dart';

/// FEAT-006: modalità lettura scheda.
void main() {
  Future<ScrutinyProvider> openReading(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    await tester.tap(find.byTooltip('Lettura schede'));
    await tester.pumpAndSettle();
    expect(find.byType(BallotReadingScreen), findsOneWidget);
    return p;
  }

  Future<void> tapBallot(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(ValueKey('ballot-$i')));
    await tester.pump(BallotReadingScreen.tapGuard);
    await tester.pumpAndSettle();
  }

  testWidgets('una scheda alla volta, con numero e ultima registrata', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final p = await openReading(tester);
    expect(find.text('Scheda 1 di 100'), findsOneWidget);

    await tapBallot(tester, 0);
    await tapBallot(tester, 1);
    expect(p.candidates[0].votes, 1);
    expect(p.candidates[1].votes, 1);
    expect(find.text('Scheda 3 di 100'), findsOneWidget);
    expect(find.bySemanticsLabel('Annulla Candidato 2'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('bianche e nulle in fondo, i candidati riempiono lo schermo', (
    tester,
  ) async {
    final p = await openReading(tester);
    final tech = p.candidates.indexWhere((c) => c.isTechnical);
    final techBox = tester.getRect(find.byKey(ValueKey('ballot-$tech')));
    final firstBox = tester.getRect(find.byKey(const ValueKey('ballot-0')));
    expect(techBox.height, 72);
    expect(firstBox.height, greaterThan(techBox.height * 2));
    expect(techBox.top, greaterThan(firstBox.bottom));
    await tapBallot(tester, tech);
    expect(p.candidates[tech].votes, 1);
  });

  testWidgets('doppio tocco rapido conta una scheda sola', (tester) async {
    final p = await openReading(tester);
    await tester.tap(find.byKey(const ValueKey('ballot-0')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('ballot-0')));
    await tester.pumpAndSettle();
    expect(p.candidates[0].votes, 1);
  });

  // UI Constitution: un tocco non si scarta mai in silenzio. Il riquadro
  // toccato dice cosa è successo, anche al lettore di schermo.
  testWidgets('tocco ravvicinato: il riquadro dice se è già contata o no', (
    tester,
  ) async {
    final p = await openReading(tester);
    final tech = p.candidates.indexWhere((c) => c.isTechnical);
    await tester.tap(find.byKey(const ValueKey('ballot-0')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('ballot-0')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Già contata'), findsOneWidget);
    expect(tester.takeAnnouncements().map((a) => a.message), [
      'Già contata: un solo voto a Candidato 1',
    ]);
    await tester.tap(find.byKey(const ValueKey('ballot-1')));
    await tester.tap(find.byKey(ValueKey('ballot-$tech')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Non contata'), findsNWidgets(2));
    expect(tester.takeAnnouncements(), hasLength(2));
    expect(p.candidates[0].votes, 1);
    expect(p.candidates[1].votes, 0);
    expect(p.candidates[tech].votes, 0);
    // Il numero della scheda resta in vista.
    expect(find.text('Scheda 2 di 100'), findsOneWidget);

    // Il segno resta due secondi, poi tornano nomi e stanghette.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Già contata'), findsNothing);
    expect(find.text('Non contata'), findsNothing);
    await tapBallot(tester, 1);
    expect(p.candidates[1].votes, 1);
  });

  testWidgets('annulla toglie l\'ultima scheda', (tester) async {
    final semantics = tester.ensureSemantics();
    final p = await openReading(tester);
    await tapBallot(tester, 2);
    await tester.tap(find.bySemanticsLabel('Annulla Candidato 3'));
    await tester.pumpAndSettle();
    expect(p.totalVotesAssigned, 0);
    expect(find.text('Scheda 1 di 100'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a scrutinio completo i pulsanti si disattivano', (tester) async {
    final p = await openReading(tester);
    p.updateSettings(Settings(totalVoters: 2));
    await tester.pumpAndSettle();
    await tapBallot(tester, 0);
    await tapBallot(tester, 0);
    expect(find.text('Scrutinio completato'), findsOneWidget);
    expect(find.byKey(const ValueKey('ballot-1')), findsNothing);
    await tester.tap(find.text('Torna allo scrutinio'));
    await tester.pumpAndSettle();
    expect(find.byType(BallotReadingScreen), findsNothing);
    expect(p.totalVotesAssigned, 2);
  });
}
