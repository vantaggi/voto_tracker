import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/domain/scrutiny_engine.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/l10n/export_format.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/services/cast_view.dart';
import 'package:voto_tracker/services/results_snapshot.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';

final it = lookupAppLocalizations(const Locale('it'));
final en = lookupAppLocalizations(const Locale('en'));
final at = DateTime(2026, 12, 25, 21, 14);

/// Fotografia di prova: [votes] per i reali, poi bianche e nulle. Le schede
/// escono dall'urna mescolate (sempre nello stesso modo), come in uno spoglio.
ResultsSnapshot snap({
  required List<String> names,
  required List<int> votes,
  int blank = 0,
  int spoiled = 0,
  int voters = 100,
  WinnerStatus status = WinnerStatus.none,
  String? winner,
  int? votesToWin,
  String title = 'Elezione del rappresentante di classe 3ª B',
  AppLocalizations? l10n,
}) {
  final candidates = [
    for (var i = 0; i < votes.length; i++)
      Candidate(
        name: names[i],
        votes: votes[i],
        color: CandidatePalette.candidates[i % 8],
      ),
    Candidate(
      name: 'b',
      votes: blank,
      color: CandidatePalette.blank,
      type: CandidateType.blank,
    ),
    Candidate(
      name: 's',
      votes: spoiled,
      color: CandidatePalette.spoiled,
      type: CandidateType.spoiled,
    ),
  ];
  final log = _shuffled([
    for (var i = 0; i < candidates.length; i++)
      for (var k = 0; k < candidates[i].votes; k++) i,
  ]);
  return ResultsSnapshot.of(
    title: title,
    at: at,
    candidates: candidates,
    settings: Settings(totalVoters: voters, participantsCount: votes.length),
    status: status,
    winnerName: winner,
    votesToWin: votesToWin,
    history: ScrutinyEngine.history(candidates.length, log),
    l10n: l10n ?? it,
  );
}

/// Mescola [list] sul posto con un generatore fisso, e la restituisce.
List<int> _shuffled(List<int> list) {
  var seed = 11;
  for (var i = list.length - 1; i > 0; i--) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    final j = seed % (i + 1);
    final t = list[i];
    list[i] = list[j];
    list[j] = t;
  }
  return list;
}

const _four = ['Giulia Rossi', 'Marco Bianchi', 'Sara Verdi', 'Luca Neri'];

/// Stati usati dalle schermate di prova della pagina TV (passo C2).
Map<String, ResultsSnapshot> fixtures() => {
  'corso': snap(
    names: _four,
    votes: [41, 37, 22, 12],
    blank: 5,
    spoiled: 3,
    voters: 180,
    votesToWin: 50,
  ),
  'eletto': snap(
    names: _four,
    votes: [71, 52, 31, 16],
    blank: 6,
    spoiled: 4,
    voters: 180,
    status: WinnerStatus.elected,
    winner: 'Giulia Rossi',
  ),
  'pareggio': snap(names: _four, votes: [30, 30, 12, 8], blank: 2, voters: 180),
  'otto': snap(
    title: 'Consiglio comunale · Lista civica · Seggio 4 (via Garibaldi)',
    names: [
      'Anna Maria Ferraris De Santis',
      'Pietro Colombo',
      'Francesca Romano',
      'Giovanni Ricci',
      'Chiara Marino',
      'Alessandro Greco',
      'Elena Bruno',
      'Davide Gallo',
    ],
    votes: [28, 26, 19, 17, 15, 11, 8, 4],
    blank: 6,
    spoiled: 2,
    voters: 300,
  ),
  'venti': snap(
    title: 'Assemblea dei soci 2026',
    names: [for (var i = 1; i <= 20; i++) 'Candidato numero $i'],
    votes: [for (var i = 20; i >= 1; i--) i * 2],
    blank: 3,
    spoiled: 1,
    voters: 500,
  ),
  'vuoto': snap(names: _four, votes: [0, 0, 0, 0], voters: 180),
};

