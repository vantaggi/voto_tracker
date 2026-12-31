import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/theme/app_motion.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Isola in fondo allo schermo sul telefono (UI-016): un unico riquadro
/// sospeso con l'azione della pagina a sinistra e le due destinazioni a
/// destra, sempre nello stesso ordine (Archivio, Scrutinio).
///
/// - Sullo Scrutinio l'azione è Annulla / Ripeti; nell'Archivio è
///   "Nuovo scrutinio" (niente pulsante sospeso sopra l'isola).
/// - Annulla sta a sinistra, lontano dalla colonna dei +; sotto i + finisce
///   la voce Scrutinio, che lì è già scelta e toccarla non fa niente.
/// - È sempre presente e non cambia forma durante il voto: +/− e nomi non si
///   muovono (FIX-015). Le pagine lasciano in fondo [IslandScope.clearance],
///   così l'ultima riga si raggiunge sempre.
/// - Misure dall'isola dell'app del padel: alta 64, 12 dai lati e dal fondo,
///   parole della navigazione ferme a 14 col testo grande.
class AppIsland extends StatelessWidget {
  const AppIsland({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onNewScrutiny,
  });

  /// Destinazione scelta: 0 Scrutinio, 1 Archivio (come in AppShell).
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onNewScrutiny;

  static const double height = 64;
  static const double gap = AppSpacing.m;

  /// Larghezza di una destinazione.
  static const double destinationWidth = 64;

  /// Spazio da lasciare in fondo a una pagina sotto l'isola, una volta sola.
  static double clearanceOf(BuildContext context) =>
      height + gap + AppSpacing.l + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return _IslandShell(
      child: Row(
        children: [
          Expanded(
            child: index == 0
                ? const _UndoSegment()
                : _NewScrutinySegment(onPressed: onNewScrutiny),
          ),
          Container(
            width: 1,
            height: AppSpacing.xxl,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            color: cs.outlineVariant,
          ),
          _Destinations(
            index: index,
            onSelect: onSelect,
            archive: l10n.navArchive,
            scrutiny: l10n.navScrutiny,
          ),
        ],
      ),
    );
  }
}

/// Riquadro sospeso dell'isola: stesso colore, ombra, bordo e misure ovunque.
class _IslandShell extends StatelessWidget {
  const _IslandShell({required this.child, this.end = 0});

  final Widget child;

