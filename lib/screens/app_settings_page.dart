import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/appearance_provider.dart';
import 'package:voto_tracker/providers/locale_provider.dart';
import 'package:voto_tracker/screens/archive_page.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Impostazioni dell'app (D3): lingua, tema, vibrazione e dati, che valgono
/// per tutti gli scrutini. Si apre dal menu ⋮ della Home e dell'Archivio. In
/// fondo, il marchio dello studio.
class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const AppSettingsPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.watch<LocaleProvider>().locale;
    final appearance = context.watch<AppearanceProvider>();
    final selected = locale?.languageCode ?? 'system';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appSettingsTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          children: [
            _Header(l10n.language),
            RadioGroup<String>(
              groupValue: selected,
              onChanged: (value) {
                if (value == null) return;
                context.read<LocaleProvider>().setLocale(
                  value == 'system' ? null : Locale(value),
                );
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'system',
                    title: Text(l10n.languageSystem),
                  ),
                  RadioListTile<String>(
                    value: 'it',
                    title: Text(l10n.languageItalian),
                  ),
                  RadioListTile<String>(
                    value: 'en',
                    title: Text(l10n.languageEnglish),
                  ),
                ],
              ),
            ),
            const Divider(),
            _Header(l10n.appearance),
            // Automatico, Chiaro, Scuro: Automatico segue il telefono ed è
            // quello di partenza (voce 7).
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                AppSpacing.xs,
                AppSpacing.l,
                AppSpacing.s,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.themeTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          // Un'etichetta che non entra si rimpicciolisce, mai spezzata (BUG-028).
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.themeSystem, maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.themeLight, maxLines: 1),
                          ),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.themeDark, maxLines: 1),
                          ),
                        ),
                      ],
                      selected: {appearance.themeMode},
                      onSelectionChanged: (s) => context
                          .read<AppearanceProvider>()
                          .setThemeMode(s.first),
                    ),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: Text(l10n.useSystemColors),
              subtitle: Text(l10n.useSystemColorsSubtitle),
              value: appearance.useSystemColors,
              onChanged: (value) =>
                  context.read<AppearanceProvider>().setUseSystemColors(value),
            ),
            SwitchListTile(
              title: Text(l10n.hapticsTitle),
              subtitle: Text(l10n.hapticsSubtitle),
              value: appearance.haptics,
              onChanged: (value) =>
                  context.read<AppearanceProvider>().setHaptics(value),
            ),
            const Divider(),
            // Dove stanno i dati e come se ne fa una copia (06-states,
            // "Settings › Data"; voce 8).
            _Header(l10n.dataTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.s,
              ),
              child: Text(
                l10n.dataWhere,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: Text(l10n.archiveExport),
              onTap: () => exportArchive(context),
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: Text(l10n.archiveImport),
              onTap: () => importArchive(context),
            ),
            const Divider(),
            _Header(l10n.aboutApp),
            const _Studio(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.l,
      AppSpacing.l,
      AppSpacing.l,
      AppSpacing.s,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

/// Firma dello studio: marchio Mad Town Apps e «un'app di Cioti», come chiede
/// il kit del marchio (assets/brand/LEGGIMI.md). Su fondo scuro usa la
/// variante con le lettere bianche.
class _Studio extends StatelessWidget {
  const _Studio();

  /// Larghezza del marchio: sopra i 90 dp sotto cui il sottotitolo non si legge.
  static const double width = 144;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          Image.asset(
            dark
                ? 'assets/brand/mad_town_apps_su_scuro.png'
                : 'assets/brand/mad_town_apps.png',
            width: width,
            semanticLabel: 'Mad Town Apps',
          ),
          const SizedBox(height: AppSpacing.m),
          Text(
            context.l10n.madeBy,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