void main() {
  late ExportFormat fit;
  late ExportFormat fen;
  setUpAll(() async {
    fit = await ExportFormat.load('it');
    fen = await ExportFormat.load('en');
  });

  CastView view(ResultsSnapshot s, {int seq = 1, ExportFormat? f}) =>
      CastView.fromSnapshot(s, it, f ?? fit, scrutinyId: 'abc', seq: seq);

  test('intestazione: schema, id, progressivo, testi tradotti', () {
    final j = view(fixtures()['corso']!, seq: 7).json;
    expect(j['v'], CastView.schemaVersion);
    expect(j['id'], 'abc');
    expect(j['seq'], 7);
    expect(j['at'], '21:14');
    expect(j['count'], '120 di 180 schede');
    expect(j['rest'], '60 rimanenti');
    expect(j['outcome'], {'k': 'need', 't': 'Mancano 50 voti per la vittoria'});
    expect(j['labels'], {
      'ranking': 'Classifica',
      'trend': 'Andamento',
      'axis': 'Schede contate',
    });
  });

  test('righe in ordine di classifica, bianche e nulle a parte', () {
    final j = view(
      snap(names: _four, votes: [2, 6, 4, 0], blank: 1, spoiled: 1),
    ).json;
    final rows = (j['rows']! as List).cast<Map<String, Object?>>();
    expect(
      [for (final r in rows) r['n']],
      ['Marco Bianchi', 'Sara Verdi', 'Giulia Rossi', 'Luca Neri'],
    );
    expect([for (final r in rows) r['r']], [1, 2, 3, 4]);
    expect(rows.first['c'], '#007FD7');
    expect(rows.first['p'], '42,9%');
    expect(rows.first['w'], closeTo(0.4286, 1e-4));
    final tech = (j['tech']! as List).cast<Map<String, Object?>>();
    expect([for (final r in tech) r['n']], ['Schede bianche', 'Schede nulle']);
    expect(tech.every((r) => !r.containsKey('r')), isTrue);
  });

  test('esiti: eletto, pareggio in testa, nessun voto', () {
    final f = fixtures();
    expect(view(f['eletto']!).json['outcome'], {
      'k': 'win',
      't': 'ELETTO: Giulia Rossi',
    });
    expect(view(f['pareggio']!).json['outcome'], {
      'k': 'lead_tie',
      't': 'Pareggio in testa',
    });
    expect(view(f['vuoto']!).json['outcome'], {'k': 'none', 't': ''});
    final tie = snap(
      names: _four,
      votes: [5, 5, 0, 0],
      voters: 10,
      status: WinnerStatus.tie,
    );
    expect(view(tie).json['outcome'], {'k': 'end', 't': 'Pareggio'});
  });

  test('inglese', () {
    final s = snap(names: _four, votes: [3, 1, 0, 0], voters: 10, l10n: en);
    final j = CastView.fromSnapshot(s, en, fen, scrutinyId: 'x', seq: 1).json;
    expect(j['count'], '4 of 10 ballots');
    expect((j['rows']! as List).first['p'], '75.0%');
    expect((j['labels']! as Map)['ranking'], 'Ranking');
  });

  test('scrutinio vuoto: niente divisioni per zero', () {
    final j = view(fixtures()['vuoto']!).json;
    final rows = (j['rows']! as List).cast<Map<String, Object?>>();
    expect(rows.every((r) => r['w'] == 0), isTrue);
    expect(j['hist'], [
      [0, 0, 0, 0],
    ]);
  });

  test(
    'storia ricampionata: primo e ultimo punto sempre, colonne ordinate',
    () {
      final s = fixtures()['venti']!;
      expect(s.history.length, greaterThan(CastView.maxHistoryPoints));
      final hist = (view(s).json['hist']! as List).cast<List<int>>();
      expect(hist.length, CastView.maxHistoryPoints);
      expect(hist.first, everyElement(0));
      final last = s.history.last;
      final order = [for (final r in s.candidates) r.index];
      expect(hist.last, [for (final i in order) last[i]]);
      expect(hist.first.length, 20);
    },
  );

  test('30 candidati con nomi lunghi stanno sotto il tetto in byte', () {
    final s = snap(
      names: [for (var i = 0; i < 30; i++) 'Nome lunghissimo ' * 6 + '$i'],
      votes: [for (var i = 0; i < 30; i++) 40 - i],
      blank: 10,
      spoiled: 10,
      voters: 2000,
    );
    final v = view(s);
    expect(v.byteLength, lessThan(CastView.maxBytes));
    final first = (v.json['rows']! as List).first as Map;
    expect((first['n']! as String).runes.length, CastView.maxNameLength);
    expect(first['n'], endsWith('…'));
  });

  test('stesso stato, stesso messaggio salvo il progressivo', () {
    final s = fixtures()['corso']!;
    final a = view(s, seq: 1).json..remove('seq');
    final b = view(s, seq: 2).json..remove('seq');
    expect(jsonEncode(a), jsonEncode(b));
  });

  // Messaggi di prova per la pagina TV (cast_receiver/v1/fixtures/): li
  // rigenera `UPDATE_CAST_FIXTURES=true flutter test test/cast_view_test.dart`,
  // altrimenti il test controlla che siano allineati al codice.
  test('messaggi di prova della pagina TV allineati', () {
    final update = Platform.environment['UPDATE_CAST_FIXTURES'] == 'true';
    final dir = Directory('cast_receiver/v1/fixtures');
    if (update) dir.createSync(recursive: true);
    var seq = 1;
    for (final e in fixtures().entries) {
      final text =
          '${const JsonEncoder.withIndent('  ').convert(view(e.value, seq: seq++).json)}\n';
      final file = File('${dir.path}/${e.key}.json');
      if (update) {
        file.writeAsStringSync(text);
      } else {
        expect(file.readAsStringSync(), text, reason: file.path);
      }
    }
    // Dimostrazione: uno scrutinio di 60 schede, uno stato per scheda.
    final demo = '${jsonEncode(demoSequence(it, fit))}\n';
    final file = File('${dir.path}/demo.json');
    if (update) {
      file.writeAsStringSync(demo);
    } else {
      expect(file.readAsStringSync(), demo, reason: file.path);
    }
  });
}

