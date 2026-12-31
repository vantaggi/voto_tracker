import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/grow_route.dart';
import 'package:voto_tracker/theme/modal_page_route.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/ballot_reading_screen.dart';
import 'package:voto_tracker/screens/projector_mode_screen.dart';
import 'package:voto_tracker/screens/settings_page.dart';

/// Azioni della Home richiamate da più punti (barra in alto, menu ⋮, card di
/// riepilogo): un solo posto per aprire ogni schermata.
abstract final class HomeActions {
  /// Larghezza da cui le impostazioni sono una finestra e non una pagina.
  static const double settingsDialogBreakpoint = 600;

  /// Larghezza della finestra delle impostazioni sul tablet.
  static const double settingsDialogWidth = 560;

  /// Altezza massima della finestra delle impostazioni sul tablet.
  static const double settingsDialogMaxHeight = 760;

  /// Impostazioni dello scrutinio (S2): pagina intera sul telefono,
  /// finestra di 560dp sul tablet.
  static Future<void> openSettings(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < settingsDialogBreakpoint) {
      // Aperte da un menu: la pagina sale dal basso e ci torna (voce 23).
      return Navigator.push(
        context,
        ModalPageRoute<void>(builder: (_) => const SettingsPage()),
      );
    }
    return showAppDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: settingsDialogWidth,
            maxHeight: settingsDialogMaxHeight,
          ),
          child: const SettingsPage(),
        ),
      ),
    );
  }

  /// [context] è quello del pulsante: la pagina cresce da lì e ci rientra
  /// (voce 4, N10).
  static Future<void> openBallotReading(BuildContext context) => Navigator.push(
    context,
    GrowFromRoute<void>(
      origin: context,
      builder: (_) => const BallotReadingScreen(),
    ),
  );

  static Future<void> openProjector(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const ProjectorModeScreen()),
  );

  /// Azzera lo scrutinio dopo una conferma esplicita: non si può annullare.
  static Future<void> confirmReset(BuildContext context) async {
    final provider = context.read<ScrutinyProvider>();
    final l10n = context.l10n;
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.restart_alt),
        title: Text(l10n.resetConfirmTitle),
        content: Text(l10n.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resetConfirm),
          ),
        ],
      ),
    );
    if (ok == true) provider.reset();
  }

  /// Chiude lo scrutinio con meno schede delle attese (WIN-005), dopo una
  /// conferma che dice se il quorum non sarebbe più raggiunto.
  static Future<void> confirmCloseEarly(BuildContext context) async {
    final provider = context.read<ScrutinyProvider>();
    final l10n = context.l10n;
    final counted = provider.totalVotesAssigned;
    final body = StringBuffer(
      l10n.closeEarlyBody(counted, provider.settings.totalVoters),
    );
    if (!provider.quorumReachedIfClosed) {
      body.write('\n\n${l10n.closeEarlyQuorumWarning}');
    }
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.flag_outlined),
        title: Text(l10n.closeEarlyTitle),
        content: Text(body.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.closeEarlyConfirm),
          ),
        ],
      ),
    );
    if (ok == true) provider.closeEarly();
  }
}
