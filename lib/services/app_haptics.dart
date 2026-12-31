import 'package:flutter/services.dart';

/// Vibrazione dell'app (UI Constitution, 05-motion Haptics): un impulso breve
/// quando un voto è contato, due quando lo scrutinio si completa; mai su −,
/// Annulla, Ripeti, navigazione. Si spegne in Impostazioni dell'app.
class AppHaptics {
  AppHaptics._();

  /// Interruttore delle Impostazioni dell'app (acceso di base).
  static bool enabled = true;

  /// Pausa fra i due impulsi di fine scrutinio: si sentono distinti.
  static const Duration _gap = Duration(milliseconds: 120);

  /// Un voto contato.
  static void counted() {
    if (enabled) HapticFeedback.selectionClick();
  }

  /// Lo scrutinio si è appena completato: due impulsi.
  static Future<void> completed() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
    await Future<void>.delayed(_gap);
    await HapticFeedback.selectionClick();
  }
}
