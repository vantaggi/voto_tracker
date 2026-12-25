import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/cast_service.dart';

/// Ponte Flutter del Chromecast di prova (FEAT-013, C0): il lato nativo è
/// simulato con un canale finto.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.cioti.voto_tracker/cast');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final sent = <Map<String, dynamic>>[];

  Future<void> fromNative(String method, Object? args) async {
    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
      (_) {},
    );
  }

  test('senza lato nativo (release) non è disponibile', () async {
    messenger.setMockMethodCallHandler(channel, null);
    await CastService.instance.init();
    expect(CastService.instance.available, isFalse);
  });

  test('collegato: manda lo stato subito e dopo ogni voto', () async {
    SharedPreferences.setMockInitialValues({});
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'init':
          return {'available': true, 'receiverId': 'ABCD1234'};
        case 'send':
          sent.add(
            jsonDecode(call.arguments as String) as Map<String, dynamic>,
          );
          return true;
      }
      return null;
    });
    final cast = CastService.instance;
    await cast.init();
    expect(cast.available, isTrue);
    expect(cast.receiverId, 'ABCD1234');

    final p = ScrutinyProvider();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    await cast.attach(p, lookupAppLocalizations(const Locale('it')));

    await fromNative('routes', [
      {'id': 'r1', 'name': 'TV salotto', 'desc': 'Chromecast'},
    ]);
    expect(cast.routes.single.name, 'TV salotto');

    // Prima del collegamento i voti non partono.
    p.vote(0);
    await Future<void>.delayed(CastService.sendDelay * 2);
    expect(sent, isEmpty);

    await fromNative('session', {'state': 'connected', 'device': 'TV salotto'});
    expect(cast.state, CastState.connected);
    expect(sent, hasLength(1));
    expect(sent.single['v'], 1);
    expect((sent.single['rows'] as List).first['v'], 1);

    // Tre voti a raffica diventano un solo messaggio, con seq crescente.
    p
      ..vote(0)
      ..vote(1)
      ..vote(0);
    await Future<void>.delayed(CastService.sendDelay * 2);
    expect(sent, hasLength(2));
    expect(sent.last['seq'] as int, greaterThan(sent.first['seq'] as int));
    expect((sent.last['rows'] as List).first['v'], 3);

    await fromNative('session', {'state': 'idle'});
    expect(cast.device, isNull);
    p.vote(1);
    await Future<void>.delayed(CastService.sendDelay * 2);
    expect(sent, hasLength(2));
  });
}
