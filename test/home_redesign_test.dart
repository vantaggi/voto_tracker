import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/widgets/charts/compare_chart.dart';
import 'package:voto_tracker/widgets/charts/trend_chart.dart';
import 'package:voto_tracker/widgets/candidate_row.dart';
import 'package:voto_tracker/widgets/app_island.dart';
import 'package:voto_tracker/widgets/undo_bar.dart';
import 'package:voto_tracker/widgets/vote_summary_card.dart';

/// Ridisegno della Home (R2-R6): riepilogo, righe, barra Annulla, grafici.
void main() {
  Future<ScrutinyProvider> pumpHome(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    return Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
  }

  testWidgets('riepilogo: vuoto, in corso, eletto', (tester) async {
    final p = await pumpHome(tester, const Size(412, 915));
    expect(find.text('Tocca + per contare la prima scheda.'), findsOneWidget);
    // Barra in alto e riepilogo dicono lo stesso numero nella stessa forma
    // (controllo UI, voce 11).
    expect(find.text('0 di 100 schede'), findsNWidgets(2));

    p.renameCandidate(0, 'Rossi');
    p.vote(0);
    p.vote(0);
    p.vote(1);
    await tester.pumpAndSettle();
    expect(find.text('Tocca + per contare la prima scheda.'), findsNothing);
    expect(find.text('97 rimanenti'), findsOneWidget);
    // Sopra l'etichetta, sotto il nome intero (controllo UI, voce 3); il
    // nome compare anche nella sua riga.
    expect(find.textContaining('In testa · mancano'), findsOneWidget);
    expect(find.text('Rossi'), findsNWidgets(2));
    expect(find.text('3 di 100 schede'), findsNWidgets(2));

    p.updateSettings(Settings(totalVoters: 3));
    await tester.pumpAndSettle();
    expect(find.text('ELETTO'), findsOneWidget);
    expect(find.text('Condividi'), findsOneWidget);
  });

  testWidgets('riepilogo: pareggio in testa con un voto a testa', (
    tester,
  ) async {
    final p = await pumpHome(tester, const Size(412, 915));
    p.renameCandidate(0, 'Rossi');
    p.vote(0);
    p.vote(1);
    await tester.pumpAndSettle();
    expect(find.textContaining('Pareggio in testa'), findsOneWidget);
    expect(find.text('Rossi, Candidato 2'), findsOneWidget);
    p.vote(1);
    await tester.pumpAndSettle();
    expect(find.textContaining('Pareggio in testa'), findsNothing);
    expect(find.textContaining('In testa ·'), findsOneWidget);
    expect(find.text('Candidato 2'), findsWidgets);
  });

  testWidgets('al primo voto i + non si spostano (FIX-014)', (tester) async {
    await pumpHome(tester, const Size(412, 915));
    final plus = find.byIcon(Icons.add).first;
    final before = tester.getCenter(plus);
    // Tocchi veloci nello stesso punto, come col pollice.
    for (var i = 0; i < 5; i++) {
      await tester.tapAt(before);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(tester.getCenter(plus), before);
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    expect(p.candidates.first.votes, 5);
  });

  testWidgets('a scrutinio completo i + sono disattivati', (tester) async {
    final p = await pumpHome(tester, const Size(412, 915));
    p.updateSettings(Settings(totalVoters: 1));
    p.vote(0);
    await tester.pumpAndSettle();
    final adds = tester.widgetList<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.add),
        matching: find.byType(IconButton),
      ),
    );
    expect(adds, isNotEmpty);
    expect(adds.every((b) => b.onPressed == null), isTrue);
  });

  Finder inIsland(Finder f) =>
      find.descendant(of: find.byType(AppIsland), matching: f);

  testWidgets('isola: Annulla sempre presente, annulla l\'ultimo voto', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final p = await pumpHome(tester, const Size(412, 915));
    // Sul telefono la barra Annulla non c'è: Annulla sta nell'isola, già
    // prima del primo voto, spento.
    expect(find.byType(UndoBar), findsNothing);
    final island = find.byType(AppIsland);
    expect(island, findsOneWidget);
    final islandTop = tester.getTopLeft(island);
    final undo = find.ancestor(
      of: inIsland(find.text('Annulla')),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(undo.first).onTap, isNull);

    p.renameCandidate(1, 'Bianchi');
    p.vote(1);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Annulla Bianchi'), findsOneWidget);
    expect(tester.getTopLeft(island), islandTop);

    await tester.tap(find.bySemanticsLabel('Annulla Bianchi'));
    await tester.pumpAndSettle();
    expect(p.totalVotesAssigned, 0);
    // Ripeti dice cosa ripete (UI Constitution, UndoBar).
    expect(find.byTooltip('Ripeti Bianchi'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.redo));
    await tester.pumpAndSettle();
    expect(p.candidates[1].votes, 1);
    expect(tester.getTopLeft(island), islandTop);
    semantics.dispose();
  });

  testWidgets('isola: Annulla e Archivio lontani dalla colonna dei +', (
    tester,
  ) async {
    final p = await pumpHome(tester, const Size(360, 780));
    final redo = tester.getCenter(find.byIcon(Icons.redo));
    final plusButton = find
        .ancestor(
          of: find.byIcon(Icons.add).first,
          matching: find.byType(IconButton),
        )
        .first;
    final plusLeft = tester.getTopLeft(plusButton).dx;
    expect(tester.getTopRight(find.byIcon(Icons.redo)).dx, lessThan(plusLeft));
    // Sotto i + c'è solo la voce Scrutinio, già scelta: Archivio sta prima.
    final archive = find.ancestor(
      of: inIsland(find.text('Archivio')),
      matching: find.byType(InkWell),
    );
    expect(tester.getTopRight(archive.first).dx, lessThanOrEqualTo(plusLeft));
    // Toccare Scrutinio mentre si conta non fa niente.
    p.vote(0);
    await tester.pumpAndSettle();
    await tester.tap(inIsland(find.text('Scrutinio')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(p.totalVotesAssigned, 1);
    // Ripeti non si sposta con la lunghezza del nome annullato.
    p.renameCandidate(0, 'Maria Antonietta De Santis Bevilacqua');
    p.vote(0);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byIcon(Icons.redo)), redo);
  });

  testWidgets('isola: l\'ultima riga resta raggiungibile', (tester) async {
    await pumpHome(tester, const Size(360, 780));
    await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    final islandTop = tester
        .getTopLeft(inIsland(find.byType(Material)).first)
        .dy;
    final lastPlus = find
        .descendant(
          of: find.byType(ListView).first,
          matching: find.byIcon(Icons.add),
        )
        .last;
    expect(tester.getBottomLeft(lastPlus).dy, lessThan(islandTop));
  });

  testWidgets('isola: il nome lungo si accorcia, mai coi puntini', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final p = await pumpHome(tester, const Size(412, 915));
    p.renameCandidate(0, 'Maria Antonietta De Santis Rossi');
    p.vote(0);
    await tester.pumpAndSettle();
    final label = inIsland(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Rossi'),
      ),
    );
    expect(label, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(label);
    // Il testo entra nello spazio: niente sfumatura né puntini.
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(
      paragraph.textSize.width,
      lessThanOrEqualTo(paragraph.size.width + 0.5),
    );
    // Il lettore di schermo sente sempre il nome intero.
    expect(
      find.bySemanticsLabel('Annulla Maria Antonietta De Santis Rossi'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('testo di Annulla: nome intero, iniziale, senza verbo, cognome', () {
    // Nel carattere dei test ogni lettera è larga quanto la dimensione.
    (String, String) parts(double width) => undoLabelParts(
      verb: 'Annulla',
      name: 'Marco Bianchi',
      width: width,
      style: const TextStyle(fontSize: 10, fontFamily: 'FlutterTest'),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );
    expect(parts(1000), ('Annulla ', 'Marco Bianchi'));
    expect(parts(180), ('Annulla ', 'M. Bianchi'));
    expect(parts(100), ('', 'M. Bianchi'));
    expect(parts(50), ('', 'Bianchi'));
    // "Candidato 3" e "Scheda bianca" non si accorciano a "C. 3", "S. bianca".
    (String, String) other(String name, double width) => undoLabelParts(
      verb: 'Annulla',
      name: name,
      width: width,
      style: const TextStyle(fontSize: 10, fontFamily: 'FlutterTest'),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );
    expect(other('Candidato 3', 150), ('', 'Candidato 3'));
    expect(other('Scheda bianca', 50), ('', 'Scheda bianca'));
  });

  testWidgets('telefono in orizzontale: riepilogo accanto alla lista', (
    tester,
  ) async {
    await pumpHome(tester, const Size(891, 411));
    final summary = tester.getTopLeft(find.byType(VoteSummaryCard));
    final rows = tester.getTopRight(find.byType(CandidateGroup));
    expect(summary.dx, greaterThanOrEqualTo(rows.dx));
    // Almeno due righe di candidati visibili sopra la barra Annulla.
    final barTop = tester.getTopLeft(find.byType(UndoBar)).dy;
    final second = find.byType(CandidateRow).at(1);
    expect(tester.getBottomLeft(second).dy, lessThanOrEqualTo(barTop));
  });

  testWidgets('tocco sul nome apre Modifica candidato', (tester) async {
    await pumpHome(tester, const Size(412, 915));
    await tester.tap(find.text('Candidato 1'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('grafici: chiusi sul telefono, aperti sul tablet', (
    tester,
  ) async {
    await pumpHome(tester, const Size(412, 915));
    expect(find.byType(TrendChart), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Andamento e grafici'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Le righe con le stanghette sono più alte: porta il titolo lontano dal
    // bordo, dove lo coprirebbe la barra Annulla.
    await tester.ensureVisible(find.text('Andamento e grafici'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andamento e grafici'));
    await tester.pumpAndSettle();
    expect(find.byType(TrendChart), findsOneWidget);
    await tester.ensureVisible(find.text('Confronto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confronto'));
    await tester.pumpAndSettle();
    expect(find.byType(CompareChart), findsOneWidget);

    await pumpHome(tester, const Size(1280, 800));
    expect(find.byType(TrendChart), findsOneWidget);
  });

  testWidgets('andamento: la linea compare dalla terza scheda', (tester) async {
    final p = await pumpHome(tester, const Size(1280, 800));
    expect(find.text('I grafici compaiono dal primo voto'), findsOneWidget);
    p.vote(0);
    p.vote(1);
    await tester.pumpAndSettle();
    expect(find.text("L'andamento compare dalla terza scheda"), findsOneWidget);
    p.vote(0);
    await tester.pumpAndSettle();
    expect(find.text("L'andamento compare dalla terza scheda"), findsNothing);
    expect(find.text('I grafici compaiono dal primo voto'), findsNothing);
  });
}
