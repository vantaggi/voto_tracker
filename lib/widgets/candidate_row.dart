import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/app_haptics.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';
import 'package:voto_tracker/theme/trend_colors.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/edit_candidate_dialog.dart';
import 'package:voto_tracker/widgets/fit_text.dart';
import 'package:voto_tracker/widgets/number_roll.dart';
import 'package:voto_tracker/widgets/tally_marks.dart';

const _tabular = [FontFeature.tabularFigures()];

// Misure orizzontali della riga, strette quanto basta perché un nome e
// cognome stia su una riga a 360 dp (BUG-023): margini e spazio dopo il
// pallino da 12, pallino da 32, + da 56.
const double _rowPadding = AppSpacing.m;
const double _countWidth = 44;
const double _plusSize = 56;

/// Sotto questa larghezza il nome va sempre sulla sua riga.
const double _minNameRoom = 72;
const double _dotSize = 32;
const double _nameStart = _rowPadding + _dotSize + AppSpacing.m;

/// Candidati reali in una sola card, una riga ciascuno (R3). L'ordine resta
/// quello di inserimento: il + non si sposta sotto il dito dopo un voto, la
/// posizione in classifica è nel pallino.
class CandidateGroup extends StatelessWidget {
  const CandidateGroup({super.key});

  @override
  Widget build(BuildContext context) {
    final candidates = context.watch<ScrutinyProvider>().candidates;
    return _RowsCard(
      indexes: [
        for (var i = 0; i < candidates.length; i++)
          if (!candidates[i].isTechnical) i,
      ],
    );
  }
}

/// Schede bianche e nulle (R3): stessa funzione dei candidati, righe più basse
/// e + tonale, sotto il titolo "Altre schede".
class OtherBallotsGroup extends StatelessWidget {
  const OtherBallotsGroup({super.key});

  @override
  Widget build(BuildContext context) {
    final candidates = context.watch<ScrutinyProvider>().candidates;
    final indexes = [
      for (var i = 0; i < candidates.length; i++)
        if (candidates[i].isTechnical) i,
    ];
    if (indexes.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            AppSpacing.l,
            AppSpacing.l,
            AppSpacing.s,
          ),
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.otherBallots,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        ),
        _RowsCard(indexes: indexes, compact: true),
      ],
    );
  }
}

class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.indexes, this.compact = false});

  final List<int> indexes;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var k = 0; k < indexes.length; k++) ...[
            if (k > 0) const Divider(indent: _nameStart),
            CandidateRow(index: indexes[k], compact: compact),
          ],
        ],
      ),
    );
  }
}

/// Una riga di conteggio: pallino (colore e posizione), nome, percentuale con
/// tendenza e barretta della quota; a destra −, voti e + pieno da 56 dp.
/// Toccare il nome apre "Modifica nome".
class CandidateRow extends StatelessWidget {
  const CandidateRow({super.key, required this.index, this.compact = false});

  final int index;

  /// Schede bianche e nulle: riga più bassa, + tonale da 48 dp.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScrutinyProvider>();
    final c = provider.candidates[index];
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tt = theme.textTheme;
    final name = localizedCandidateName(l10n, c);
    final total = provider.totalVotesAssigned;
    final pct = c.getPercentage(total);
    final percent = formatPercent(context, pct);
    final canAdd = provider.remainingVotes > 0;
    final nameHint = total == 0 && provider.hasDefaultName(index);

    void vote(bool increment) {
      // Un impulso breve solo sul voto dato; niente sul − e sull'annulla,
      // che correggono (UI Constitution, 05-motion Haptics).
      // Due impulsi quando questo voto completa lo scrutinio.
      final scrutiny = context.read<ScrutinyProvider>();
      scrutiny.vote(index, increment: increment);
      if (increment) {
        scrutiny.remainingVotes <= 0
            ? AppHaptics.completed()
            : AppHaptics.counted();
      }
    }