/// Scrutinio dimostrativo per la pagina TV aperta in Chrome (?demo): stati
/// calcolati dal vero motore dello scrutinio, scheda dopo scheda.
List<Map<String, Object?>> demoSequence(AppLocalizations l, ExportFormat f) {
  const voters = 60;
  final types = [
    for (var i = 0; i < 4; i++) CandidateType.normal,
    CandidateType.blank,
    CandidateType.spoiled,
  ];
  // Urna deterministica: 22, 19, 10, 5 voti, 3 bianche, 1 nulla.
  final urn = <int>[
    for (final (i, n) in const [
      (0, 22),
      (1, 19),
      (2, 10),
      (3, 5),
      (4, 3),
      (5, 1),
    ])
      for (var k = 0; k < n; k++) i,
  ];
  _shuffled(urn);
  final out = <Map<String, Object?>>[];
  for (var k = 0; k <= urn.length; k++) {
    final log = urn.sublist(0, k);
    final votes = ScrutinyEngine.tally(types.length, log);
    final o = ScrutinyEngine.evaluate(
      types: types,
      votes: votes,
      totalVoters: voters,
    );
    final candidates = [
      for (var i = 0; i < 4; i++)
        Candidate(
          name: _four[i],
          votes: votes[i],
          color: CandidatePalette.candidates[i],
        ),
      Candidate(
        name: 'b',
        votes: votes[4],
        color: CandidatePalette.blank,
        type: CandidateType.blank,
      ),
      Candidate(
        name: 's',
        votes: votes[5],
        color: CandidatePalette.spoiled,
        type: CandidateType.spoiled,
      ),
    ];
    final s = ResultsSnapshot.of(
      title: 'Elezione del rappresentante di classe 3ª B',
      at: at.add(Duration(seconds: 20 * k)),
      candidates: candidates,
      settings: Settings(totalVoters: voters, participantsCount: 4),
      status: o.status,
      winnerName: o.winnerIndex == null ? null : _four[o.winnerIndex!],
      votesToWin: o.votesToWin,
      history: ScrutinyEngine.history(types.length, log),
      l10n: l,
    );
    out.add(
      CastView.fromSnapshot(s, l, f, scrutinyId: 'demo', seq: k + 1).json,
    );
  }
  return out;
}
