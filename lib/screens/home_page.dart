import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/widgets/fit_text.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/app_settings_page.dart';
import 'package:voto_tracker/screens/home_actions.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/anchored_menu.dart';
import 'package:voto_tracker/widgets/candidate_row.dart';
import 'package:voto_tracker/widgets/charts_card.dart';
import 'package:voto_tracker/widgets/export_sheet.dart';
import 'package:voto_tracker/widgets/keep_screen_on.dart';
import 'package:voto_tracker/widgets/app_island.dart';
import 'package:voto_tracker/widgets/vote_summary_card.dart';

/// Larghezza da cui la Home mette lista e riepilogo affiancati (classe
/// "expanded" di Material 3).
const double _twoPaneBreakpoint = 840;

/// Larghezza massima della colonna unica (telefono in orizzontale, tablet
/// piccolo): oltre, le righe sarebbero troppo larghe da leggere.
const double _singlePaneMaxWidth = 640;

/// Telefono in orizzontale: sotto questa altezza, se c'è almeno la larghezza
/// minima, anche la Home in una colonna va su due colonne. Altrimenti il
/// riepilogo e la barra Annulla lascerebbero spazio per una riga sola.
const double _lowHeight = 500;
const double _lowHeightTwoPaneMinWidth = 600;

/// Home dello scrutinio (ridisegno R6): titolo dello scrutinio in alto,
/// riepilogo, righe dei candidati, altre schede, grafici e barra Annulla.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Schermo acceso finché la Home è nell'albero (non a ogni rebuild).
    return KeepScreenOn(
      child: Scaffold(
        appBar: const _HomeAppBar(),
        // Edge-to-edge: l'AppBar gestisce l'inset in alto; qui restano i
        // lati (notch in orizzontale). In basso pensa la barra di navigazione.
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth >= _twoPaneBreakpoint ||
                    (constraints.maxHeight < _lowHeight &&
                        constraints.maxWidth >= _lowHeightTwoPaneMinWidth)
                ? const _TwoPane()
                : const _SinglePane(),
          ),
        ),
      ),
    );
  }
}

class _SinglePane extends StatelessWidget {
  const _SinglePane();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _singlePaneMaxWidth),
        child: const _WithUndoBar(
          child: _CountingList(
            header: [
              _SummaryBandOrCard(),
              SizedBox(height: AppSpacing.l),
            ],
            footer: [
              SizedBox(height: AppSpacing.l),
              ChartsCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TwoPane extends StatelessWidget {
  const _TwoPane();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(flex: 5, child: _WithUndoBar(child: _CountingList())),
        Expanded(
          flex: 4,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppSpacing.s,
              AppSpacing.l,
              AppSpacing.l,
            ),
            children: const [
              VoteSummaryCard(),
              SizedBox(height: AppSpacing.l),
              ChartsCard(initiallyExpanded: true),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lista che scorre con le righe dei candidati e le altre schede, più quello
/// che il layout mette sopra e sotto.
class _CountingList extends StatelessWidget {
  const _CountingList({this.header = const [], this.footer = const []});

  final List<Widget> header;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Sul telefono il riepilogo è una fascia da bordo a bordo (voce 21):
        // la lista non ha margini laterali propri, li ha ogni altro blocco.
        final band = constraints.maxWidth < AppDimensions.compactBreakpoint;
        return _BandScope(
          band: band,
          child: ListView(
            // Sotto l'isola la lista lascia il suo spazio, così l'ultima riga
            // si raggiunge sempre.
            padding: EdgeInsets.fromLTRB(
              band ? 0 : AppSpacing.l,
              band ? 0 : AppSpacing.s,
              band ? 0 : AppSpacing.l,
              IslandScope.clearanceOf(context) ?? AppSpacing.l,
            ),
            children: [
              for (final w in [
                ...header,
                const CandidateGroup(),
                const OtherBallotsGroup(),
                ...footer,
              ])
                band && w is! _SummaryBandOrCard
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.l,
                        ),
                        child: w,
                      )
                    : w,
            ],
          ),
        );
      },
    );
  }
}