    Widget nameTap(Widget child) => Tooltip(
      message: l10n.editName,
      triggerMode: TooltipTriggerMode.manual,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppShapes.small),
        onTap: () => showEditCandidateDialog(context, index),
        child: Semantics(
          label: l10n.candidateRowSemantics(name, c.votes, percent),
          hint: nameHint ? l10n.nameHint : null,
          excludeSemantics: true,
          child: child,
        ),
      ),
    );

    final controls = <Widget>[
      IconButton(
        onPressed: c.votes > 0 ? () => vote(false) : null,
        icon: Icon(Icons.remove, semanticLabel: l10n.removeVoteFor(name)),
      ),
      SizedBox(
        width: _countWidth,
        child: ExcludeSemantics(
          child: NumberRoll(
            value: c.votes,
            style: (compact ? tt.titleLarge : tt.headlineSmall)?.copyWith(
              fontWeight: FontWeight.bold,
              fontFeatures: _tabular,
            ),
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.xs),
      compact
          ? IconButton.filledTonal(
              onPressed: canAdd ? () => vote(true) : null,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(AppTouch.minTarget),
              ),
              icon: Icon(Icons.add, semanticLabel: l10n.addVoteFor(name)),
            )
          // + Material 3 Expressive (UI-012): quadrato morbido da 56 dp
          // che cambia forma alla pressione, senza cambiare posto.
          : IconButtonTheme(
              data: const IconButtonThemeData(
                variant: StyleVariant.material3Expressive,
              ),
              child: IconButton.filled(
                onPressed: canAdd ? () => vote(true) : null,
                iconSize: 28,
                style: IconButton.styleFrom(
                  sizeVariant: ButtonSizeVariant.medium,
                  shapeVariant: ButtonShapeVariant.square,
                  minimumSize: const Size.square(_plusSize),
                  fixedSize: const Size.square(_plusSize),
                ).merge(_disabledPlus(theme.colorScheme)),
                icon: Icon(Icons.add, semanticLabel: l10n.addVoteFor(name)),
              ),
            ),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 64 : 84),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _rowPadding,
          vertical: AppSpacing.s,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final controlsWidth =
                AppTouch.minTarget +
                _countWidth +
                AppSpacing.xs +
                (compact ? AppTouch.minTarget : _plusSize);
            final nameRoom =
                constraints.maxWidth - _dotSize - AppSpacing.m - controlsWidth;
            if (!_namesNeedOwnLine(context, provider, nameRoom, compact)) {
              return Row(
                children: [
                  _RankDot(candidate: c, compact: compact),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: nameTap(
                      _NameAndShare(
                        candidate: c,
                        name: name,
                        percent: percent,
                        showTrend: total > 0,
                        compact: compact,
                        nameHint: nameHint,
                      ),
                    ),
                  ),
                  ...controls,
                ],
              );
            }
            // Schermo stretto o testo grande: il nome prende tutta la riga e
            // i pulsanti scendono sotto, invece di spezzare le parole a metà
            // (controllo UI, voce 2). Vale per tutte le righe insieme e non
            // cambia durante il voto, quindi i + non si spostano (FIX-015).
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                nameTap(
                  Row(
                    children: [
                      _RankDot(candidate: c, compact: compact),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: FitText(
                            name,
                            style: compact ? tt.titleSmall : tt.titleMedium,
                            maxLines: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const SizedBox(width: _dotSize + AppSpacing.m),
                    Expanded(
                      child: ExcludeSemantics(
                        child: _NameAndShare(
                          candidate: c,
                          name: name,
                          percent: percent,
                          showTrend: total > 0,
                          compact: compact,
                          showName: false,
                          nameHint: nameHint,
                        ),
                      ),
                    ),
                    ...controls,
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Vero se la parola più lunga di un nome qualsiasi non entra accanto ai
  /// pulsanti nemmeno stringendo il carattere: allora tutte le righe mettono
  /// il nome sopra.
  static bool _namesNeedOwnLine(
    BuildContext context,
    ScrutinyProvider provider,
    double room,
    bool compact,
  ) {
    if (room < _minNameRoom) return true;
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final style = DefaultTextStyle.of(context).style
        .merge(compact ? tt.titleSmall : tt.titleMedium);
    for (final other in provider.candidates) {
      if (other.isTechnical != compact) continue;
      final scale = FitText.fitScale(
        context,
        localizedCandidateName(l10n, other),
        style,
        room,
      );
      final full = FitText.fitScale(
        context,
        localizedCandidateName(l10n, other),
        style,
        room,
        minScale: 0,
      );
      if (full < scale) return true;
      // Anche il nome intero deve stare nelle sue due righe (BUG-028).
      if (!FitText.fitsLines(
        context,
        localizedCandidateName(l10n, other),
        style,
        room,
        2,
        scale,
      )) {
        return true;
      }
    }
    return false;
  }
}

/// A scrutinio completo il + resta al suo posto ma diventa un contorno vuoto:
/// il blocco grigio pieno del disabilitato standard sembrava un tasto rotto
/// e nel tema scuro uno ancora attivo (BUG-024).
ButtonStyle _disabledPlus(ColorScheme cs) => ButtonStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? Colors.transparent : null,
  ),
  side: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled)
        ? BorderSide(color: cs.onSurface.withValues(alpha: 0.12))
        : null,
  ),
);

