import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/app_motion.dart';

/// Un numero che cambia nel verso del cambio (UI Constitution, C9
/// `NumberRoll`): la cifra vecchia esce, poi entra la nuova, mai insieme.
/// Sale quando il valore cresce, scende quando cala. Resta dentro il suo
/// riquadro, che non cambia misura: niente si sposta intorno. Con "Rimuovi
/// animazioni" il numero cambia e basta.
class NumberRoll extends StatefulWidget {
  const NumberRoll({
    super.key,
    required this.value,
    this.style,
    this.textAlign = TextAlign.center,
  });

  final int value;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  State<NumberRoll> createState() => _NumberRollState();
}

class _NumberRollState extends State<NumberRoll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
    value: 1,
  );
  late int _old = widget.value;

  @override
  void didUpdateWidget(NumberRoll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    if (AppMotion.of(context, AppMotion.fast) == Duration.zero) {
      _controller.value = 1;
      return;
    }
    // Se arriva un altro cambio a metà, riparte dal numero che si vede.
    _old = _controller.value < 0.5 ? _old : oldWidget.value;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _text(int value) =>
      Text('$value', textAlign: widget.textAlign, style: widget.style);

  @override
  Widget build(BuildContext context) {
    final up = widget.value >= _old;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          if (t >= 1) return _text(widget.value);
          // Prima metà: esce la vecchia; seconda: entra la nuova.
          final leaving = t < 0.5;
          final p = leaving
              ? AppMotion.exit.transform(t * 2)
              : AppMotion.enter.transform((t - 0.5) * 2);
          final dir = up ? -1.0 : 1.0;
          final dy = leaving ? dir * p : -dir * (1 - p);
          return FractionalTranslation(
            translation: Offset(0, dy * 0.6),
            child: Opacity(
              opacity: leaving ? 1 - p : p,
              child: _text(leaving ? _old : widget.value),
            ),
          );
        },
      ),
    );
  }
}
