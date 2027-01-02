import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/screens/home_actions.dart';
import 'package:voto_tracker/widgets/export_sheet.dart';
import 'package:voto_tracker/widgets/fit_text.dart';
import 'package:voto_tracker/widgets/vote_stacked_bar.dart';
import 'package:voto_tracker/widgets/winner_seal.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Riepilogo in cima alla Home (R2): chi è in testa (o l'esito), barra con i
/// colori dei candidati, schede contate e rimanenti.
///
/// Stati: nessuna scheda, in corso, esito (eletto, vittoria matematica,
/// pareggio, ballottaggio, quorum non raggiunto). Tutti hanno la stessa
/// struttura e la stessa altezza: due righe di testo da una riga ciascuna, la
/// barra e la riga dei numeri, dove a scrutinio completo "Condividi" prende il
/// posto delle schede rimanenti. Così la lista sotto non si sposta mai mentre
/// si vota e il + resta sotto il dito (FIX-014, FIX-015).
class VoteSummaryCard extends StatelessWidget {
  const VoteSummaryCard({super.key, this.band = false});

  /// Fascia da bordo a bordo invece della scheda (UI Constitution, Layout:
  /// "an identity field ... is a band of the page, not a card"; controllo UI,
  /// voce 21). Sul telefono; sul tablet resta la scheda.
  final bool band;

  @override
  Widget build(BuildContext context) {
    return _CountingSummary(
      provider: context.watch<ScrutinyProvider>(),
      band: band,
    );
  }
}

class _CountingSummary extends StatelessWidget {
  const _CountingSummary({required this.provider, required this.band});

  final ScrutinyProvider provider;
  final bool band;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final outcome = provider.hasWinner;
    final inconclusive = provider.isInconclusive;
    final background = !outcome
        ? cs.surfaceContainerHigh
        : inconclusive
        ? cs.tertiaryContainer
        : cs.primaryContainer;
    final onBackground = !outcome
        ? cs.onSurface
        : inconclusive
        ? cs.onTertiaryContainer
        : cs.onPrimaryContainer;
    final secondary = outcome ? onBackground : cs.onSurfaceVariant;
    final completed = provider.remainingVotes <= 0;
    final setup = provider.totalVotesAssigned == 0;

    final big = tt.headlineSmall?.copyWith(
      color: onBackground,
      fontWeight: FontWeight.bold,
    );
    final small = outcome
        ? tt.labelLarge?.copyWith(color: onBackground, letterSpacing: 1.2)
        : tt.bodyMedium?.copyWith(color: secondary);
    final (:headline, :detail) = _texts(context);
    // Con un eletto il bollino sta in alto a destra sopra il riepilogo: le
    // due righe di testo gli lasciano posto in larghezza, così l'altezza del
    // riepilogo non cambia (FIX-015).
    final winner = outcome && !inconclusive
        ? provider.sortedCandidates.where((c) => !c.isTechnical).firstOrNull
        : null;
    final sealRoom = EdgeInsetsDirectional.only(
      end: winner == null ? 0 : AppDimensions.winnerSealSize + AppSpacing.s,
    );
    // Il nome non si taglia più dopo "In testa": la riga grande è solo il
    // nome e si stringe un poco prima di accorciarsi (controllo UI, voce 3).
    final headlineText = Padding(
      padding: sealRoom,
      child: FitText(
        headline.isEmpty ? '\u00A0' : headline,
        style: big,
        minScale: 0.4,
      ),
    );
    final detailText = Padding(
      padding: sealRoom,
      child: _OneLine(detail, style: small),
    );