class _RankDot extends StatelessWidget {
  const _RankDot({required this.candidate, required this.compact});

  final Candidate candidate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final showRank = !compact && candidate.rank > 0 && candidate.votes > 0;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: _dotSize / 2,
        backgroundColor: candidate.color,
        child: showRank
            ? Text(
                '${candidate.rank}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: CandidatePalette.onColor(candidate.color),
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
    );
  }
}

class _NameAndShare extends StatelessWidget {
  const _NameAndShare({
    required this.candidate,
    required this.name,
    required this.percent,
    required this.showTrend,
    required this.compact,
    this.showName = true,
    this.nameHint = false,
  });

  /// "✎ Dai un nome" al posto della percentuale (ONB-001).
  final bool nameHint;

  final Candidate candidate;
  final String name;
  final String percent;
  final bool showTrend;
  final bool compact;

  /// Falso quando il nome sta già sulla riga sopra (schermi stretti).
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final previous = candidate.previousPercentage;
    final delta = showTrend && previous != null
        ? candidate.getPercentage(
                context.read<ScrutinyProvider>().totalVotesAssigned,
              ) -
              previous
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mai una parola spezzata a metà: se il nome più lungo non entra il
          // carattere si stringe un poco, poi i puntini.
          if (showName) ...[
            FitText(
              name,
              style: compact ? tt.titleSmall : tt.titleMedium,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          // Nome ancora da dare, a scrutinio vuoto (ONB-001): il suggerimento
          // prende il posto di "0,0%" e ha la sua altezza.
          if (nameHint)
            const _NameHint()
          else
            // Una riga sola: se la tendenza andasse a capo la riga crescerebbe
            // e i + sotto si sposterebbero durante il voto (FIX-015).
            Row(
              children: [
                Flexible(
                  child: FitText(
                    percent,
                    minScale: 0.6,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                if (delta != null) ...[
                  const SizedBox(width: AppSpacing.s),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: _Trend(delta: delta),
                    ),
                  ),
                ],
              ],
            ),
          // Le stanghette dello scrutatore al posto della barretta della
          // quota (UI-012): stessa altezza per qualunque numero di voti.
          if (!compact) ...[
            const SizedBox(height: AppSpacing.xs),
            TallyMarks(votes: candidate.votes, color: candidate.color),
          ],
        ],
      ),
    );
  }
}

/// Freccia e punti percentuali rispetto al risultato precedente.
class _Trend extends StatelessWidget {
  const _Trend({required this.delta});

  final double delta;

  @override
  Widget build(BuildContext context) {
    final trend = TrendColors.of(context);
    final color = delta >= 0 ? trend.positive : trend.negative;
    final points = formatPercent(context, delta.abs());
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          delta >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
          size: 14,
          color: color,
        ),
        Text(
          points.substring(0, points.length - 1),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// "✎ Dai un nome" sotto un nome predefinito (ONB-001). Se il testo non
/// entra senza stringersi troppo resta solo la matita: mai una frase tagliata.
class _NameHint extends StatelessWidget {
  const _NameHint();

  static const double _iconSize = 16;

  /// Sotto questa scala il suggerimento sarebbe troppo piccolo: resta la
  /// matita (a 320 dp col testo al 130%).
  static const double _minScale = 0.7;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final text = context.l10n.nameHint;
    final style = DefaultTextStyle.of(context).style
        .merge(tt.bodyMedium?.copyWith(color: cs.primary));
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final room = constraints.maxWidth - _iconSize - AppSpacing.xs;
          final fits =
              FitText.fitScale(
                context,
                text,
                style,
                room,
                wholeLine: true,
                minScale: 0,
              ) >=
              _minScale;
          return Row(
            key: const ValueKey('nameHint'),
            children: [
              // Tiene l'altezza della riga di "0,0%" anche con la sola matita:
              // al primo voto i + non si spostano (FIX-015).
              ExcludeSemantics(child: Text('\u200B', style: style)),
              Icon(Icons.edit_outlined, size: _iconSize, color: cs.primary),
              if (fits) ...[
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: FitText(text, minScale: 0.8, style: style)),
              ],
            ],
          );
        },
      ),
    );
  }
}
