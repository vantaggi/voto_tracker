import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Barra Annulla / Ripeti fissa in fondo al conteggio ("riga del verbale",
/// UI-015). È sempre presente, anche senza nulla da annullare (i comandi sono
/// solo disattivati): non compare e non scompare, quindi non sposta niente e
/// non copre la lista (FIX-017).
///
/// - Sta sul fondo carta della pagina, staccata dalla barra di navigazione.
/// - Annulla è un pulsante tonale col nome in grassetto ("Annulla **Rossi**")
///   in uno spazio di larghezza fissa: Ripeti sta sempre nello stesso punto,
///   qualunque sia il nome.
/// - Se il nome non entra: "Annulla M. Bianchi", poi "M. Bianchi" (l'icona
///   dice già annulla), poi il solo cognome; mai i puntini. Il lettore di
///   schermo legge sempre il nome intero.
/// - Sotto la colonna dei + delle righe non c'è niente.
class UndoBar extends StatelessWidget {
  const UndoBar({super.key});

  /// Altezza della barra, senza la linea sopra.
  static const double height = 52;

  /// Spazio vuoto a destra, sotto la colonna dei + delle righe (il + da 56 dp
  /// e i margini), misurato dal bordo dello schermo.
  static const double plusColumnClearance = 56 + 2 * AppSpacing.l;

  /// Lato del pulsante Ripeti (area di tocco).
  static const double _redoSize = 48;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScrutinyProvider>();
    final cs = Theme.of(context).colorScheme;
    // Zona sotto la colonna dei +, dal margine destro della barra.
    const rightZone = plusColumnClearance - AppSpacing.l;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(height: 1, color: cs.outlineVariant),
            SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final slot =
                        box.maxWidth - rightZone - _redoSize - 2 * AppSpacing.s;
                    return Row(
                      children: [
                        SizedBox(
                          width: slot,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _UndoButton(provider: provider),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s),
                        _RedoButton(provider: provider),
                        // Sotto la colonna dei + non c'è niente.
                        const SizedBox(width: AppSpacing.s + rightZone),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le parti del testo di Annulla: il verbo (anche vuoto) e il nome in
/// grassetto, scelte perché entrino in [width] senza puntini.
@visibleForTesting
(String verb, String name) undoLabelParts({
  required String verb,
  required String name,
  required double width,
  required TextStyle style,
  required TextScaler textScaler,
  required TextDirection textDirection,
}) {
  bool fits(String v, String n) {
    final painter = TextPainter(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: v),
          TextSpan(
            text: n,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      textScaler: textScaler,
      textDirection: textDirection,
      maxLines: 1,
    )..layout();
    final ok = painter.width <= width;
    painter.dispose();
    return ok;
  }

  final words = name.trim().split(RegExp(r'\s+'));
  // Solo i nomi di persona diventano "M. Bianchi": non "Candidato 3" né
  // "Scheda bianca", dove la seconda parola non comincia con una maiuscola.
  final rest = words.skip(1).join(' ');
  final personName =
      words.length > 1 && rest.isNotEmpty && rest[0] != rest[0].toLowerCase();
  final short = personName ? '${words.first.characters.first}. $rest' : name;
  final withVerb = '$verb ';
  if (fits(withVerb, name)) return (withVerb, name);
  if (fits(withVerb, short)) return (withVerb, short);
  if (fits('', short)) return ('', short);
  return ('', personName ? words.last : name);
}

class _UndoButton extends StatelessWidget {
  const _UndoButton({required this.provider});

  final ScrutinyProvider provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = provider.lastVotedIndex;
    final fullName = last == null
        ? null
        : localizedCandidateName(l10n, provider.candidates[last]);

    // Il testo si sceglie sullo spazio vero e sullo stile vero del pulsante.
    final label = LayoutBuilder(
      builder: (context, box) {
        if (fullName == null) {
          return Text(l10n.cancel, maxLines: 1, softWrap: false);
        }
        final (verb, name) = undoLabelParts(
          verb: l10n.cancel,
          name: fullName,
          width: box.maxWidth,
          style: DefaultTextStyle.of(context).style,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        );
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: verb),
              TextSpan(
                text: name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.fade,
        );
      },
    );

    return Semantics(
      button: true,
      enabled: provider.canUndo,
      label: fullName == null ? l10n.cancel : l10n.undoLastVote(fullName),
      excludeSemantics: true,
      child: Tooltip(
        message: l10n.undoTooltip,
        excludeFromSemantics: true,
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 40),
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.m,
              end: AppSpacing.l,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppShapes.medium),
            ),
          ),
          onPressed: provider.canUndo ? provider.undo : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.undo, size: 20),
              const SizedBox(width: AppSpacing.s),
              Flexible(child: label),
            ],
          ),
        ),
      ),
    );
  }
}

class _RedoButton extends StatelessWidget {
  const _RedoButton({required this.provider});

  final ScrutinyProvider provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final redo = provider.nextRedoIndex;
    return IconButton(
      // Ripeti dice cosa ripete, come Annulla (UI Constitution, UndoBar).
      tooltip: redo == null || redo >= provider.candidates.length
          ? l10n.redoTooltip
          : l10n.redoLastVote(
              localizedCandidateName(l10n, provider.candidates[redo]),
            ),
      style:
          IconButton.styleFrom(
            minimumSize: const Size.square(UndoBar._redoSize),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppShapes.medium),
            ),
          ).copyWith(
            // Bordo tenue da spento, pieno da acceso: il riquadro non salta.
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? cs.outlineVariant
                    : cs.outline,
              ),
            ),
          ),
      onPressed: provider.canRedo ? provider.redo : null,
      icon: const Icon(Icons.redo, size: 20),
    );
  }
}
