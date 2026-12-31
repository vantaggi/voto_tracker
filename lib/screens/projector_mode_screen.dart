import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/theme/app_theme.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';
import 'package:voto_tracker/theme/app_motion.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/fit_text.dart';
import 'package:voto_tracker/widgets/keep_screen_on.dart';
import 'package:voto_tracker/widgets/vote_stacked_bar.dart';

/// Altezza minima e massima di una riga della classifica.
const double _minRowHeight = 56;

/// Telefono in orizzontale (controllo UI, voce 20): sotto questa altezza
/// titolo e righe si stringono perché tutta la classifica stia in vista.
const double _shortHeight = 400;
const double _shortMinRowHeight = 36;

/// Sotto questa larghezza (telefono in verticale) la percentuale va sotto i
/// voti, così il nome ha la riga quasi intera.
const double _narrowWidth = 480;

/// Fin dove si stringe il nome prima dei puntini: con i nomi lunghi a 320 dp
/// e il testo al 200% una parola intera resta leggibile da lontano.
const double _nameMinScale = 0.4;

/// Sotto questa frazione del carattere, pur di stare su due righe, il nome
/// passa a una riga sola.
const double _nameMinHeightScale = 0.7;
const double _maxRowHeight = 160;

/// Spazio tra le righe.
const double _rowGap = AppSpacing.s;

/// Per quanto resta visibile la × dopo un tocco.
const Duration _controlsTimeout = Duration(seconds: 3);

/// Durata del riordino animato delle righe.

/// Modalità proiettore (ridisegno S5): schermo intero senza barre di sistema,
/// tema scuro, intestazione con titolo, schede e barra impilata, classifica
/// che riempie l'altezza e si riordina con un'animazione. Bianche e nulle
/// stanno in una riga a parte in fondo (D4). Un tocco mostra la × per uscire.
/// P9: una riga parlata per candidato, esito annunciato appena cambia,
/// testo di sistema limitato a 1,5x e nessun overflow sul telefono.
class ProjectorModeScreen extends StatefulWidget {
  const ProjectorModeScreen({super.key});

  @override
  State<ProjectorModeScreen> createState() => _ProjectorModeScreenState();
}

