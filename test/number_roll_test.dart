import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/widgets/number_roll.dart';

/// C9 NumberRoll (controllo UI, voce 16): la cifra vecchia esce, poi entra la
/// nuova, mai insieme; sale quando cresce; con "Rimuovi animazioni" cambia e
/// basta.
void main() {
  Widget app(int value, {bool reduce = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduce),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(width: 44, height: 40, child: NumberRoll(value: value)),
      ),
    ),
  );

  double dy(WidgetTester tester) => tester
      .widget<FractionalTranslation>(find.byType(FractionalTranslation))
      .translation
      .dy;

  testWidgets('crescendo la vecchia sale e poi entra la nuova', (tester) async {
    await tester.pumpWidget(app(3));
    expect(find.text('3'), findsOneWidget);
    await tester.pumpWidget(app(4));
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsNothing, reason: 'mai insieme');
    expect(dy(tester), lessThan(0), reason: 'esce verso l\'alto');
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    expect(dy(tester), greaterThan(0), reason: 'entra dal basso');
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);
    expect(find.byType(FractionalTranslation), findsNothing);
  });

  testWidgets('calando scende', (tester) async {
    await tester.pumpWidget(app(4));
    await tester.pumpWidget(app(3));
    await tester.pump(const Duration(milliseconds: 40));
    expect(dy(tester), greaterThan(0));
  });

  testWidgets('con Rimuovi animazioni cambia subito', (tester) async {
    await tester.pumpWidget(app(3, reduce: true));
    await tester.pumpWidget(app(4, reduce: true));
    expect(find.text('4'), findsOneWidget);
    expect(find.byType(FractionalTranslation), findsNothing);
  });
}
