import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/widgets/export_sheet.dart';

void main() {
  testWidgets('il menu export mostra le 4 opzioni e si chiude', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpAndSettle();
    for (final icon in [
      Icons.image_outlined,
      Icons.picture_as_pdf_outlined,
      Icons.table_chart_outlined,
      Icons.data_object,
    ]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
    expect(find.text('Share'), findsWidgets);

    await tester.tapAt(const Offset(10, 10)); // fuori dal sheet
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.data_object), findsNothing);
  });

  testWidgets('export lento: il foglio resta aperto e il pulsante gira', (
    tester,
  ) async {
    // Controllo UI, voce 15 (06-states, Attese): oltre 1 s un segno sul
    // pulsante che lavora; il foglio si chiude quando il file è pronto.
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    final done = Completer<bool>();
    debugExportOverride = () => done.future;
    addTearDown(() => debugExportOverride = null);
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.share));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report PDF'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsNothing);
    // Mentre lavora le altre uscite non partono.
    await tester.tap(find.text('CSV'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    done.complete(false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.data_object), findsNothing, reason: 'chiuso');
    expect(find.byType(SnackBar), findsOneWidget, reason: 'errore detto');
  });
}
