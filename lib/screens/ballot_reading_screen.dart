import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/widgets/fit_text.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/app_haptics.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';
import 'package:voto_tracker/theme/app_motion.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/app_island.dart';
import 'package:voto_tracker/widgets/tally_marks.dart';
import 'package:voto_tracker/widgets/keep_screen_on.dart';
import 'package:voto_tracker/widgets/vote_stacked_bar.dart';

/// Altezza minima e massima di una tessera candidato.
const double _minTileHeight = 88;
const double _maxTileHeight = 300;

/// Da questa altezza il nome sulla tessera usa il carattere più grande.
const double _largeNameFrom = 160;

/// Altezza delle tessere di bianche e nulle.
const double _technicalTileHeight = 72;

/// Scala massima del testo nelle tessere: i nomi dei candidati sono già
/// grandi (24-28 sp) e restano fissi come su un tabellone; bianche e nulle
/// crescono fino a 1,3 volte.
const double _tileNameMaxScale = 1.0;
const double _technicalNameMaxScale = 1.3;

/// Durata del lampo sulla tessera toccata.

/// Modalità "lettura scheda" (FEAT-006, ridisegno S4): una tessera grande per
/// candidato che riempie lo schermo, bianche e nulle più piccole in fondo,
/// barra Annulla con il nome dell'ultima scheda. Pensata per chi legge le
/// schede ad alta voce e registra con una mano sola.
class BallotReadingScreen extends StatefulWidget {
  const BallotReadingScreen({super.key});

  /// Pausa dopo ogni scheda: un doppio tocco involontario non conta due voti.
  static const Duration tapGuard = Duration(milliseconds: 350);

  @override
  State<BallotReadingScreen> createState() => _BallotReadingScreenState();
}

class _BallotReadingScreenState extends State<BallotReadingScreen> {
  Timer? _guard;
  int? _guardIndex;

  @override
  void dispose() {
    _guard?.cancel();
    super.dispose();
  }

