import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/l10n/export_format.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/cast_view.dart';
import 'package:voto_tracker/services/results_snapshot.dart';

/// Un Chromecast trovato in rete.
class CastRoute {
  const CastRoute(this.id, this.name, this.description);
  final String id;
  final String name;
  final String? description;
}

enum CastState { idle, connecting, connected, error }

/// Trasmissione dei grafici al Chromecast (FEAT-013, passo C0 di prova).
///
/// Il lato nativo esiste solo nella build di debug: in release il canale non
/// risponde e [available] resta `false`, quindi nessun pulsante compare.
class CastService extends ChangeNotifier {
  CastService._();
  static final CastService instance = CastService._();

  static const _channel = MethodChannel('com.cioti.voto_tracker/cast');

  /// Intervallo minimo fra due invii: i voti a raffica diventano un messaggio.
  static const sendDelay = Duration(milliseconds: 250);

  bool available = false;
  String receiverId = '';
  List<CastRoute> routes = const [];
  CastState state = CastState.idle;
  String? device;
  int? errorCode;

  ScrutinyProvider? _provider;
  AppLocalizations? _l10n;
  ExportFormat? _format;
  Timer? _pending;
  // Parte dall'ora: dopo un riavvio dell'app la TV non scarta i messaggi nuovi.
  int _seq = DateTime.now().millisecondsSinceEpoch;

  Future<void> init() async {
    try {
      final r = await _channel.invokeMapMethod<String, dynamic>('init');
      available = r?['available'] == true;
      receiverId = r?['receiverId'] as String? ?? '';
    } on MissingPluginException {
      available = false;
    } on PlatformException {
      available = false;
    }
    if (available) _channel.setMethodCallHandler(_onNative);
    notifyListeners();
  }

  Future<dynamic> _onNative(MethodCall call) async {
    switch (call.method) {
      case 'routes':
        routes = [
          for (final r in (call.arguments as List).cast<Map>())
            CastRoute(
              r['id'] as String,
              r['name'] as String,
              r['desc'] as String?,
            ),
        ];
      case 'session':
        final m = call.arguments as Map;
        state = CastState.values.byName(m['state'] as String);
        device = m['device'] as String? ?? device;
        errorCode = m['code'] as int?;
        if (state == CastState.connected) _sendNow();
        if (state == CastState.idle) device = null;
      case 'sendFailed':
        errorCode = call.arguments as int?;
    }
    notifyListeners();
  }

  Future<void> setReceiverId(String id) async {
    receiverId = await _channel.invokeMethod<String>('setReceiverId', id) ?? '';
    notifyListeners();
  }

  Future<void> startScan() => _channel.invokeMethod('startScan');
  Future<void> stopScan() => _channel.invokeMethod('stopScan');
  Future<void> select(CastRoute r) => _channel.invokeMethod('select', r.id);
  Future<void> stop() => _channel.invokeMethod('stop');

  /// Collega lo scrutinio: a ogni voto, se si sta trasmettendo, manda lo stato.
  Future<void> attach(ScrutinyProvider provider, AppLocalizations l10n) async {
    _format = await ExportFormat.load(l10n.localeName);
    _l10n = l10n;
    if (!identical(_provider, provider)) {
      _provider?.removeListener(_schedule);
      _provider = provider..addListener(_schedule);
    }
  }

  void _schedule() {
    if (state != CastState.connected) return;
    _pending ??= Timer(sendDelay, _sendNow);
  }

  void _sendNow() {
    _pending?.cancel();
    _pending = null;
    final p = _provider, l10n = _l10n, f = _format;
    if (p == null || l10n == null || f == null) return;
    final snap = ResultsSnapshot.fromProvider(p, l10n, f, at: DateTime.now());
    final view = CastView.fromSnapshot(
      snap,
      l10n,
      f,
      scrutinyId: p.currentScrutinyId ?? 'corrente',
      seq: ++_seq,
    );
    _channel.invokeMethod('send', view.encode());
  }
}
