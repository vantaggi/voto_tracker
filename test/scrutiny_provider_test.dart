import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Crea un provider con prefs vuote e attende che `_loadState` (async) si
/// stabilizzi, così i test partono da uno stato deterministico.
Future<ScrutinyProvider> _freshProvider() async {
  SharedPreferences.setMockInitialValues({});
  final provider = ScrutinyProvider();
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return provider;
}

/// Riduce lo scrutinio a `count` candidati "puri" (senza schede bianche/nulle)
/// con un totale votanti noto: scenario controllato per i test sul vincitore.
Future<ScrutinyProvider> _providerWith({
  required int candidates,
  required int voters,
}) async {
  final provider = await _freshProvider();
  provider.updateSettings(
    Settings(
      totalVoters: voters,
      participantsCount: candidates,
      showBlankVotes: false,
      showNullVotes: false,
    ),
  );
  await Future<void>.delayed(Duration.zero);
  return provider;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Settings', () {
    test('clampa totalVoters e participantsCount nel costruttore', () {
      final s = Settings(totalVoters: 0, participantsCount: 1);
      expect(s.totalVoters, 1);
      expect(s.participantsCount, AppStrings.minParticipants);
    });

    test('round-trip JSON', () {
      final s = Settings(
        totalVoters: 250,
        participantsCount: 5,
        showBlankVotes: false,
        showNullVotes: true,
      );
      final r = Settings.fromJson(s.toJson());
      expect(r.totalVoters, 250);
      expect(r.participantsCount, 5);
      expect(r.showBlankVotes, false);
      expect(r.showNullVotes, true);
    });
  });

  group('ScrutinyProvider — stato iniziale', () {
    test('default: 4 candidati + bianche + nulle, nessun vincitore', () async {
      final p = await _freshProvider();
      expect(p.candidates.length, 6); // 4 + bianche + nulle
      expect(p.winnerStatus, WinnerStatus.none);
      expect(p.winnerName, isNull);
      expect(p.totalVotesAssigned, 0);
      expect(p.remainingVotes, 100);
      expect(p.canUndo, isFalse);
    });
  });

  group('ScrutinyProvider — voto e log', () {
    test('increment aumenta voti, totale e abilita undo', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(0);
      p.vote(1);
      expect(p.candidates[0].votes, 2);
      expect(p.candidates[1].votes, 1);
      expect(p.totalVotesAssigned, 3);
      expect(p.remainingVotes, 7);
      expect(p.canUndo, isTrue);
    });

    test('decrement rimuove l\'ultima occorrenza di quel candidato', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(0);
      p.vote(0, increment: false);
      expect(p.candidates[0].votes, 1);
      expect(p.totalVotesAssigned, 1);
    });

    test('undo annulla l\'ultima azione', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(1);
      p.undo();
      expect(p.candidates[1].votes, 0);
      expect(p.candidates[0].votes, 1);
      expect(p.totalVotesAssigned, 1);
    });

    test('non si vota oltre i votanti previsti', () async {
      final p = await _providerWith(candidates: 2, voters: 1);
      p.vote(0);
      p.vote(1); // remaining == 0 -> ignorato
      expect(p.totalVotesAssigned, 1);
      expect(p.candidates[1].votes, 0);
    });

    test('reset azzera voti e log', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(1);
      p.reset();
      expect(p.totalVotesAssigned, 0);
      expect(p.canUndo, isFalse);
      expect(p.canRedo, isFalse);
    });
  });

  group('ScrutinyProvider — redo', () {
    test('canRedo è falso finché non si annulla', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      expect(p.canRedo, isFalse);
    });

    test('redo riapplica l\'azione annullata', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(1);
      p.undo();
      expect(p.canRedo, isTrue);
      expect(p.candidates[1].votes, 0);
      p.redo();
      expect(p.candidates[1].votes, 1);
      expect(p.totalVotesAssigned, 2);
      expect(p.canRedo, isFalse);
    });

    test('una nuova azione invalida il redo', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.undo();
      expect(p.canRedo, isTrue);
      p.vote(1); // nuova azione
      expect(p.canRedo, isFalse);
    });

    test('redo è no-op senza azioni annullate', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.redo();
      expect(p.totalVotesAssigned, 1);
    });
  });

  group('ScrutinyProvider — vincitore', () {
    test('WIN-005: Chiudi scrutinio con meno schede delle attese', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      expect(p.canCloseEarly, isFalse);
      p.vote(0);
      p.vote(0);
      p.vote(1);
      expect(p.canCloseEarly, isTrue);
      expect(p.winnerStatus, WinnerStatus.none);
      p.closeEarly();
      expect(p.settings.totalVoters, 3);
      expect(p.remainingVotes, 0);
      expect(p.winnerStatus, WinnerStatus.elected);
      expect(p.canCloseEarly, isFalse);
      // Azzera rimette le schede previste prima della chiusura.
      p.reset();
      expect(p.settings.totalVoters, 10);
      expect(p.settings.expectedBeforeClose, isNull);
    });

    test('WIN-005: avvisa se chiudendo il quorum non regge', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.updateSettings(
        Settings(
          totalVoters: 10,
          participantsCount: 2,
          showBlankVotes: false,
          showNullVotes: false,
          eligibleVoters: 10,
          quorumPercent: 50,
        ),
      );
      p.vote(0);
      p.vote(1);
      p.vote(0);
      expect(p.quorumReachedIfClosed, isFalse);
      p.closeEarly();
      expect(p.winnerStatus, WinnerStatus.noQuorum);
    });

    test('WIN-004: nomi di chi va al ballottaggio', () async {
      final p = await _providerWith(candidates: 3, voters: 5);
      p.updateSettings(
        Settings(
          totalVoters: 5,
          participantsCount: 3,
          showBlankVotes: false,
          showNullVotes: false,
          victoryRule: VictoryRule.absoluteMajority,
        ),
      );
      p.vote(0);
      p.vote(1);
      p.vote(2);
      p.vote(1);
      expect(p.runoffNames, isNull);
      p.vote(0);
      expect(p.winnerStatus, WinnerStatus.noMajority);
      expect(p.runoffNames, [
        '${AppStrings.candidatePrefix} 1',
        '${AppStrings.candidatePrefix} 2',
      ]);
    });

    test('vittoria matematica per vantaggio incolmabile', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      for (var i = 0; i < 6; i++) {
        p.vote(0);
      }
      p.vote(1);
      // gap 5 > remaining 3 -> vincitore deciso prima della fine
      expect(p.winnerName, '${AppStrings.candidatePrefix} 1');
      expect(p.winnerStatus, WinnerStatus.mathematical);
    });

    test('pareggio a scrutinio chiuso', () async {
      final p = await _providerWith(candidates: 2, voters: 4);
      p.vote(0);
      p.vote(0);
      p.vote(1);
      p.vote(1);
      expect(p.remainingVotes, 0);
      expect(p.winnerStatus, WinnerStatus.tie);
      expect(p.winnerName, isNull);
    });

    test('eletto a scrutinio chiuso', () async {
      final p = await _providerWith(candidates: 2, voters: 3);
      p.vote(0);
      p.vote(0);
      p.vote(1);
      expect(p.remainingVotes, 0);
      expect(p.winnerName, '${AppStrings.candidatePrefix} 1');
      expect(p.winnerStatus, WinnerStatus.elected);
    });

    test(
      'winnerStatus e isTie riflettono lo stato (enum, non stringhe)',
      () async {
        final p = await _providerWith(candidates: 2, voters: 10);
        expect(p.winnerStatus, WinnerStatus.none);
        for (var i = 0; i < 6; i++) {
          p.vote(0);
        }
        p.vote(1);
        expect(p.winnerStatus, WinnerStatus.mathematical);
        expect(p.hasWinner, isTrue);
        expect(p.isTie, isFalse);
        expect(p.winnerName, '${AppStrings.candidatePrefix} 1');
      },
    );
  });

  group('ScrutinyProvider — tipi candidato', () {
    test('default: 4 normali + 1 bianca + 1 nulla', () async {
      final p = await _freshProvider();
      expect(
        p.candidates.where((c) => c.type == CandidateType.normal).length,
        4,
      );
      expect(p.candidates.any((c) => c.type == CandidateType.blank), isTrue);
      expect(p.candidates.any((c) => c.type == CandidateType.spoiled), isTrue);
    });

    test('fromJson deduce il tipo dai dati legacy (senza campo type)', () {
      final blank = Candidate.fromJson({
        'name': AppStrings.blankVotes,
        'votes': 0,
        'color': 0xFF000000,
      });
      expect(blank.type, CandidateType.blank);
      expect(blank.isTechnical, isTrue);
    });
  });

  group('ScrutinyProvider — export & history', () {
    test('history cresce con i voti partendo dal punto 0', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(0);
      p.vote(1);
      expect(p.history, [
        [0, 0],
        [1, 0],
        [1, 1],
      ]);
    });

    test('history per posizione: due candidati con lo stesso nome', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.renameCandidate(0, 'Rossi');
      p.renameCandidate(1, 'Rossi');
      p.vote(0);
      p.vote(1);
      p.vote(1);
      expect(p.history.last, [1, 2]);
    });

    test('liveScrutiny riflette i voti anche prima del salvataggio', () async {
      final p = await _providerWith(candidates: 2, voters: 10);
      p.vote(1);
      final s = p.liveScrutiny(DateTime(2026, 11, 12));
      expect(s!.voteLog, [1]);
      expect(s.candidates[1].votes, 1);
      expect(s.id, p.currentScrutinyId);
    });
  });
}
