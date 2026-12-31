import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/theme/app_theme.dart';
import 'package:voto_tracker/widgets/tally_marks.dart';
import 'package:voto_tracker/widgets/winner_seal.dart';

/// UI-012: identità "Scheda" (carta e grafite, stanghette, bollino).
void main() {
  group('stanghette', () {
    test('cinque voti per gruppo, puntini quando non entrano', () {
      final painter = TallyPainter(votes: 6, color: const Color(0xFF000000));
      // 24 dp per gruppo con la scala 1: in 120 dp ne entrano 4 più i puntini.
      expect(painter.groupsThatFit(120), 4);
      expect(painter.groupsThatFit(10), 1);
      // BUG-029: se tutti i gruppi entrano, niente puntini.
      final big = TallyPainter(
        votes: 6,
        color: const Color(0xFF000000),
        scale: 2,
      );
      expect(big.groupsDrawn(108), 2);
      expect(
        TallyPainter(
          votes: 16,
          color: const Color(0xFF000000),
          scale: 2,
        ).groupsDrawn(108),
        1,
      );
    });

    test('si ridisegnano solo se cambiano voti, colore o scala', () {
      final a = TallyPainter(votes: 6, color: const Color(0xFF000000));
      expect(
        a.shouldRepaint(TallyPainter(votes: 6, color: const Color(0xFF000000))),
        isFalse,
      );
      expect(
        a.shouldRepaint(TallyPainter(votes: 7, color: const Color(0xFF000000))),
        isTrue,
      );
    });

    testWidgets('stessa altezza con 0 o 300 voti', (tester) async {
      Future<double> heightFor(int votes) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: 100,
                child: TallyMarks(votes: votes, color: const Color(0xFF000000)),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(TallyMarks)).height;
      }

      expect(await heightFor(0), await heightFor(300));
    });
  });

  test('tema del brand: carta e grafite, Bitter per i titoli', () {
    final light = AppTheme.lightTheme;
    expect(light.colorScheme.surface, const Color(0xFFF6F1E6));
    expect(light.colorScheme.primary, const Color(0xFF33353A));
    expect(light.textTheme.headlineSmall?.fontFamily, AppTheme.displayFont);
    expect(light.textTheme.bodyMedium?.fontFamily, isNot(AppTheme.displayFont));
    // Il grafite del + e i colori dei testi reggono il contrasto AA.
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final cs = theme.colorScheme;
      expect(_contrast(cs.primary, cs.surfaceContainerLow), greaterThan(4.5));
      expect(_contrast(cs.onSurfaceVariant, cs.surface), greaterThan(4.5));
      expect(
        _contrast(cs.onPrimaryContainer, cs.primaryContainer),
        greaterThan(4.5),
      );
    }
  });

  testWidgets('il bollino compare solo con un eletto', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final provider = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    provider.updateSettings(Settings(totalVoters: 10));
    provider.vote(0);
    provider.vote(1);
    await tester.pumpAndSettle();
    expect(provider.hasWinner, isFalse);
    expect(find.byType(WinnerSeal), findsNothing);
    for (var i = 0; i < 5; i++) {
      provider.vote(0);
    }
    await tester.pumpAndSettle();
    expect(provider.hasWinner, isTrue);
    expect(find.byType(WinnerSeal), findsOneWidget);
  });
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}