  /// Registra la scheda; se la ignora (tocco troppo ravvicinato o scrutinio
  /// pieno) dice perché, per il segno sul riquadro.
  /// null se contata, altrimenti il motivo da mostrare sul riquadro.
  _Rejection? _record(ScrutinyProvider provider, int index) {
    if (_guard?.isActive ?? false) {
      return _guardIndex == index ? _Rejection.same : _Rejection.other;
    }
    if (provider.remainingVotes <= 0) return _Rejection.other;
    _guardIndex = index;
    _guard = Timer(BallotReadingScreen.tapGuard, () {});
    provider.vote(index);
    // Un impulso breve per scheda, due all'ultima (05-motion Haptics).
    provider.remainingVotes <= 0
        ? AppHaptics.completed()
        : AppHaptics.counted();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final provider = context.watch<ScrutinyProvider>();
    final scrutiny = provider.currentScrutiny;
    final total = provider.settings.totalVoters;
    final counted = provider.totalVotesAssigned;
    final complete = provider.remainingVotes <= 0;
    final candidates = provider.candidates;
    final real = [
      for (var i = 0; i < candidates.length; i++)
        if (!candidates[i].isTechnical) i,
    ];
    final technical = [
      for (var i = 0; i < candidates.length; i++)
        if (candidates[i].isTechnical) i,
    ];

    return KeepScreenOn(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                scrutiny == null
                    ? l10n.ballotReadingTitle
                    : scrutinyDisplayTitle(context, scrutiny),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (scrutiny != null)
                Text(
                  l10n.ballotReadingTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.s,
                    AppSpacing.l,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          complete
                              ? l10n.countingComplete
                              : l10n.ballotNumber(counted + 1, total),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (counted == 0)
                        Text(
                          l10n.ballotHint,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.m),
                      VoteStackedBar(
                        total: total,
                        height: AppSpacing.s,
                        segments: [
                          for (final c in candidates)
                            (color: c.color, votes: c.votes),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.l),
                      Expanded(
                        child: complete
                            ? const _DonePanel()
                            : _CandidateGrid(
                                indexes: real,
                                onTap: (i) => _record(provider, i),
                              ),
                      ),
                      if (!complete && technical.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.m),
                        Row(
                          children: [
                            for (final (n, i) in technical.indexed) ...[
                              if (n > 0) const SizedBox(width: AppSpacing.m),
                              Expanded(
                                child: _TechnicalTile(
                                  key: ValueKey('ballot-$i'),
                                  candidate: candidates[i],
                                  onPressed: () => _record(provider, i),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.l),
                    ],
                  ),
                ),
              ),
              const UndoIsland(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tessere dei candidati: riempiono l'altezza disponibile (88–300dp), in due
/// colonne, tre con più di quattro candidati su uno schermo largo.
class _CandidateGrid extends StatelessWidget {
  const _CandidateGrid({required this.indexes, required this.onTap});

  final List<int> indexes;
  final _Rejection? Function(int index) onTap;

  @override
  Widget build(BuildContext context) {
    final candidates = context.watch<ScrutinyProvider>().candidates;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            indexes.length > 4 &&
                constraints.maxWidth >= AppDimensions.compactBreakpoint
            ? 3
            : 2;
        final rows = (indexes.length / columns).ceil();
        final height =
            ((constraints.maxHeight - AppSpacing.m * (rows - 1)) / rows).clamp(
              _minTileHeight,
              _maxTileHeight,
            );
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.m,
            crossAxisSpacing: AppSpacing.m,
            mainAxisExtent: height,
          ),
          itemCount: indexes.length,
          itemBuilder: (context, n) {
            final i = indexes[n];
            return _CandidateTile(
              key: ValueKey('ballot-$i'),
              candidate: candidates[i],
              large: height >= _largeNameFrom,
              onPressed: () => onTap(i),
            );
          },
        );
      },
    );
  }
}

/// Tessera di un candidato: nome grande, voti piccoli nell'angolo (D5), un
/// lampo del colore del testo quando la scheda è registrata.
class _CandidateTile extends StatefulWidget {
  const _CandidateTile({
    super.key,
    required this.candidate,
    required this.large,
    required this.onPressed,
  });

  final Candidate candidate;
  final bool large;
  final _Rejection? Function() onPressed;

  @override
  State<_CandidateTile> createState() => _CandidateTileState();
}

class _CandidateTileState extends State<_CandidateTile> {
  bool _flash = false;
  _Rejection? _rejected;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap() {
    final rejection = widget.onPressed();
    if (rejection != null) {
      _announceRejection(context, rejection, widget.candidate);
      setState(() => _rejected = rejection);
      _timer?.cancel();
      _timer = Timer(_rejectionShown, () {
        if (mounted) setState(() => _rejected = null);
      });
      return;
    }
    _rejected = null;
    setState(() => _flash = true);
    _timer?.cancel();
    _timer = Timer(AppMotion.fast, () {
      if (mounted) setState(() => _flash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final c = widget.candidate;
    final onColor = CandidatePalette.onColor(c.color);
    final name = localizedCandidateName(l10n, c);
    return Semantics(
      button: true,
      label: l10n.ballotTileSemantics(name, c.votes),
      excludeSemantics: true,
      onTap: _tap,
      child: Material(
        color: c.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.large),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _tap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                // Sopra e sotto lo spazio di numero e stanghette: il nome non
                // li tocca mai e resta al centro (BUG-029).
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppDimensions.tallyHeightLarge + AppSpacing.m,
                ),
                // Il nome è già grande (24-28 sp): ingrandito, le parole non
                // stanno più nella tessera e si spezzano a metà. Come sui
                // display da guardare di sfuggita resta fisso (UI
                // Constitution, Typography); il resto della pagina scala.
                child: Center(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: _tileNameMaxScale,
                    // A capo solo fra le parole (BUG-028).
                    child: FitText(
                      name,
                      maxLines: 3,
                      minScale: 0.45,
                      keepLineHeight: false,
                      textAlign: TextAlign.center,
                      style:
                          (widget.large ? tt.headlineMedium : tt.headlineSmall)
                              ?.copyWith(
                                color: onColor,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.s,
                right: AppSpacing.s,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: _tileNameMaxScale,
                  child: _CountChip(votes: c.votes, color: onColor),
                ),
              ),
              if (_rejected case final rejection?)
                PositionedDirectional(
                  start: AppSpacing.s,
                  end: AppSpacing.s,
                  bottom: AppSpacing.s,
                  child: _RejectionChip(rejection: rejection),
                )
              else
                // Le stesse stanghette della Home, più grandi (UI-012).
                PositionedDirectional(
                  start: AppSpacing.l,
                  end: AppSpacing.l,
                  bottom: AppSpacing.m,
                  child: TallyMarks(
                    votes: c.votes,
                    color: onColor,
                    height: AppDimensions.tallyHeightLarge,
                  ),
                ),
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _flash ? 0.35 : 0,
                  duration: AppMotion.of(context, AppMotion.fast),
                  child: ColoredBox(color: onColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Numero di voti nell'angolo della tessera.
class _CountChip extends StatelessWidget {
  const _CountChip({required this.votes, required this.color});

  final int votes;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppShapes.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          '$votes',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Bianche e nulle: tessere basse con bordo, in fondo.
class _TechnicalTile extends StatefulWidget {
  const _TechnicalTile({
    super.key,
    required this.candidate,
    required this.onPressed,
  });

  final Candidate candidate;
  final _Rejection? Function() onPressed;

  @override
  State<_TechnicalTile> createState() => _TechnicalTileState();
}

class _TechnicalTileState extends State<_TechnicalTile> {
  _Rejection? _rejected;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap() {
    final rejection = widget.onPressed();
    _timer?.cancel();
    if (rejection != null) {
      _announceRejection(context, rejection, widget.candidate);
      _timer = Timer(_rejectionShown, () {
        if (mounted) setState(() => _rejected = null);
      });
    }
    setState(() => _rejected = rejection);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final candidate = widget.candidate;
    // «Bianca» e «Nulla», come si dice ad alta voce (voce 19).
    final name = candidate.type == CandidateType.blank
        ? l10n.ballotBlankShort
        : l10n.ballotSpoiledShort;
    // Altezza minima, non fissa: col testo grande la tessera cresce invece
    // di tagliare il nome.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _technicalTileHeight),
      child: OutlinedButton(
        onPressed: _tap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.large),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppSpacing.s / 2 + AppSpacing.xs,
              backgroundColor: candidate.color,
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: _rejected != null
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _RejectionChip(rejection: _rejected!),
                    )
                  : MediaQuery.withClampedTextScaling(
                      maxScaleFactor: _technicalNameMaxScale,
                      child: FitText(
                        name,
                        maxLines: 2,
                        style: tt.titleMedium?.copyWith(color: cs.onSurface),
                      ),
                    ),
            ),
            // Un po' d'aria fra il nome e il numero col testo grande
            // (BUG-030).
            const SizedBox(width: AppSpacing.s),
            Text(
              '${candidate.votes}',
              style: tt.titleMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A scrutinio completo: esito e ritorno al conteggio.
class _DonePanel extends StatelessWidget {
  const _DonePanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<ScrutinyProvider>();
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final label = localizedWinnerLabel(l10n, provider.winnerStatus);
    return Center(
      child: Card.filled(
        color: cs.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.task_alt, size: AppSpacing.xxxl, color: cs.primary),
              const SizedBox(height: AppSpacing.m),
              if (label != null)
                Text(
                  label,
                  style: tt.labelLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                    letterSpacing: 1.2,
                  ),
                ),
              if (label != null)
                Text(
                  localizedOutcomeHeadline(
                    l10n,
                    provider.winnerStatus,
                    provider.winnerName,
                  ),
                  textAlign: TextAlign.center,
                  style: tt.headlineSmall?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: AppSpacing.l),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: Text(l10n.ballotBackToCount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Perché un tocco non è stato contato (UI Constitution: un input non si
/// scarta mai in silenzio): secondo tocco sullo stesso riquadro, quindi il
/// voto c'è già, o tocco su un altro riquadro troppo presto (o a scrutinio
/// pieno). Il blocco vale per tutti i riquadri: nessuno legge due schede in
/// 350 ms, quindi un secondo tocco così veloce è un errore.
enum _Rejection { same, other }

/// Quanto resta visibile il segno sul riquadro: abbastanza per l'occhiata di
/// ritorno dal foglio.
const Duration _rejectionShown = Duration(seconds: 2);

/// Lo dice anche al lettore di schermo, che non vede la targhetta.
void _announceRejection(
  BuildContext context,
  _Rejection rejection,
  Candidate candidate,
) {
  final l10n = context.l10n;
  final name = localizedCandidateName(l10n, candidate);
  SemanticsService.sendAnnouncement(
    View.of(context),
    rejection == _Rejection.same
        ? l10n.ballotAlreadyCountedAnnounce(name)
        : l10n.ballotNotCountedAnnounce(name),
    Directionality.of(context),
  );
}

/// Targhetta sul riquadro toccato: "Già contata" (neutra, il voto c'è) o
/// "Non contata" (colore d'errore). Niente "ritocca": spingerebbe a contare
/// due volte. Va a capo invece di troncarsi.
class _RejectionChip extends StatelessWidget {
  const _RejectionChip({required this.rejection});

  final _Rejection rejection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final same = rejection == _Rejection.same;
    final fg = same ? cs.onSurface : cs.onErrorContainer;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: same ? cs.surface : cs.errorContainer,
          borderRadius: BorderRadius.circular(AppShapes.small),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              same ? Icons.check : Icons.cancel_outlined,
              size: 20,
              color: fg,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                same ? l10n.ballotAlreadyCounted : l10n.ballotNotCounted,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: fg, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
