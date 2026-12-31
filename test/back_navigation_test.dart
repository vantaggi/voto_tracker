import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/widgets/app_island.dart';

/// BUG-025: il gesto Indietro dall'Archivio chiudeva l'app. Deve tornare allo
/// Scrutinio, e solo da lì uscire.
void main() {
  late int systemPops;

  setUp(() {
    systemPops = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemNavigator.pop') systemPops++;
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
  }

  /// Sul telefono "Nuovo scrutinio" sta nell'isola solo sull'Archivio.
  Finder archiveSelected() => find.descendant(
    of: find.byType(AppIsland),
    matching: find.text('Nuovo scrutinio'),
  );

  testWidgets('Indietro dall\'Archivio torna allo Scrutinio', (tester) async {
    await pumpApp(tester, const Size(420, 900));
    await tester.tap(find.text('Archivio'));
    await tester.pumpAndSettle();
    expect(archiveSelected(), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(systemPops, 0, reason: 'l\'app non deve chiudersi');
    expect(archiveSelected(), findsNothing);

    // Dallo Scrutinio, Indietro esce come sempre.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(systemPops, 1);
  });

  testWidgets('anche col rail del tablet', (tester) async {
    await pumpApp(tester, const Size(900, 1200));
    await tester.tap(find.text('Archivio'));
    await tester.pumpAndSettle();
    final rail = find.byType(NavigationRail);
    expect(tester.widget<NavigationRail>(rail).selectedIndex, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(systemPops, 0);
    expect(tester.widget<NavigationRail>(rail).selectedIndex, 0);
  });
}
