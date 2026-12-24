import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/domain/scrutiny_engine.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/services/configuration_service.dart';

/// Regressioni della caccia ai bug di dicembre 2026 (BUG-019..022).
Future<ScrutinyProvider> _provider({int voters = 3}) async {
  SharedPreferences.setMockInitialValues({});
  final p = ScrutinyProvider();
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  p.updateSettings(
    Settings(
      totalVoters: voters,
      participantsCount: 2,
      showBlankVotes: false,
      showNullVotes: false,
    ),
  );
  return p;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const n = CandidateType.normal, b = CandidateType.blank;

  group('BUG-019 tutte schede bianche o nulle', () {
    for (final rule in VictoryRule.values) {
      test('nessun eletto con 0 voti (${rule.name})', () {
        final o = ScrutinyEngine.evaluate(
          types: [n, n, b],
          votes: [0, 0, 5],
          totalVoters: 5,
          rule: rule,
        );
        expect(o.status, WinnerStatus.tie);
        expect(o.winnerIndex, isNull);
      });
    }

    test('a scrutinio aperto 0 a 0 non è ancora un esito', () {
      final o = ScrutinyEngine.evaluate(
        types: [n, n, b],
        votes: [0, 0, 2],
        totalVoters: 5,
      );
      expect(o.status, WinnerStatus.none);
    });
  });

  test('BUG-020 ripeti non supera le schede attese', () async {
    final p = await _provider();
    p
      ..vote(0)
      ..vote(0)
      ..vote(1)
      ..undo();
    p.updateSettings(
      Settings(
        totalVoters: 2,
        participantsCount: 2,
        showBlankVotes: false,
        showNullVotes: false,
      ),
    );
    p.redo();
    expect(p.totalVotesAssigned, 2);
    expect(p.remainingVotes, 0);
  });

  test('BUG-021 le schede attese non scendono sotto le contate', () async {
    final p = await _provider(voters: 10);
    for (var i = 0; i < 6; i++) {
      p.vote(i % 2);
    }
    p.updateSettings(
      Settings(
        totalVoters: 4,
        participantsCount: 2,
        showBlankVotes: false,
        showNullVotes: false,
      ),
    );
    expect(p.settings.totalVoters, 6);
    expect(p.remainingVotes, 0);
    expect(p.totalVotesAssigned, 6);
  });

  group('BUG-022 configurazione dei candidati', () {
    test('bianche e nulle sopravvivono a esporta e importa', () async {
      SharedPreferences.setMockInitialValues({});
      final p = ScrutinyProvider();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final file = jsonEncode([
        for (final c in p.candidates)
          Candidate(
            name: c.name,
            votes: 0,
            color: c.color,
            type: c.type,
          ).toJson(),
      ]);
      p.loadConfiguration(ConfigurationService.decode(file));
      expect(p.candidates.where((c) => !c.isTechnical), hasLength(4));
      expect(p.settings.participantsCount, 4);
      expect(p.settings.showBlankVotes, isTrue);
      expect(p.settings.showNullVotes, isTrue);
    });

    test('i file della 2.0 (tipo perso) tornano bianche e nulle', () {
      final file = jsonEncode([
        for (final name in ['A', 'B', 'Schede Bianche', 'Schede Nulle'])
          Candidate(
            name: name,
            votes: 0,
            color: const Color(0xFF000000),
          ).toJson(),
      ]);
      final c = ConfigurationService.decode(file);
      expect([for (final x in c) x.type], [n, n, b, CandidateType.spoiled]);
    });

    test('file vuoti, rotti o con troppi candidati vengono rifiutati', () {
      String list(int count) => jsonEncode([
        for (var i = 0; i < count; i++)
          Candidate(
            name: 'C$i',
            votes: 0,
            color: const Color(0xFF000000),
          ).toJson(),
      ]);
      expect(() => ConfigurationService.decode('[]'), throwsFormatException);
      expect(() => ConfigurationService.decode('{'), throwsFormatException);
      expect(
        () => ConfigurationService.decode('{"a":1}'),
        throwsFormatException,
      );
      expect(() => ConfigurationService.decode(list(1)), throwsFormatException);
      expect(() => ConfigurationService.decode(list(9)), throwsFormatException);
      expect(ConfigurationService.decode(list(8)), hasLength(8));
    });

    test(
      'importare solo candidati toglie bianche e nulle dalle impostazioni',
      () async {
        SharedPreferences.setMockInitialValues({});
        final p = ScrutinyProvider();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        p.loadConfiguration([
          for (final name in ['A', 'B', 'C', 'D'])
            Candidate(name: name, votes: 0, color: const Color(0xFF000000)),
        ]);
        expect(p.settings.showBlankVotes, isFalse);
        expect(p.settings.showNullVotes, isFalse);
      },
    );
  });
}