/// Dice al riepilogo se la lista lo vuole a fascia.
class _BandScope extends InheritedWidget {
  const _BandScope({required this.band, required super.child});

  final bool band;

  @override
  bool updateShouldNotify(_BandScope old) => old.band != band;
}

/// Il riepilogo come fascia o come scheda, secondo la lista che lo contiene.
class _SummaryBandOrCard extends StatelessWidget {
  const _SummaryBandOrCard();

  @override
  Widget build(BuildContext context) => VoteSummaryCard(
    band:
        context.dependOnInheritedWidgetOfExactType<_BandScope>()?.band ?? false,
  );
}

/// Il conteggio con la barra Annulla fissa sotto (FIX-017). Sul telefono in
/// verticale Annulla sta nell'isola (UI-016) e la barra non c'è.
class _WithUndoBar extends StatelessWidget {
  const _WithUndoBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (IslandScope.clearanceOf(context) != null) return child;
    return Column(
      children: [
        Expanded(child: child),
        const UndoIsland(),
      ],
    );
  }
}

enum _MenuAction { projector, settings, appSettings, closeEarly, reset }

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HomeAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<ScrutinyProvider>();
    final scrutiny = provider.currentScrutiny;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      centerTitle: false,
      toolbarHeight: kToolbarHeight + 8,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fra 320 e 360 dp, o col testo grande, il titolo si stringe
          // prima dei puntini (BUG-028).
          FitText(
            scrutiny == null
                ? l10n.appTitle
                : scrutinyDisplayTitle(context, scrutiny),
            minScale: 0.7,
          ),
          Text(
            l10n.homeSubtitle(
              provider.totalVotesAssigned,
              provider.settings.totalVoters,
            ),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        // Il contesto del pulsante: la Lettura schede cresce da lì (N10).
        Builder(
          builder: (button) => IconButton(
            icon: const Icon(Icons.ballot_outlined),
            tooltip: l10n.ballotReadingTitle,
            onPressed: () => HomeActions.openBallotReading(button),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          tooltip: l10n.exportShareTooltip,
          onPressed: () => showExportSheet(context),
        ),
        AnchoredMenuButton<_MenuAction>(
          tooltip: l10n.moreActions,
          onSelected: (action) {
            switch (action) {
              case _MenuAction.projector:
                HomeActions.openProjector(context);
              case _MenuAction.settings:
                HomeActions.openSettings(context);
              case _MenuAction.appSettings:
                AppSettingsPage.open(context);
              case _MenuAction.closeEarly:
                HomeActions.confirmCloseEarly(context);
              case _MenuAction.reset:
                HomeActions.confirmReset(context);
            }
          },
          entries: () => [
            AnchoredMenuEntry(
              value: _MenuAction.projector,
              icon: Icons.tv_outlined,
              label: l10n.projectorMode,
            ),
            AnchoredMenuEntry(
              value: _MenuAction.settings,
              icon: Icons.settings_outlined,
              // Distinta da "Impostazioni dell'app" qui sotto (BAR-001).
              label: l10n.scrutinySettingsMenu,
            ),
            // Lingua e aspetto: prima stavano dentro le impostazioni dello
            // scrutinio, dove si perdevano le modifiche non salvate.
            AnchoredMenuEntry(
              value: _MenuAction.appSettings,
              icon: Icons.tune,
              label: l10n.appSettingsTitle,
            ),
            if (provider.canCloseEarly)
              AnchoredMenuEntry(
                value: _MenuAction.closeEarly,
                icon: Icons.flag_outlined,
                label: l10n.closeEarly,
              ),
            const AnchoredMenuEntry.divider(),
            AnchoredMenuEntry(
              value: _MenuAction.reset,
              icon: Icons.restart_alt,
              label: l10n.resetScrutiny,
              enabled: provider.canUndo || provider.totalVotesAssigned > 0,
              destructive: true,
            ),
          ],
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}
