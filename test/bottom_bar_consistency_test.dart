import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/widgets/app_island.dart';
import 'package:voto_tracker/widgets/candidate_row.dart';

/// Tasti in basso coerenti (scelta di Cioti del 31/12, bozza B): Annulla e
/// Ripeti hanno la stessa forma e lo stesso posto in ogni pagina, e niente
/// sta sotto la colonna dei +.
void main() {
  Future<ScrutinyProvider> open(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    )..updateSettings(Settings(totalVoters: 30));
    await tester.pumpAndSettle();
    return p;
  }

  testWidgets('Lettura schede: Annulla e Ripeti dove sono nello Scrutinio', (
    tester,
  ) async {
    final p = await open(tester, const Size(412, 915));
    p.vote(0);
    await tester.pumpAndSettle();
    final undoHome = tester.getRect(find.byIcon(Icons.undo));
    final redoHome = tester.getRect(find.byIcon(Icons.redo));

    await tester.tap(find.byTooltip('Lettura schede'));
    await tester.pumpAndSettle();
    expect(find.byType(UndoIsland), findsOneWidget);
    expect(tester.getRect(find.byIcon(Icons.undo).last), undoHome);
    expect(tester.getRect(find.byIcon(Icons.redo).last), redoHome);
  });

  testWidgets('in orizzontale Ripeti non sta sotto la colonna dei +', (
    tester,
  ) async {
    await open(tester, const Size(891, 411));
    expect(find.byType(UndoIsland), findsOneWidget);
    final redo = tester.getRect(find.byIcon(Icons.redo));
    final plus = tester.getRect(
      find
          .descendant(
            of: find.byType(CandidateRow).first,
            matching: find.byIcon(Icons.add),
          )
          .first,
    );
    expect(redo.right, lessThan(plus.left - 8));
  });

  testWidgets('isola: icone sempre a contorno', (tester) async {
    await open(tester, const Size(412, 915));
    expect(find.byIcon(Icons.how_to_vote_outlined), findsWidgets);
    expect(find.byIcon(Icons.how_to_vote), findsNothing);
    await tester.tap(find.text('Archivio'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2), findsNothing);
  });
}
