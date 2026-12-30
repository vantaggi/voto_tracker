import 'package:material_ui/material_ui.dart';

/// Durate del movimento, dai token della UI Constitution (05-motion): niente
/// valori sparsi nei widget. Con "Rimuovi animazioni" del sistema
/// ([MediaQuery.disableAnimationsOf]) ogni cambio è immediato, con lo stesso
/// stato finale.
class AppMotion {
  AppMotion._();

  /// `duration-fast`: dissolvenze di comandi, lampi, frecce che ruotano.
  static const Duration fast = Duration(milliseconds: 160);

  /// `duration-spring-surface`: righe che scivolano al loro nuovo posto.
  static const Duration surface = Duration(milliseconds: 450);

  /// [duration], o zero se il sistema chiede meno movimento.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
