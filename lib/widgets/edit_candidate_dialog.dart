import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/theme/grow_route.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';
import 'package:voto_tracker/theme/app_motion.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Diametro di un colore nella scelta.
const double _swatchSize = 36;

/// Apre "Modifica candidato" per il candidato [index] e salva nome, colore e
/// risultato precedente se confermati.
Future<void> showEditCandidateDialog(BuildContext context, int index) async {
  final provider = context.read<ScrutinyProvider>();
  int? current = index;
  while (current != null && context.mounted) {
    final i = current;
    final candidate = provider.candidates[i];
    // ONB-002: a scrutinio vuoto "Avanti" salva e apre il prossimo candidato
    // che ha ancora il nome predefinito, così i nomi si danno di fila.
    final next = _nextToName(provider, i);
    final result = await showAppDialog<_CandidateEdit>(
      context: context,
      builder: (_) => _EditCandidateDialog(
        name: candidate.name,
        color: candidate.color,
        pickColor: !candidate.isTechnical,
        previousPercentage: candidate.previousPercentage,
        hasNext: next != null,
        namesLeft:
            provider.totalVotesAssigned == 0 &&
                (provider.hasDefaultName(i) || next != null)
            ? _namesLeft(provider, i)
            : null,
      ),
    );
    if (result == null) return;
    provider.renameCandidate(i, result.name);
    if (result.color != candidate.color) {
      provider.setCandidateColor(i, result.color);
    }
    provider.setCandidatePreviousPercentage(i, result.previousPercentage);
    current = result.next ? _nextToName(provider, i) : null;
  }
}

/// Prossimo candidato dopo [i] col nome ancora da dare, a scrutinio vuoto.
int? _nextToName(ScrutinyProvider p, int i) {
  if (p.totalVotesAssigned > 0) return null;
  for (var j = i + 1; j < p.candidates.length; j++) {
    if (p.hasDefaultName(j)) return j;
  }
  return null;
}

/// Quanti nomi restano da dare, questo compreso ("1 di 4" saltava i numeri
/// dei nomi già dati).
int _namesLeft(ScrutinyProvider p, int i) {
  var left = 0;
  for (var j = i; j < p.candidates.length; j++) {
    if (j == i || p.hasDefaultName(j)) left++;
  }
  return left;
}

/// Valori confermati nel dialog di modifica.
class _CandidateEdit {
  const _CandidateEdit(
    this.name,
    this.color,
    this.previousPercentage, {
    this.next = false,
  });
  final bool next;
  final String name;
  final Color color;
  final double? previousPercentage;
}

/// Dialog "Modifica candidato" (FIX-006, ridisegno S6): nome, colore dalla
/// tavolozza e risultato precedente. Possiede i propri controller e li
/// libera nel suo dispose, cioè solo quando l'animazione di chiusura è finita.
class _EditCandidateDialog extends StatefulWidget {
  const _EditCandidateDialog({
    required this.name,
    required this.color,
    required this.pickColor,
    this.previousPercentage,
    this.hasNext = false,
    this.namesLeft,
  });

  final String name;
  final Color color;

  /// "Avanti" al posto di Annulla e Salva (ONB-002).
  final bool hasNext;

  /// Nomi ancora da dare, questo compreso; `null` fuori dalla sequenza.
  final int? namesLeft;

  /// Bianche e nulle tengono il loro grigio.
  final bool pickColor;
  final double? previousPercentage;

  @override
  State<_EditCandidateDialog> createState() => _EditCandidateDialogState();
}

class _EditCandidateDialogState extends State<_EditCandidateDialog> {
  // Nella sequenza il nome predefinito è già selezionato: si scrive sopra.
  late final TextEditingController _name =
      TextEditingController(text: widget.name)
        ..selection = widget.namesLeft == null
            ? TextSelection.collapsed(offset: widget.name.length)
            : TextSelection(baseOffset: 0, extentOffset: widget.name.length);
  TextEditingController? _previous;
  late Color _color = widget.color;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Il valore iniziale si scrive con la virgola in italiano.
    _previous ??= TextEditingController(
      text: widget.previousPercentage == null
          ? ''
          : formatOneDecimal(context, widget.previousPercentage!),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _previous?.dispose();
    super.dispose();
  }

  void _save({bool next = false}) {
    if (_name.text.trim().isEmpty) return;
    final text = _previous!.text.trim();
    final previous = text.isEmpty
        ? null
        : double.tryParse(text.replaceAll(',', '.'));
    Navigator.pop(
      context,
      _CandidateEdit(_name.text.trim(), _color, previous, next: next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      // Quanti nomi mancano, sotto il titolo: accanto, al 200% il titolo si
      // spezzava a metà parola.
      title: widget.namesLeft == null
          ? Text(l10n.editName)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.editName),
                Text(
                  l10n.nameStepLeft(widget.namesLeft!),
                  style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.candidateName),
            textCapitalization: TextCapitalization.words,
            textInputAction: widget.hasNext
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: (_) => _save(next: widget.hasNext),
          ),
          if (widget.pickColor) ...[
            const SizedBox(height: AppSpacing.l),
            Text(
              l10n.candidateColor,
              style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              children: [
                for (final (i, color) in CandidatePalette.candidates.indexed)
                  _Swatch(
                    color: color,
                    selected: color.toARGB32() == _color.toARGB32(),
                    label: l10n.candidateColorOption(i + 1),
                    onTap: () => setState(() => _color = color),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          // L'etichetta sta sopra il campo, come "Colore": dentro il campo al
          // 200% si tagliava in "Percentuale d…". MergeSemantics la fa leggere
          // a TalkBack insieme al campo.
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.previousResultLabel,
                  style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _previous,
                  decoration: InputDecoration(
                    suffixText: '%',
                    hintText: l10n.previousResultHintNumber(
                      formatOneDecimal(context, 25.5),
                    ),
                    helperText: l10n.previousResultHelper,
                    helperMaxLines: 4,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Con "Avanti" due pulsanti soli (tre andavano in colonna a 360 dp):
        // si esce senza salvare con Indietro o toccando fuori, come prima.
        if (!widget.hasNext)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        if (widget.hasNext) ...[
          TextButton(onPressed: _save, child: Text(l10n.nameDone)),
          FilledButton.icon(
            onPressed: () => _save(next: true),
            icon: const Icon(Icons.arrow_forward),
            label: Text(l10n.nameNext),
          ),
        ] else
          FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

/// Un colore della tavolozza, con la spunta se scelto. Area di tocco 48dp.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: AppTouch.minTarget / 2,
        child: SizedBox.square(
          dimension: AppTouch.minTarget,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              width: _swatchSize,
              height: _swatchSize,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: cs.onSurface, width: 3)
                    : null,
              ),
              child: selected
                  ? Icon(
                      Icons.check,
                      size: AppSpacing.l + AppSpacing.xs,
                      color: CandidatePalette.onColor(color),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
