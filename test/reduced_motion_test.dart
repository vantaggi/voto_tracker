import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/services/wakelock_service.dart';

import 'home_test_utils.dart';

/// Movimento ridotto (UI Constitution, 05-motion): con "Rimuovi animazioni"
/// del sistema il sorpasso sul proiettore è immediato, con lo stesso
/// risultato.
void main() {
  testWidgets('proiettore: con animazioni tolte il sorpasso è immediato', (
    tester,
  ) async {
    WakelockService.toggle = (_) async {};
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    p.renameCandidate(0, 'Rossi');
    p.renameCandidate(1, 'Bianchi');
    p.vote(0);
    await tester.pumpAndSettle();
    await openHomeProjector(tester);
    final firstTop = tester.getTopLeft(find.text('Rossi')).dy;
    final secondTop = tester.getTopLeft(find.text('Bianchi')).dy;
    expect(firstTop, lessThan(secondTop));

    p.vote(1);
    p.vote(1);
    await tester.pump();
    await tester.pump();
    // Al primo fotogramma Bianchi è già al primo posto, senza scivolare.
    expect(tester.getTopLeft(find.text('Bianchi')).dy, firstTop);
    expect(tester.getTopLeft(find.text('Rossi')).dy, secondTop);
  });
}
