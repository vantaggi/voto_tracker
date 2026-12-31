import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/theme/grow_route.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/app_settings_page.dart';
import 'package:voto_tracker/services/configuration_service.dart';
import 'package:voto_tracker/utils/app_constants.dart';
import 'package:voto_tracker/widgets/fit_text.dart';

/// Larghezza del campo numerico tra − e +.
const double _stepperFieldWidth = 88;

/// Votanti massimi accettati dal contatore.
const int _maxVoters = 100000;

/// Impostazioni dello scrutinio (S2): pagina intera sul telefono, finestra di
/// 560dp sul tablet (vedi `HomeActions.openSettings`). Tre gruppi: schede e
/// candidati, regole, liste. Lingua e aspetto stanno in [AppSettingsPage].
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _votersController;
  late final TextEditingController _candidatesController;
  late bool _showBlankVotes;
  late bool _showNullVotes;
  late VictoryRule _rule;
  late MajorityBase _base;
  late bool _quorumOn;
  late final TextEditingController _eligibleController;
  late final TextEditingController _quorumController;
  late bool _useAsDefaults;
  late final Settings _initial;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ScrutinyProvider>();
    final settings = provider.settings;
    _initial = settings;
    _useAsDefaults = provider.defaultSettings != null;
    _votersController = TextEditingController(
      text: settings.totalVoters.toString(),
    );
    _candidatesController = TextEditingController(
      text: settings.participantsCount.toString(),
    );
    _showBlankVotes = settings.showBlankVotes;
    _showNullVotes = settings.showNullVotes;
    _rule = settings.victoryRule;
    _base = settings.majorityBase;
    _quorumOn = settings.hasQuorum;
    _eligibleController = TextEditingController(
      text: settings.eligibleVoters?.toString() ?? '',
    );
    _quorumController = TextEditingController(
      text: (settings.quorumPercent ?? 50).toString(),
    );
  }

  @override
  void dispose() {
    _votersController.dispose();
    _candidatesController.dispose();
    _eligibleController.dispose();
    _quorumController.dispose();
    super.dispose();
  }

  /// Le schede attese non scendono sotto quelle già contate, a meno che il
  /// salvataggio azzeri comunque i voti (BUG-021).
  int get _minVoters {
    final provider = context.read<ScrutinyProvider>();
    final lost = provider.ballotsLostWith(_pendingSettings(voters: 1));
    return lost > 0 ? 1 : provider.totalVotesAssigned.clamp(1, _maxVoters);
  }

  int get _voters =>
      (int.tryParse(_votersController.text) ?? _initial.totalVoters).clamp(
        _minVoters,
        _maxVoters,
      );

  int get _candidates =>
      (int.tryParse(_candidatesController.text) ?? _initial.participantsCount)
          .clamp(AppStrings.minParticipants, AppStrings.maxParticipants);

  /// Le impostazioni come sono ora nel modulo.
  Settings _pendingSettings({int? voters}) => Settings(
    totalVoters: voters ?? _voters,
    participantsCount: _candidates,
    showBlankVotes: _showBlankVotes,
    showNullVotes: _showNullVotes,
    victoryRule: _rule,
    majorityBase: _base,
    eligibleVoters: _quorumOn ? int.tryParse(_eligibleController.text) : null,
    quorumPercent: _quorumOn
        ? int.tryParse(_quorumController.text)?.clamp(1, 100)
        : null,
    // "Azzera" rimette le schede previste solo se il numero non è cambiato.
    expectedBeforeClose: (voters ?? _voters) == _initial.totalVoters
        ? _initial.expectedBeforeClose
        : null,
  );

  void _save() {
    final newSettings = _pendingSettings();
    final provider = context.read<ScrutinyProvider>();
    final useAsDefaults = _useAsDefaults;
    final hadDefaults = provider.defaultSettings != null;
    final route = ModalRoute.of(context);
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
    // Si applica quando la pagina è chiusa davvero, a fine animazione: la Home
    // ricostruita a metà chiusura non trovava più la pagina. Prima c'era un
    // ritardo fisso di 150 ms, tarato sulla vecchia chiusura (voce 5).
    void apply() {
      provider.updateSettings(newSettings);
      if (useAsDefaults) {
        provider.setDefaultSettingsFromCurrent();
      } else if (hadDefaults) {
        provider.setDefaultSettingsFromCurrent(clear: true);
      }
    }

    if (route != null) {
      route.completed.then((_) => apply());
    } else {
      apply();
    }
  }

  /// Vero se il modulo è diverso da com'era all'apertura.
  bool get _dirty {
    final hadDefaults =
        context.read<ScrutinyProvider>().defaultSettings != null;
    final now = Map.of(_pendingSettings().toJson());
    final before = Map.of(_initial.toJson());
    for (final m in [now, before]) {
      m.remove('expectedBeforeClose');
    }
    return _useAsDefaults != hadDefaults || now.toString() != before.toString();
  }

  /// X o indietro con modifiche non salvate: prima di buttarle si chiede
  /// (voce 24). Senza modifiche si chiude e basta.
  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final discard = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.discardChangesTitle),
        content: Text(l10n.discardChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discardChanges),
          ),
        ],
      ),
    );
    if (discard == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // S1: avvisa prima di salvare se i voti contati si perderebbero.
    final lost = context.watch<ScrutinyProvider>().ballotsLostWith(
      _pendingSettings(),
    );
    final minVoters = _minVoters;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          // Titolo breve: quello lungo non entrava nella barra (voce 9).
          title: Text(l10n.settingsTooltip),
          actions: [
            // UI-014: spazio anche a sinistra. Col titolo centrato che ci sta
            // per pochi dp, la barra di Flutter lo appoggia al pulsante.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.s,
                end: AppSpacing.m,
              ),
              child: FilledButton(
                style: lost > 0
                    ? FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      )
                    : null,
                onPressed: _save,
                child: Text(lost > 0 ? l10n.saveAndReset : l10n.save),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            children: [
              _GroupHeader(l10n.settingsGroupBallots),
              _NumberStepper(
                key: const ValueKey('votersStepper'),
                label: l10n.settingsVoters,
                hint: minVoters > 1
                    ? l10n.settingsVotersMin(minVoters)
                    : l10n.settingsVotersHint,
                controller: _votersController,
                min: minVoters,
                max: _maxVoters,
                onChanged: () => setState(() {}),
              ),
              _NumberStepper(
                key: const ValueKey('candidatesStepper'),
                label: l10n.settingsCandidates,
                hint: l10n.settingsCandidatesHint(
                  AppStrings.minParticipants,
                  AppStrings.maxParticipants,
                ),
                controller: _candidatesController,
                min: AppStrings.minParticipants,
                max: AppStrings.maxParticipants,
                onChanged: () => setState(() {}),
              ),
              SwitchListTile(
                title: Text(l10n.blankVotes),
                value: _showBlankVotes,
                onChanged: (value) => setState(() => _showBlankVotes = value),
              ),
              SwitchListTile(
                title: Text(l10n.spoiledVotes),
                value: _showNullVotes,
                onChanged: (value) => setState(() => _showNullVotes = value),
              ),
              if (lost > 0)
                Padding(
                  key: const ValueKey('settingsResetWarning'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.s,
                    AppSpacing.l,
                    0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: cs.error),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Text(
                          l10n.settingsResetWarning(lost),
                          style: tt.bodyMedium?.copyWith(color: cs.error),
                        ),
                      ),
                    ],
                  ),
                ),
              const _GroupDivider(),
              _GroupHeader(l10n.settingsGroupRules),
              _buildRulesSection(context),
              SwitchListTile(
                title: Text(l10n.useAsDefaults),
                subtitle: Text(l10n.useAsDefaultsHint),
                value: _useAsDefaults,
                onChanged: (v) => setState(() => _useAsDefaults = v),
              ),
              const _GroupDivider(),
              // Le liste sono azioni, non impostazioni: una riga che porta alle
              // tre azioni (voce 26). Impostazioni dell'app sta nel menu ⋮
              // della Home, non più qui dove si perdevano le modifiche (voce 26).
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: Text(l10n.settingsGroupLists),
                subtitle: Text(l10n.listsRowHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openLists(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Salva, esporta o importa i candidati, in un foglio dal basso.
  Future<void> _openLists(BuildContext context) async {
    final l10n = context.l10n;
    final action = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.s,
              ),
              child: Text(
                l10n.settingsGroupLists,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: Text(l10n.saveAsList),
              onTap: () => Navigator.pop(sheet, 0),
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: Text(l10n.listExportFile),
              onTap: () => Navigator.pop(sheet, 1),
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: Text(l10n.listImportFile),
              onTap: () => Navigator.pop(sheet, 2),
            ),
            const SizedBox(height: AppSpacing.s),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 0:
        await _saveAsList(context);
      case 1:
        await ConfigurationService.exportConfiguration(
          context.read<ScrutinyProvider>().candidates,
        );
      case 2:
        await _importList(context);
    }
  }

  Future<void> _importList(BuildContext context) async {
    final l10n = context.l10n;
    final scrutiny = context.read<ScrutinyProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final loadedMsg = l10n.configLoaded;
    final invalidMsg = l10n.configImportInvalid;
    final List<Candidate>? candidates;
    try {
      candidates = await ConfigurationService.importConfiguration();
    } catch (e) {
      debugPrint('Configurazione non valida: $e');
      messenger.showSnackBar(SnackBar(content: Text(invalidMsg)));
      return;
    }
    if (candidates != null && context.mounted) {
      Navigator.pop(context);
      scrutiny.loadConfiguration(candidates);
      messenger.showSnackBar(SnackBar(content: Text(loadedMsg)));
    }
  }

  /// Una scelta fra poche voci, con la spunta su quella attuale (README,
  /// "Settings and choices are name-value rows").
  Future<T?> _choose<T>(
    BuildContext context,
    String title,
    T current,
    List<(T, String)> options,
  ) => showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              AppSpacing.s,
            ),
            child: Text(title, style: Theme.of(sheet).textTheme.titleLarge),
          ),
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              selected: value == current,
              trailing: value == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(sheet, value),
            ),
          const SizedBox(height: AppSpacing.s),
        ],
      ),
    ),
  );

  Future<void> _saveAsList(BuildContext context) async {
    final l10n = context.l10n;
    final provider = context.read<ScrutinyProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showAppDialog<String>(
      context: context,
      builder: (_) => const _ListNameDialog(),
    );
    if (name == null || name.trim().isEmpty) return;
    await provider.saveCandidateList(name);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.listSaved(name.trim()))),
    );
  }

  /// FEAT-005: regola di vittoria e quorum di affluenza.
  Widget _buildRulesSection(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Righe nome-valore: il tocco apre la scelta con la spunta (voce 25).
        ListTile(
          title: Text(l10n.victoryRuleTitle),
          subtitle: Text(
            _rule == VictoryRule.plurality
                ? l10n.rulePlurality
                : l10n.ruleAbsoluteMajority,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final picked = await _choose(
              context,
              l10n.victoryRuleTitle,
              _rule,
              [
                (VictoryRule.plurality, l10n.rulePlurality),
                (VictoryRule.absoluteMajority, l10n.ruleAbsoluteMajority),
              ],
            );
            if (picked != null) setState(() => _rule = picked);
          },
        ),
        if (_rule == VictoryRule.absoluteMajority) ...[
          // WIN-001: base della maggioranza assoluta.
          ListTile(
            title: Text(l10n.majorityBaseTitle),
            subtitle: Text(
              _base == MajorityBase.allBallots
                  ? l10n.majorityBaseAllBallots
                  : l10n.majorityBaseValidVotes,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final picked = await _choose(
                context,
                l10n.majorityBaseTitle,
                _base,
                [
                  (MajorityBase.allBallots, l10n.majorityBaseAllBallots),
                  (MajorityBase.validVotes, l10n.majorityBaseValidVotes),
                ],
              );
              if (picked != null) setState(() => _base = picked);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Text(
              _base == MajorityBase.allBallots
                  ? l10n.ruleAbsoluteMajorityHint
                  : l10n.ruleAbsoluteMajorityValidHint,
              style: textTheme.bodySmall,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s),
        SwitchListTile(
          title: Text(l10n.quorumTitle),
          subtitle: Text(l10n.quorumSubtitle),
          value: _quorumOn,
          onChanged: (v) => setState(() => _quorumOn = v),
        ),
        if (_quorumOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              AppSpacing.s,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: const ValueKey('eligibleVoters'),
                    controller: _eligibleController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.eligibleVotersLabel,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const ValueKey('quorumPercent'),
                    controller: _quorumController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.quorumPercentLabel,
                      suffixText: '%',
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Titolo di un gruppo di impostazioni.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: AppSpacing.s),
    child: Divider(),
  );
}

/// Numero con − e + ai lati (S2): si tocca per cambiare di uno o si scrive.
class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final int min;
  final int max;
  final VoidCallback onChanged;

  int get _value => int.tryParse(controller.text) ?? min;

  void _set(int v) {
    controller.text = v.clamp(min, max).toString();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final value = _value;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tt.titleMedium),
        Text(hint, style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      ],
    );
    // Il riquadro del numero cresce col testo grande, così "300" ci sta.
    final fieldWidth = MediaQuery.textScalerOf(context)
        .scale(_stepperFieldWidth)
        .clamp(_stepperFieldWidth, 160.0);
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: l10n.stepperDecrease(label),
          onPressed: value > min ? () => _set(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: AppSpacing.s),
        SizedBox(
          width: fieldWidth,
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: tt.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(isDense: true),
              onChanged: (_) => onChanged(),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        IconButton.outlined(
          tooltip: l10n.stepperIncrease(label),
          onPressed: value < max ? () => _set(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.s,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Accanto ai pulsanti solo se l'etichetta ci sta intera; se no
          // (schermo stretto, testo grande) sopra, e i pulsanti sotto a
          // destra: le parole non si spezzano più a metà (voce 1).
          final controlsWidth =
              2 * AppTouch.minTarget + 2 * AppSpacing.s + fieldWidth;
          final room = constraints.maxWidth - controlsWidth - AppSpacing.s;
          final fits =
              room >= 120 &&
              FitText.fitScale(
                    context,
                    label,
                    DefaultTextStyle.of(context).style.merge(tt.titleMedium),
                    room,
                  ) ==
                  1;
          if (fits) {
            return Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: AppSpacing.s),
                controls,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              text,
              const SizedBox(height: AppSpacing.s),
              Align(alignment: AlignmentDirectional.centerEnd, child: controls),
            ],
          );
        },
      ),
    );
  }
}

/// Nome della lista da salvare. Possiede il proprio controller: viene liberato
/// solo a fine animazione di chiusura (vedi il crash di Modifica nome).
class _ListNameDialog extends StatefulWidget {
  const _ListNameDialog();

  @override
  State<_ListNameDialog> createState() => _ListNameDialogState();
}

class _ListNameDialogState extends State<_ListNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.saveAsList),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.listNameLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
