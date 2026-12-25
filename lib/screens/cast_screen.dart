import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/cast_service.dart';

/// Schermata di prova del Chromecast (FEAT-013, passo C0). Esiste solo nella
/// build di debug: i testi sono in italiano e diventano stringhe tradotte al
/// passo C4, quando la funzione entra nel premium.
class CastScreen extends StatefulWidget {
  const CastScreen({super.key});

  @override
  State<CastScreen> createState() => _CastScreenState();
}

class _CastScreenState extends State<CastScreen> {
  final _cast = CastService.instance;
  late final TextEditingController _id;

  @override
  void initState() {
    super.initState();
    _id = TextEditingController(
      text: _cast.receiverId == 'CC1AD845' ? '' : _cast.receiverId,
    );
    _cast.startScan();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cast.attach(context.read<ScrutinyProvider>(), context.l10n);
  }

  @override
  void dispose() {
    _cast.stopScan();
    _id.dispose();
    super.dispose();
  }

  Future<void> _saveId() async {
    FocusScope.of(context).unfocus();
    await _cast.setReceiverId(_id.text);
    await _cast.stopScan();
    await _cast.startScan();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Trasmetti alla TV (prova)')),
      body: ListenableBuilder(
        listenable: _cast,
        builder: (context, _) {
          final usingDefault = _cast.receiverId == 'CC1AD845';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _id,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'ID applicazione receiver',
                  helperText: usingDefault
                      ? 'Vuoto: si vedono i Chromecast, ma la TV non può mostrare i grafici'
                      : 'In uso: ${_cast.receiverId}',
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check),
                    tooltip: 'Salva',
                    onPressed: _saveId,
                  ),
                ),
                onSubmitted: (_) => _saveId(),
              ),
              const SizedBox(height: 24),
              _StatusCard(cast: _cast),
              const SizedBox(height: 16),
              Text(
                'Dispositivi',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_cast.routes.isEmpty)
                const ListTile(
                  leading: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  title: Text('Cerco i Chromecast sulla stessa rete Wi-Fi…'),
                ),
              for (final r in _cast.routes)
                ListTile(
                  leading: const Icon(Icons.cast),
                  title: Text(r.name),
                  subtitle: r.description == null ? null : Text(r.description!),
                  selected: _cast.device == r.name,
                  onTap: () => _cast.select(r),
                ),
              if (_cast.state == CastState.connected) ...[
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.cancel_presentation),
                  label: const Text('Interrompi trasmissione'),
                  onPressed: _cast.stop,
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Mentre trasmetti puoi tornare alla Home e contare: la TV si aggiorna a ogni voto.',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.cast});
  final CastService cast;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (cast.state) {
      CastState.idle => (Icons.cast, 'Non stai trasmettendo'),
      CastState.connecting => (Icons.cast, 'Collegamento in corso…'),
      CastState.connected => (
        Icons.cast_connected,
        'In onda su ${cast.device ?? 'Chromecast'}',
      ),
      CastState.error => (
        Icons.error_outline,
        'Non riesco ad avviare la pagina sulla TV (errore ${cast.errorCode}). '
            'Controlla l\'ID e che la TV sia registrata come dispositivo di prova.',
      ),
    };
    return Card(
      child: ListTile(leading: Icon(icon), title: Text(text)),
    );
  }
}
