import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/ballot_reading_screen.dart';
import 'package:voto_tracker/screens/home_page.dart';

/// Controllo UI del 31/12, voci 4 e 27: le cose si aprono dal punto toccato.
void main() {
  Future<ScrutinyProvider> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    return Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
  }

  testWidgets('il menu ⋮ si apre sotto i puntini senza coprirli', (
    tester,
  ) async {
    await pump(tester);
    final button = tester.getRect(find.byIcon(Icons.more_vert));
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    // A metà apertura è già lì, un po' più piccolo e trasparente.
    final scale = tester.widget<ScaleTransition>(
      find.ancestor(
        of: find.text('Modalità proiettore'),
        matching: find.byType(ScaleTransition),
      ),
    );
    expect(scale.scale.value, inExclusiveRange(0.96, 1.0));
    await tester.pumpAndSettle();
    final item = tester.getRect(find.text('Modalità proiettore'));
    expect(item.top, greaterThan(button.bottom));
  });

  testWidgets('la Lettura schede cresce dal suo pulsante e ci rientra', (
    tester,
  ) async {
    await pump(tester);
    final button = tester.getRect(find.byIcon(Icons.ballot_outlined));
    await tester.tap(find.byIcon(Icons.ballot_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final clip = tester.widget<ClipRRect>(
      find
          .ancestor(
            of: find.byType(BallotReadingScreen),
            matching: find.byType(ClipRRect),
          )
          .first,
    );
    final rect = clip.clipper!.getClip(const Size(412, 915)).outerRect;
    expect(rect.width, lessThan(412), reason: 'parte piccola');
    expect(rect.contains(button.center), isTrue, reason: 'parte dal pulsante');
    await tester.pumpAndSettle();
    expect(find.text('Lettura schede'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(BallotReadingScreen), findsNothing);
  });

  // BUG-027: col gesto Indietro di Android la pagina rientra verso il suo
  // pulsante mentre il dito scorre; annullato torna intera, confermato si
  // chiude.
  testWidgets('Indietro predittivo: la Lettura schede rientra col dito', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byIcon(Icons.ballot_outlined));
    await tester.pumpAndSettle();

    Future<void> send(String method, [double? progress]) async {
      final message = const StandardMethodCodec().encodeMethodCall(
        MethodCall(method, <String, dynamic>{
          if (progress != null) ...{
            'touchOffset': <double>[5, 400],
            'progress': progress,
            'swipeEdge': 0,
          },
        }),
      );
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/backgesture',
        message,
        (_) {},
      );
      await tester.pump();
    }

    double clipWidth() => tester
        .widget<ClipRRect>(
          find
              .ancestor(
                of: find.byType(BallotReadingScreen),
                matching: find.byType(ClipRRect),
              )
              .first,
        )
        .clipper!
        .getClip(const Size(412, 915))
        .width;

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', 0.6);
    expect(clipWidth(), lessThan(412), reason: 'rientra mentre si scorre');
    await send('cancelBackGesture');
    await tester.pumpAndSettle();
    expect(clipWidth(), 412, reason: 'annullato torna intera');

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', 0.6);
    await send('commitBackGesture');
    await tester.pumpAndSettle();
    expect(find.byType(BallotReadingScreen), findsNothing);
  });

  testWidgets('Modifica candidato cresce verso la riga toccata', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Candidato 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final scale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.text('Modifica candidato'),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(scale.scale.value, inExclusiveRange(0.96, 1.0));
    expect(scale.alignment, isNot(Alignment.center));
    await tester.pumpAndSettle();
  });
}
