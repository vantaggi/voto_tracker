import 'package:material_ui/material_ui.dart';

/// Testo che non spezza mai una parola a metà (controllo UI del 31/12, voci
/// 2 e 3). Se la parola più lunga (o, su una riga sola, il testo intero) non
/// entra nella larghezza, il carattere si rimpicciolisce quanto basta, fino a
/// [minScale]; oltre si accorcia con i puntini.
class FitText extends StatelessWidget {
  const FitText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.minScale = 0.75,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final double minScale;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = fitScale(
          context,
          text,
          base,
          constraints.maxWidth,
          wholeLine: maxLines == 1,
          minScale: 0,
        );
        final scale = needed.clamp(minScale, 1.0);
        // Se anche col carattere al minimo una parola non entra, meglio una
        // riga sola con i puntini che una parola spezzata a capo (BUG-026).
        final lines = needed < minScale ? 1 : maxLines;
        return Text(
          text,
          style: scale == 1
              ? base
              : base.copyWith(fontSize: (base.fontSize ?? 14) * scale),
          // Stessa altezza di riga anche col carattere stretto: chi sta sotto
          // non si sposta quando cambia il testo (FIX-015).
          strutStyle: scale == 1
              ? null
              : StrutStyle.fromTextStyle(base, forceStrutHeight: true),
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
        );
      },
    );
  }

  /// Quanto rimpicciolire [text] perché ci stia in [maxWidth]: 1 se ci sta già.
  static double fitScale(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth, {
    bool wholeLine = false,
    double minScale = 0.75,
  }) {
    if (!maxWidth.isFinite || text.isEmpty) return 1;
    final parts = wholeLine ? [text] : text.split(RegExp(r'\s+'));
    var widest = 0.0;
    for (final p in parts) {
      final painter = TextPainter(
        text: TextSpan(text: p, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    if (widest <= maxWidth) return 1;
    return (maxWidth / widest).clamp(minScale, 1.0).toDouble();
  }
}