    return Card.filled(
      margin: band ? EdgeInsets.zero : null,
      shape: band ? const RoundedRectangleBorder() : null,
      color: background,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // L'etichetta sta sopra e il nome sotto, sempre: "ELETTO" e il
                  // nome a esito deciso, "In testa · mancano 8 voti" e il nome
                  // durante lo scrutinio. Scrutinio vuoto: titolo e invito.
                  if (outcome || _leaders.isNotEmpty) ...[
                    detailText,
                    headlineText,
                  ] else ...[
                    headlineText,
                    detailText,
                  ],
                  const SizedBox(height: AppSpacing.m),
                  _StackedBar(provider: provider),
                  const SizedBox(height: AppSpacing.s),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppDimensions.summaryNumbersRow,
                    ),
                    // Una riga sola anche col testo grande: se andasse a capo il
                    // riepilogo cambierebbe altezza a ogni voto. Finché non c'è
                    // nessun voto la riga dice candidati e schede, con "Cambia"
                    // (ONB-001): occupa lo spazio della riga dei numeri, che
                    // resta invisibile sotto, così al primo voto non si sposta
                    // niente.
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        Visibility(
                          visible: !setup,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: LayoutBuilder(
                            builder: (context, constraints) => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  // Su schermi stretti il testo si rimpicciolisce
                                  // invece di diventare "/ 300 sche…" (BUG-023).
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                '${provider.totalVotesAssigned} ',
                                            style: tt.displaySmall?.copyWith(
                                              color: onBackground,
                                              fontWeight: FontWeight.bold,
                                              fontFeatures: _tabular,
                                            ),
                                          ),
                                          TextSpan(
                                            text: l10n.summaryOfTotal(
                                              provider.settings.totalVoters,
                                            ),
                                            style: tt.bodyLarge?.copyWith(
                                              color: secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth * 0.55,
                                  ),
                                  child: completed
                                      ? FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: cs.surface,
                                            foregroundColor: cs.primary,
                                          ),
                                          onPressed: () =>
                                              showExportSheet(context),
                                          icon: const Icon(Icons.share),
                                          label: Text(
                                            l10n.shareResults,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        )
                                      : FitText(
                                          l10n.summaryRemaining(
                                            provider.remainingVotes,
                                          ),
                                          minScale: 0.6,
                                          style: tt.bodyLarge?.copyWith(
                                            color: secondary,
                                            fontFeatures: _tabular,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (setup)
                          Positioned.fill(
                            child: _SetupRow(
                              provider: provider,
                              color: onBackground,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (winner != null)
            PositionedDirectional(
              top: AppSpacing.l,
              end: AppSpacing.l,
              child: WinnerSeal(color: winner.color, ring: onBackground),
            ),
        ],
      ),
    );
  }

  /// Riga piccola sotto l'esito: chi va al ballottaggio (WIN-004), se si sa.
  String _outcomeDetail(AppLocalizations l10n) {
    final runoff = localizedRunoffDetail(
      l10n,
      provider.winnerStatus,
      provider.runoffNames,
      remaining: provider.remainingVotes,
    );
    if (runoff != null) return runoff;
    return localizedWinnerLabel(l10n, provider.winnerStatus) ?? '';
  }

  /// Riga grande e riga piccola del riepilogo, secondo lo stato.
  ({String headline, String detail}) _texts(BuildContext context) {
    final l10n = context.l10n;
    if (provider.hasWinner) {
      return (
        headline: localizedOutcomeHeadline(
          l10n,
          provider.winnerStatus,
          provider.winnerName,
        ),
        detail: _outcomeDetail(l10n),
      );
    }
    final leaders = _leaders;
    if (leaders.isEmpty) {
      // ONB-003: una regola diversa da quella predefinita si legge prima di
      // contare, al posto dell'invito a toccare +.
      final st = provider.settings;
      final rule = <String>[
        if (st.victoryRule == VictoryRule.absoluteMajority)
          st.majorityBase == MajorityBase.validVotes
              ? l10n.ruleAbsoluteMajorityValid
              : l10n.ruleAbsoluteMajority,
        if (st.hasQuorum) l10n.ruleQuorumShort(st.quorumPercent!),
      ];
      return (
        headline: l10n.summaryEmptyTitle,
        detail: rule.isEmpty ? l10n.summaryEmptyHint : rule.join(' · '),
      );
    }
    final toWin = provider.votesUntilMajority;
    final label = leaders.length == 1
        ? l10n.summaryLeadingLabel
        : l10n.summaryLeadingTie;
    return (
      headline: leaders.map((c) => c.name).join(', '),
      detail: toWin != null && toWin > 0
          ? l10n.summaryLeadingNeed(label, toWin)
          : label,
    );
  }

  /// Tutti quelli col massimo dei voti: il rank a parità segue l'ordine di
  /// inserimento, quindi da solo non vede i pareggi in testa.
  List<Candidate> get _leaders {
    final real = provider.candidates.where((c) => !c.isTechnical);
    final top = real.fold(0, (m, c) => c.votes > m ? c.votes : m);
    return [
      for (final c in real)
        if (top > 0 && c.votes == top) c,
    ];
  }
}

/// Riga dello scrutinio ancora vuoto (ONB-001): "4 candidati · 30 schede" e
/// "Cambia", che apre le impostazioni dove quei due numeri sono i primi.
/// Il dato non si taglia mai: se col testo grande non entra si rimpicciolisce.
class _SetupRow extends StatelessWidget {
  const _SetupRow({required this.provider, required this.color});

  final ScrutinyProvider provider;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final candidates = provider.settings.participantsCount;
    final ballots = provider.settings.totalVoters;
    return Row(
      key: const ValueKey('setupRow'),
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.setupSummary(candidates, ballots),
              semanticsLabel: l10n.setupSummarySemantics(candidates, ballots),
              maxLines: 1,
              style: tt.titleMedium?.copyWith(color: color),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        // Il pulsante non si rimpicciolisce mai: resta toccabile a 48 dp.
        TextButton.icon(
          onPressed: () => HomeActions.openSettings(context),
          icon: const Icon(Icons.settings_outlined),
          label: Text(
            l10n.setupChange,
            semanticsLabel: l10n.setupChangeSemantics,
          ),
        ),
      ],
    );
  }
}

/// Testo su una sola riga che occupa sempre la stessa altezza, anche vuoto:
/// i cambi di testo non cambiano l'altezza del riepilogo.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    // Uno spazio non separabile tiene l'altezza della riga se il testo è
    // vuoto. Si stringe prima dei puntini (BUG-028).
    return FitText(text.isEmpty ? '\u00A0' : text, style: style, minScale: 0.6);
  }
}

/// Barra impilata del riepilogo: candidati in classifica, poi bianche e
/// nulle, su tutte le schede attese.
class _StackedBar extends StatelessWidget {
  const _StackedBar({required this.provider});

  final ScrutinyProvider provider;

  @override
  Widget build(BuildContext context) {
    return VoteStackedBar(
      total: provider.settings.totalVoters,
      segments: [
        for (final c in <Candidate>[
          ...provider.sortedCandidates.where((c) => !c.isTechnical),
          ...provider.candidates.where((c) => c.isTechnical),
        ])
          (color: c.color, votes: c.votes),
      ],
    );
  }
}
