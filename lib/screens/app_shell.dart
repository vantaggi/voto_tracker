import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/archive_page.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/app_island.dart';

/// Navigazione principale (UI-005): Scrutinio / Archivio.
/// Sotto i 600 dp di larghezza (telefono) l'isola in fondo (UI-016), con
/// Annulla o Nuovo scrutinio; sopra il `NavigationRail` (tablet, desktop,
/// telefono in orizzontale).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// I voti si salvano a gruppi (P3): quando l'app esce dal primo piano si
  /// scrive subito quello che è in attesa, così Android può chiuderla senza
  /// perdere l'ultima scheda.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      context.read<ScrutinyProvider>().flushPendingSave();
    }
  }

  // Chiave globale: passando da NavigationBar a NavigationRail (rotazione,
  // finestra ridimensionata) le pagine conservano il loro stato.
  final _pagesKey = GlobalKey();

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = IndexedStack(
      key: _pagesKey,
      index: _index,
      children: [
        const HomePage(),
        ArchivePage(onOpened: () => _select(0)),
      ],
    );

    // LayoutBuilder e non MediaQuery: conta lo spazio davvero disponibile
    // (finestre ridimensionate, multi-finestra).
    // Indietro dall'Archivio torna allo Scrutinio; solo dallo Scrutinio si
    // esce dall'app (BUG-025). Sullo Scrutinio il gesto resta libero, con
    // l'anteprima di Android che mostra l'uscita.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < AppDimensions.compactBreakpoint
            ? _compact(l10n, pages)
            : _expanded(l10n, pages),
      ),
    );
  }

  Widget _compact(AppLocalizations l10n, Widget pages) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final clearance = AppIsland.clearanceOf(context);
    // L'isola sta nella barra in basso dello Scaffold, con il corpo che ci
    // passa sotto: così gli avvisi (SnackBar) compaiono sopra l'isola.
    return Scaffold(
      extendBody: true,
      body: IslandScope(clearance: clearance, child: pages),
      bottomNavigationBar: SizedBox(
        height: clearance - AppSpacing.xs,
        child: Stack(
          children: [
            // Il contenuto sfuma nel fondo dietro l'isola, senza prendere
            // tocchi.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [background.withValues(alpha: 0), background],
                      stops: const [0, 0.5],
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AppIsland(
                index: _index,
                onSelect: _select,
                onNewScrutiny: () =>
                    showNewScrutinySheet(context, onOpened: () => _select(0)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expanded(AppLocalizations l10n, Widget pages) {
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.how_to_vote_outlined),
                  selectedIcon: const Icon(Icons.how_to_vote),
                  label: Text(l10n.navScrutiny),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.inventory_2_outlined),
                  selectedIcon: const Icon(Icons.inventory_2),
                  label: Text(l10n.navArchive),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: pages),
        ],
      ),
    );
  }
}
