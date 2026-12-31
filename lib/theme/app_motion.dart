import 'package:material_ui/material_ui.dart';

/// Durate e curve del movimento, dai token della UI Constitution (05-motion,
/// `tokens.css`): niente valori sparsi nei widget. Con "Rimuovi animazioni"
/// del sistema ([MediaQuery.disableAnimationsOf]) ogni cambio è immediato, con
/// lo stesso stato finale.
class AppMotion {
  AppMotion._();

  /// `duration-instant`: un menu che torna al suo pulsante.
  static const Duration instant = Duration(milliseconds: 100);

  /// `duration-fast`: dissolvenze di comandi, lampi, menu che si aprono.
  static const Duration fast = Duration(milliseconds: 160);

  /// `duration-standard`: una pagina o una finestra che si chiude.
  static const Duration standard = Duration(milliseconds: 240);

  /// `duration-spring-surface`: superfici che si aprono, righe che scivolano.
  static const Duration surface = Duration(milliseconds: 450);

  /// `ease-enter`: ciò che compare.
  static const Curve enter = Cubic(0, 0, 0, 1);

  /// `ease-exit`: ciò che se ne va.
  static const Curve exit = Cubic(0.3, 0, 1, 1);

  /// `ease-standard`: ciò che si sposta restando sullo schermo.
  static const Curve standardCurve = Cubic(0.2, 0, 0, 1);

  /// `ease-spring-surface`: la molla delle superfici, con un leggero
  /// superamento finale. Sono i 19 punti di `tokens.css`.
  static const Curve springSurface = _Samples([
    0, 0.1, 0.294, 0.495, 0.666, 0.796, 0.886, 0.944, 0.978, 0.997, //
    1.005, 1.008, 1.008, 1.007, 1.005, 1.003, 1.002, 1.001, 1,
  ]);

  /// [duration], o zero se il sistema chiede meno movimento.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Curva fatta di punti equidistanti uniti da tratti dritti, come `linear()`
/// in CSS.
class _Samples extends Curve {
  const _Samples(this.points);

  final List<double> points;

  @override
  double transformInternal(double t) {
    final x = t * (points.length - 1);
    final i = x.floor().clamp(0, points.length - 2);
    final f = x - i;
    return points[i] + (points[i + 1] - points[i]) * f;
  }
}