  /// Spazio in più a destra.
  final double end;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppIsland.gap,
          0,
          AppIsland.gap + end,
          AppIsland.gap,
        ),
        child: Material(
          color: cs.surfaceContainerHigh,
          elevation: 3,
          shadowColor: cs.shadow.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.extraLarge),
            side: BorderSide(color: cs.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: AppIsland.height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Annulla / Ripeti con la forma dell'isola, dove l'isola non c'è: Lettura
/// schede, tablet e telefono in orizzontale. Stessi tasti, stesso aspetto.
///
/// Larga e messa come la parte sinistra dell'isola dello Scrutinio: Annulla e
/// Ripeti stanno nello stesso punto in ogni pagina e niente finisce sotto la
/// colonna dei + (scelta di Cioti, bozza B del 31/12).
class UndoIsland extends StatelessWidget {
  const UndoIsland({super.key});

  /// Spazio lasciato a destra: quello delle destinazioni e del separatore.
  static const double endRoom =
      2 * AppIsland.destinationWidth + 1 + 2 * AppSpacing.xs;

  @override
  Widget build(BuildContext context) =>
      const _IslandShell(end: endRoom, child: _UndoSegment());
}

/// Fa sapere alle pagine che sotto c'è l'isola e quanto spazio lasciare.
class IslandScope extends InheritedWidget {
  const IslandScope({super.key, required this.clearance, required super.child});

  /// Spazio da lasciare in fondo, calcolato una volta da chi mette l'isola.
  final double clearance;

  /// Spazio da lasciare in fondo, o null se la pagina non ha l'isola sotto
  /// (tablet, orizzontale, schermate aperte sopra).
  static double? clearanceOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IslandScope>()?.clearance;

  @override
  bool updateShouldNotify(IslandScope oldWidget) =>
      clearance != oldWidget.clearance;
}

/// Archivio e Scrutinio, con un solo indicatore che scivola dall'una
/// all'altra (UI Constitution, NavigationBar).
class _Destinations extends StatelessWidget {
  const _Destinations({
    required this.index,
    required this.onSelect,
    required this.archive,
    required this.scrutiny,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final String archive;
  final String scrutiny;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Posizione nell'isola: Archivio 0, Scrutinio 1 (Scrutinio a destra).
    final slot = index == 0 ? 1 : 0;
    const w = AppIsland.destinationWidth;
    const indicatorWidth = 52.0;
    return SizedBox(
      width: 2 * w,
      height: AppIsland.height,
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: AppMotion.of(context, AppMotion.surface),
            curve: Curves.easeOutCubic,
            left: slot * w + (w - indicatorWidth) / 2,
            top: AppSpacing.s + 2,
            width: indicatorWidth,
            height: 28,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(AppShapes.extraLarge),
              ),
            ),
          ),
          Row(
            children: [
              _Destination(
                icon: Icons.inventory_2_outlined,
                label: archive,
                selected: index == 1,
                onTap: () => onSelect(1),
              ),
              _Destination(
                icon: Icons.how_to_vote_outlined,
                label: scrutiny,
                selected: index == 0,
                onTap: () => onSelect(0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// Sempre a contorno: la voce scelta si riconosce dallo sfondo e
  /// dall'etichetta più marcata (Iconography; controllo UI, voce 14).
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final base = theme.textTheme.labelMedium!;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // excludeSemantics toglie anche il tocco dell'InkWell: va ridato qui,
      // altrimenti TalkBack non può attivare la voce.
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppShapes.medium),
        child: SizedBox(
          width: AppIsland.destinationWidth,
          height: AppIsland.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 28,
                child: Icon(
                  icon,
                  color: selected
                      ? cs.onSecondaryContainer
                      : cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                // Col testo grande la parola si ferma a 14 (come nel padel).
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 14 / (base.fontSize ?? 12)),
                style: base.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? cs.onSurface : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Annulla ("Annulla" piccolo, il nome in grassetto sotto) e Ripeti.
class _UndoSegment extends StatelessWidget {
  const _UndoSegment();

  /// Due righe in 64 dp: il testo cresce fino a 1,3.
  static const double _maxScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScrutinyProvider>();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final last = p.lastVotedIndex;
    final redo = p.nextRedoIndex;
    final fullName = last == null
        ? null
        : localizedCandidateName(l10n, p.candidates[last]);
    final fg = p.canUndo ? cs.onSurface : cs.onSurface.withValues(alpha: 0.38);
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxScale);

    final undo = Semantics(
      button: true,
      enabled: p.canUndo,
      label: fullName == null ? l10n.undo : l10n.undoLastVote(fullName),
      excludeSemantics: true,
      onTap: p.canUndo ? p.undo : null,
      child: Tooltip(
        message: l10n.undoTooltip,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: p.canUndo ? p.undo : null,
          borderRadius: BorderRadius.circular(AppShapes.medium),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            child: Row(
              children: [
                Icon(Icons.undo, color: fg),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final nameStyle = theme.textTheme.labelLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                      );
                      final name = fullName == null
                          ? null
                          : undoLabelParts(
                              verb: '',
                              name: fullName,
                              width: box.maxWidth,
                              style: nameStyle,
                              textScaler: scaler,
                              textDirection: Directionality.of(context),
                            ).$2;
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Se neanche la forma corta entra (320 dp, testo
                          // grande) si rimpicciolisce invece di tagliarsi
                          // (BUG-028).
                          _ShrinkToFit(
                            Text(
                              l10n.undo,
                              maxLines: 1,
                              textScaler: scaler,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: p.canUndo ? cs.onSurfaceVariant : fg,
                              ),
                            ),
                          ),
                          if (name != null)
                            _undoName(
                              context,
                              name,
                              nameStyle,
                              scaler,
                              box.maxWidth,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        Expanded(
          child: SizedBox(height: AppIsland.height, child: undo),
        ),
        IconButton(
          // Ripeti dice cosa ripete, come Annulla (UI Constitution, UndoBar).
          tooltip: redo == null || redo >= p.candidates.length
              ? l10n.redoTooltip
              : l10n.redoLastVote(
                  localizedCandidateName(l10n, p.candidates[redo]),
                ),
          style:
              IconButton.styleFrom(
                minimumSize: const Size.square(AppSpacing.xxxl),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppShapes.medium),
                ),
              ).copyWith(
                // Bordo quando serve, nessuno da spento.
                side: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? BorderSide.none
                      : BorderSide(color: cs.outline),
                ),
              ),
          onPressed: p.canRedo ? p.redo : null,
          icon: const Icon(Icons.redo),
        ),
      ],
    );
  }
}

/// Archivio: "Nuovo scrutinio" nell'isola, al posto di Annulla.
class _NewScrutinySegment extends StatelessWidget {
  const _NewScrutinySegment({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.xxxl),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.large),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.add),
        label: Text(
          context.l10n.newScrutiny,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.fade,
        ),
      ),
    );
  }
}

/// Le parti del testo di Annulla: il verbo (anche vuoto) e il nome in
/// grassetto, scelte perché entrino in [width] senza puntini.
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

/// Il nome sotto "Annulla": si stringe fino a tre quarti; oltre sfuma, perché
/// più piccolo non si leggerebbe.
Widget _undoName(
  BuildContext context,
  String name,
  TextStyle style,
  TextScaler scaler,
  double maxWidth,
) {
  // In pixel già ingranditi: l'ingrandimento di Android 14+ non è lineare
  // (BUG-029).
  final px = style.copyWith(fontSize: scaler.scale(style.fontSize ?? 14));
  final painter = TextPainter(
    text: TextSpan(text: name, style: px),
    textDirection: Directionality.of(context),
    textScaler: TextScaler.noScaling,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  final scale = width <= maxWidth
      ? 1.0
      : (maxWidth / width * 0.97).clamp(0.75, 1.0).toDouble();
  return Text(
    name,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.fade,
    textScaler: TextScaler.noScaling,
    style: px.copyWith(fontSize: px.fontSize! * scale),
  );
}

/// Una riga che, se non entra, si rimpicciolisce allineata all'inizio.
class _ShrinkToFit extends StatelessWidget {
  const _ShrinkToFit(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}