class _ProjectorModeScreenState extends State<ProjectorModeScreen> {
  bool _controls = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _scheduleHide();
  }

  @override
  void dispose() {
    _hide?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _scheduleHide() {
    _hide?.cancel();
    _hide = Timer(_controlsTimeout, () {
      if (mounted) setState(() => _controls = false);
    });
  }

  void _showControls() {
    setState(() => _controls = true);
    _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    // Tema scuro sempre: più contrasto nelle stanze buie.
    return KeepScreenOn(
      child: Theme(
        data: MediaQuery.highContrastOf(context)
            ? context.read<AppThemes>().highContrastDark
            : context.read<AppThemes>().dark,
        child: Builder(
          builder: (context) {
            final cs = Theme.of(context).colorScheme;
            // I testi sono già enormi: oltre 1,5x uscirebbero dallo schermo.
            return MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.5,
              child: Scaffold(
                backgroundColor: cs.surface,
                body: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _showControls,
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: SafeArea(child: _ProjectorBody()),
                      ),
                      Positioned(
                        top: AppSpacing.l,
                        right: AppSpacing.l,
                        child: SafeArea(
                          child: AnimatedOpacity(
                            opacity: _controls ? 1 : 0,
                            duration: AppMotion.of(context, AppMotion.fast),
                            child: IgnorePointer(
                              ignoring: !_controls,
                              child: IconButton.filledTonal(
                                tooltip: MaterialLocalizations.of(context)
                                    .closeButtonTooltip,
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(Icons.close),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProjectorBody extends StatelessWidget {
  const _ProjectorBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScrutinyProvider>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final short = constraints.maxHeight < _shortHeight;
        final compact =
            short || constraints.maxWidth < AppDimensions.compactBreakpoint;
        final side = constraints.maxWidth < AppDimensions.compactBreakpoint
            ? AppSpacing.l
            : AppSpacing.xxl;
        final vertical = short ? AppSpacing.m : AppSpacing.l;
        return Padding(
          padding: EdgeInsets.fromLTRB(side, vertical, side, vertical),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(provider: provider, compact: compact, short: short),
              SizedBox(height: short ? AppSpacing.m : AppSpacing.xl),
              Expanded(
                child: _Ranking(
                  provider: provider,
                  compact: compact,
                  short: short,
                ),
              ),
              _TechnicalFooter(provider: provider, short: short),
            ],
          ),
        );
      },
    );
  }
}

/// Titolo, schede contate, barra impilata ed esito.
class _Header extends StatelessWidget {
  const _Header({
    required this.provider,
    required this.compact,
    required this.short,
  });

  final ScrutinyProvider provider;
  final bool compact;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final scrutiny = provider.currentScrutiny;
    final label = provider.hasWinner
        ? localizedWinnerLabel(l10n, provider.winnerStatus)
        : null;
    final outcomeColor = provider.isInconclusive ? cs.tertiary : cs.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Lascia posto alla ×.
          padding: const EdgeInsets.only(right: AppTouch.minTarget),
          // Il titolo si stringe un poco prima dei puntini.
          child: FitText(
            scrutiny == null
                ? l10n.projectorMode
                : scrutinyDisplayTitle(context, scrutiny),
            maxLines: 1,
            style: (compact ? tt.titleLarge : tt.headlineSmall)?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        if (!short) const SizedBox(height: AppSpacing.xs),
        Text(
          [
            l10n.homeSubtitle(
              provider.totalVotesAssigned,
              provider.settings.totalVoters,
            ),
            if (provider.remainingVotes > 0)
              l10n.summaryRemaining(provider.remainingVotes)
            else
              l10n.summaryCompleted,
          ].join(' · '),
          style: (compact ? tt.titleMedium : tt.headlineSmall)?.copyWith(
            color: cs.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(height: short ? AppSpacing.s : AppSpacing.m),
        VoteStackedBar(
          total: provider.settings.totalVoters,
          height: short ? AppSpacing.s : AppSpacing.m,
          segments: [
            for (final c in [
              ...provider.sortedCandidates.where((c) => !c.isTechnical),
              ...provider.candidates.where((c) => c.isTechnical),
            ])
              (color: c.color, votes: c.votes),
          ],
        ),
        if (label != null) ...[
          SizedBox(height: short ? AppSpacing.s : AppSpacing.l),
          // P9: l'esito viene annunciato appena cambia.
          Semantics(
            liveRegion: true,
            container: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: tt.titleLarge?.copyWith(
                      color: outcomeColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextSpan(
                    text: localizedOutcomeHeadline(
                      l10n,
                      provider.winnerStatus,
                      provider.winnerName,
                    ),
                    style:
                        (short
                                ? tt.headlineSmall
                                : compact
                                ? tt.headlineMedium
                                : tt.displaySmall)
                            ?.copyWith(
                              color: outcomeColor,
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Classifica dei candidati: le righe si dividono l'altezza (56–160dp) e si
/// spostano con un'animazione quando cambia l'ordine.
class _Ranking extends StatelessWidget {
  const _Ranking({
    required this.provider,
    required this.compact,
    required this.short,
  });

  final ScrutinyProvider provider;
  final bool compact;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final all = provider.candidates;
    final ranked = provider.sortedCandidates
        .where((c) => !c.isTechnical)
        .toList();
    final counted = provider.totalVotesAssigned;
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = ranked.length;
        final gap = short ? AppSpacing.xs : _rowGap;
        final rowHeight = ((constraints.maxHeight - gap * (n - 1)) / n).clamp(
          short ? _shortMinRowHeight : _minRowHeight,
          _maxRowHeight,
        );
        final height = n * rowHeight + (n - 1) * gap;
        return SingleChildScrollView(
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                // Ordine fisso dei figli (per indice), posizione dalla
                // classifica: così ogni riga scivola al suo posto.
                for (final c in all.where((c) => !c.isTechnical))
                  AnimatedPositioned(
                    key: ValueKey(all.indexOf(c)),
                    duration: AppMotion.of(context, AppMotion.surface),
                    curve: Curves.easeInOutCubic,
                    left: 0,
                    right: 0,
                    top: ranked.indexOf(c) * (rowHeight + gap),
                    height: rowHeight,
                    child: _ProjectorRow(
                      position: ranked.indexOf(c) + 1,
                      candidate: c,
                      totalVotes: counted,
                      height: rowHeight,
                      compact: compact,
                      narrow: constraints.maxWidth < _narrowWidth,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Una riga: posizione, nome, barra della quota sulle schede contate,
/// percentuale e voti.
class _ProjectorRow extends StatelessWidget {
  const _ProjectorRow({
    required this.position,
    required this.candidate,
    required this.totalVotes,
    required this.height,
    required this.compact,
    required this.narrow,
  });

  final int position;
  final Candidate candidate;
  final int totalVotes;
  final double height;

  /// Telefono in verticale: margini più stretti.
  final bool compact;

  /// Riga stretta: la percentuale va sotto i voti.
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final percentage = candidate.getPercentage(totalVotes);
    final share = totalVotes > 0 ? candidate.votes / totalVotes : 0.0;
    final isFirst = position == 1 && candidate.votes > 0;
    final name = localizedCandidateName(l10n, candidate);
    final gap = compact ? AppSpacing.m : AppSpacing.xl;
    final big = height >= 96;
    final percent = Text(
      formatPercent(context, percentage),
      style: (big ? tt.headlineSmall : tt.titleMedium)?.copyWith(
        color: cs.onSurfaceVariant,
      ),
    );
    final votes = Text(
      '${candidate.votes}',
      style: (big ? tt.displayMedium : tt.headlineMedium)?.copyWith(
        fontWeight: FontWeight.bold,
        color: cs.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final badge = (height - AppSpacing.l * 2).clamp(
      AppSpacing.xxl,
      AppSpacing.xxxl + AppSpacing.l,
    );

    // TalkBack legge una riga sola; il disegno sotto è escluso.
    return Semantics(
      container: true,
      label: l10n.projectorRowSemantics(
        position,
        name,
        candidate.votes,
        formatOneDecimal(context, percentage),
      ),
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppShapes.large),
          child: ColoredBox(
            color: cs.surfaceContainer,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: share,
                  child: ColoredBox(
                    color: candidate.color.withValues(alpha: 0.45),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gap),
                  child: Row(
                    children: [
                      Container(
                        width: badge,
                        height: badge,
                        decoration: BoxDecoration(
                          color: isFirst ? cs.primary : candidate.color,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$position',
                            style: (big ? tt.headlineMedium : tt.titleMedium)
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: isFirst
                                      ? cs.onPrimary
                                      : CandidatePalette.onColor(
                                          candidate.color,
                                        ),
                                ),
                          ),
                        ),
                      ),
                      SizedBox(width: gap),
                      // Il nome va a capo solo fra le parole e, se una parola
                      // non entra, si stringe: mai "Candida-to" (BUG-026).
                      Expanded(
                        child: _ProjectorName(
                          name,
                          style: (big ? tt.headlineLarge : tt.titleLarge)
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurface,
                              ),
                        ),
                      ),
                      SizedBox(width: gap),
                      // Percentuale e voti si rimpiccioliscono invece di
                      // uscire dallo schermo. In verticale la percentuale
                      // va sotto i voti: il nome ha più spazio.
                      narrow
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [votes, percent],
                              ),
                            )
                          : Flexible(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      percent,
                                      SizedBox(width: gap),
                                      votes,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bianche e nulle fuori dalla classifica (D4), in una riga in fondo.
class _TechnicalFooter extends StatelessWidget {
  const _TechnicalFooter({required this.provider, this.short = false});

  final ScrutinyProvider provider;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final technical = provider.candidates.where((c) => c.isTechnical).toList();
    if (technical.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: short ? AppSpacing.s : AppSpacing.l),
      child: Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.s,
        children: [
          for (final c in technical)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: AppSpacing.s, backgroundColor: c.color),
                const SizedBox(width: AppSpacing.s),
                Flexible(
                  child: Text(
                    '${localizedCandidateName(l10n, c)}  ${c.votes}',
                    style: (short ? tt.titleMedium : tt.titleLarge)?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Il nome di una riga del proiettore: a capo solo fra le parole (BUG-026) e
/// mai tagliato in altezza. Se due righe non entrano nella riga, il carattere
/// cala; se calerebbe troppo, il nome sta su una riga sola.
class _ProjectorName extends StatelessWidget {
  const _ProjectorName(this.name, {required this.style});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    // In pixel già ingranditi: l'ingrandimento di Android 14+ non è lineare
    // (BUG-029).
    final base = FitText.scaledStyle(
      context,
      DefaultTextStyle.of(context).style.merge(style),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: 'Ag', style: base),
          textDirection: Directionality.of(context),
          textScaler: TextScaler.noScaling,
          maxLines: 1,
        )..layout();
        final line = painter.height;
        painter.dispose();
        final room = constraints.maxHeight;
        var lines = 2;
        var scale = 1.0;
        if (room.isFinite && room < line * 2) {
          final two = room / (line * 2);
          if (two >= _nameMinHeightScale) {
            scale = two;
          } else {
            lines = 1;
            scale = (room / line).clamp(0.0, 1.0);
          }
        }
        return MediaQuery.withNoTextScaling(
          child: FitText(
            name,
            style: scale == 1
                ? base
                : base.copyWith(fontSize: base.fontSize! * scale),
            maxLines: lines,
            minScale: _nameMinScale,
          ),
        );
      },
    );
  }
}
