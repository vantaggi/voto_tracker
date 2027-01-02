import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';

/// BAR-001: nel menu ⋮ della Home le due voci di impostazioni si distinguono
/// ("Impostazioni scrutinio" e "Impostazioni dell'app"); barra e Condividi
/// restano come prima.
void main() {
  for (final (locale, scrutiny, app) in [
    ('it', 'Impostazioni scrutinio', "Impostazioni dell'app"),
    ('en', 'Count settings', 'App settings'),
  ]) {
    testWidgets('menu ⋮ con nomi distinti ($locale)', (tester) async {
      SharedPreferences.setMockInitialValues({'locale': locale});
      await tester.pumpWidget(const VotoTrackerApp());
      await tester.pumpAndSettle();
      // Condividi resta nella barra in alto.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.share),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text(scrutiny), findsOneWidget);
      expect(find.text(app), findsOneWidget);
      // La voce apre le impostazioni dello scrutinio.
      await tester.tap(find.text(scrutiny));
      await tester.pumpAndSettle();
      expect(
        find.text(locale == 'it' ? 'Impostazioni' : 'Settings'),
        findsOneWidget,
      );
    });
  }
}
