import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/providers/appearance_provider.dart';
import 'package:voto_tracker/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('senza colore di sistema si usano i temi del brand', () {
    expect(identical(AppThemes.from(), AppThemes.brand), isTrue);
  });

  test('con colore di sistema lo schema nasce da quel colore', () {
    const green = Color(0xFF2E7D32);
    final themes = AppThemes.from(systemPrimary: green);
    expect(themes.light.colorScheme.brightness, Brightness.light);
    expect(themes.dark.colorScheme.brightness, Brightness.dark);
    expect(
      themes.light.colorScheme.primary,
      isNot(AppTheme.lightTheme.colorScheme.primary),
    );
    // Le tinte del primario restano nella famiglia del verde.
    final hue = HSLColor.fromColor(themes.light.colorScheme.primary).hue;
    expect(hue, inInclusiveRange(90, 160));
  });

  test('AppearanceProvider: default spento, persiste la scelta', () async {
    SharedPreferences.setMockInitialValues({});
    final p = AppearanceProvider();
    await Future<void>.delayed(Duration.zero);
    expect(p.useSystemColors, isFalse);
    await p.setUseSystemColors(true);
    await p.setUseSystemColors(false);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('use_system_colors'), isFalse);

    final reloaded = AppearanceProvider();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(reloaded.useSystemColors, isFalse);
  });

  test('alto contrasto: testo 7:1 e bordi 3:1 su tutti i fondi', () {
    // UI Constitution, Brand (controllo UI, voce 22).
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final t in [
      AppThemes.brand.highContrastLight,
      AppThemes.brand.highContrastDark,
    ]) {
      final s = t.colorScheme;
      for (final bg in [
        s.surface,
        s.surfaceContainerLow,
        s.surfaceContainer,
        s.surfaceContainerHigh,
        s.surfaceContainerHighest,
      ]) {
        expect(ratio(s.onSurface, bg), greaterThanOrEqualTo(7));
        expect(ratio(s.onSurfaceVariant, bg), greaterThanOrEqualTo(7));
        expect(ratio(s.outline, bg), greaterThanOrEqualTo(3));
        expect(ratio(s.outlineVariant, bg), greaterThanOrEqualTo(3));
      }
    }
  });
}
