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
    this.keepLineHeight = true,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final double minScale;
  final TextAlign? textAlign;

  /// Tiene l'altezza di riga del carattere pieno anche quando si stringe, così
  /// chi sta sotto non si sposta (FIX-015). Dove conta solo stare nello
  /// spazio (le tessere di Lettura schede) si toglie.
  final bool keepLineHeight;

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
        var scale = needed.clamp(minScale, 1.0).toDouble();
        // Se anche col carattere al minimo una parola non entra, meglio una
        // riga sola con i puntini che una parola spezzata a capo (BUG-026).
        final lines = needed < minScale ? 1 : maxLines;
        // Su più righe: si stringe anche finché il testo intero sta nelle
        // righe concesse (e nell'altezza, se ha un limite), invece dei
        // puntini (BUG-028, BUG-029).
        if (lines > 1) {
          while (scale > minScale &&
              !fitsLines(
                context,
                text,
                base,
                constraints.maxWidth,
                lines,
                scale,
                maxHeight: constraints.maxHeight,
              )) {
            scale = (scale - 0.05).clamp(minScale, 1.0).toDouble();
          }
        }
        // Tutto in pixel già ingranditi: l'ingrandimento di Android 14+ non è
        // lineare (i caratteri piccoli crescono di più), quindi stringere la
        // misura di partenza non stringe il testo nella stessa proporzione
        // (BUG-029).
        final px = scaledStyle(context, base);
        return Text(
          text,
          textScaler: TextScaler.noScaling,
          style: px.copyWith(fontSize: px.fontSize! * scale),
          // Stessa altezza di riga anche col carattere stretto: chi sta sotto
          // non si sposta quando cambia il testo (FIX-015).
          strutStyle: scale == 1 || !keepLineHeight
              ? null
              : StrutStyle.fromTextStyle(px, forceStrutHeight: true),
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
        );
      },
    );
  }

  /// [style] con la misura già ingrandita come vuole il telefono.
  static TextStyle scaledStyle(BuildContext context, TextStyle style) =>
      style.copyWith(
        fontSize: MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14),
      );

  /// Se [text], col carattere a [scale], sta in [maxLines] righe larghe
  /// [maxWidth].
  static bool fitsLines(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
    int maxLines,
    double scale, {
    double maxHeight = double.infinity,
  }) {
    if (!maxWidth.isFinite) return true;
    final px = scaledStyle(context, style);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: px.copyWith(fontSize: px.fontSize! * scale),
      ),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.noScaling,
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth);
    // Anche in altezza, dove c'è un limite (le tessere di Lettura schede).
    final fits = !painter.didExceedMaxLines && painter.height <= maxHeight;
    painter.dispose();
    return fits;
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
    // Si va a capo fra le parole e dopo un trattino: "Bianchi-Ferraris" non è
    // una parola sola (BUG-029).
    final parts = wholeLine ? [text] : text.split(RegExp(r'\s+|(?<=-)'));
    var widest = 0.0;
    final px = scaledStyle(context, style);
    for (final p in parts) {
      final painter = TextPainter(
        text: TextSpan(text: p, style: px),
        textDirection: Directionality.of(context),
        textScaler: TextScaler.noScaling,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    if (widest <= maxWidth) return 1;
    // Un poco di margine: a carattere ridotto la larghezza non scala in modo
    // esattamente lineare, e a filo la parola andrebbe a capo lo stesso
    // ("Alessandr-o" a 340 dp col testo al 130%).
    return (maxWidth / widest * 0.97).clamp(minScale, 1.0).toDouble();
  }
}
