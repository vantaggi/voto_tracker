import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/models/settings.dart';

/// Stato del vincitore. Identità stabile (non basata su stringhe):
/// `mathematical` = vittoria già certa a scrutinio aperto,
/// `elected` = vincitore a scrutinio chiuso, `tie` = pareggio finale,
/// `noMajority` = maggioranza assoluta non raggiunta (serve un ballottaggio),
/// `noQuorum` = affluenza sotto il quorum, elezione non valida.
enum WinnerStatus { none, mathematical, elected, tie, noMajority, noQuorum }

/// Esiti senza un vincitore da proclamare.
extension WinnerStatusX on WinnerStatus {
  bool get isInconclusive =>
      this == WinnerStatus.tie ||
      this == WinnerStatus.noMajority ||
      this == WinnerStatus.noQuorum;
}

/// Esito di uno scrutinio calcolato da [ScrutinyEngine]. Tutti gli indici si
/// riferiscono all'ordine dei candidati passato all'engine (quello mostrato a
/// schermo, che non viene mai riordinato).
class ScrutinyOutcome {
  const ScrutinyOutcome({
    required this.totalAssigned,
    required this.remaining,
    required this.ranks,
    required this.status,
    required this.winnerIndex,
    required this.votesToWin,
    this.runoff,
  });

  /// Schede scrutinate (bianche e nulle comprese).
  final int totalAssigned;

  /// Schede ancora da scrutinare (`totalVoters - totalAssigned`).
  final int remaining;

  /// Posizione in classifica (da 1) per ogni candidato, schede tecniche
  /// comprese. A parità di voti vale l'ordine originale.
  final List<int> ranks;

  final WinnerStatus status;

  /// Indice del vincitore; `null` se non c'è o in caso di pareggio.
  final int? winnerIndex;

  /// "Magic number": voti che mancano al primo per avere un vantaggio
  /// incolmabile sul secondo. `null` se non ci sono candidati reali.
  final int? votesToWin;

  /// Con esito [WinnerStatus.noMajority]: indici dei due candidati che vanno
  /// al ballottaggio. Lista vuota a scrutinio chiuso con parità per il
  /// secondo posto (decide il regolamento); `null` se a scrutinio aperto non
  /// è ancora certo chi ci va, e negli altri esiti.
  final List<int>? runoff;
}

/// Logica pura dello scrutinio: niente Flutter, niente persistenza, niente
/// stato. Il provider le passa i dati e ne espone il risultato alla UI.
class ScrutinyEngine {
  const ScrutinyEngine._();

  /// Voti per candidato ricavati dal registro delle schede (indici).
  /// Gli indici fuori intervallo vengono ignorati.
  static List<int> tally(int candidateCount, Iterable<int> log) {
    final votes = List<int>.filled(candidateCount, 0);
    for (final i in log) {
      if (i >= 0 && i < candidateCount) votes[i]++;
    }
    return votes;
  }

  /// Andamento dello scrutinio: l'elemento `k` contiene i voti di ogni
  /// candidato dopo le prime `k` schede valide del registro (l'elemento 0 è
  /// tutto a zero).
  static List<List<int>> history(int candidateCount, Iterable<int> log) {
    var current = List<int>.filled(candidateCount, 0);
    final points = [List<int>.of(current)];
    for (final i in log) {
      if (i < 0 || i >= candidateCount) continue;
      current = List<int>.of(current)..[i] += 1;
      points.add(current);
    }
    return points;
  }

  /// Indici ordinati per voti decrescenti; a parità vale l'ordine originale
  /// (ordinamento stabile, la classifica non "salta" fra un voto e l'altro).
  static List<int> ranking(List<int> votes) {
    final order = List<int>.generate(votes.length, (i) => i);
    order.sort((a, b) {
      final byVotes = votes[b].compareTo(votes[a]);
      return byVotes != 0 ? byVotes : a.compareTo(b);
    });
    return order;
  }

  /// Calcola totali, classifica, vincitore e magic number secondo [rule].
  ///
  /// Solo i candidati [CandidateType.normal] possono vincere; bianche e nulle
  /// contano nel totale scrutinato. Con [quorumReached] falso nessun
  /// vincitore viene proclamato ([WinnerStatus.noQuorum]).
  static ScrutinyOutcome evaluate({
    required List<CandidateType> types,
    required List<int> votes,
    required int totalVoters,
    VictoryRule rule = VictoryRule.plurality,
    MajorityBase majorityBase = MajorityBase.allBallots,
    bool quorumReached = true,
  }) {
    assert(types.length == votes.length);
    final order = ranking(votes);
    final ranks = List<int>.filled(votes.length, 0);
    for (var pos = 0; pos < order.length; pos++) {
      ranks[order[pos]] = pos + 1;
    }

    final total = votes.fold<int>(0, (sum, v) => sum + v);
    final remaining = totalVoters - total;
    final closed = remaining <= 0 && total > 0;
    final valid = order.where((i) => types[i] == CandidateType.normal).toList();

    var status = WinnerStatus.none;
    int? winner;
    int? votesToWin;
    List<int>? runoff;

    if (valid.isNotEmpty) {
      final first = votes[valid[0]];
      final second = valid.length >= 2 ? votes[valid[1]] : null;
      // Usato solo a scrutinio chiuso: anche lo 0 a 0 (tutte schede bianche
      // o nulle) è un pareggio, non l'elezione del primo in lista (BUG-019).
      final tieAtTop = second != null && first == second;
      // Più della metà delle schede attese.
      final majority = (totalVoters / 2).floor() + 1;

      switch (rule) {
        case VictoryRule.plurality:
          if (second != null) {
            // Vantaggio incolmabile: anche se tutte le schede mancanti
            // andassero al secondo, il primo resterebbe davanti.
            if (remaining >= 0 && first - second > remaining) {
              status = WinnerStatus.mathematical;
              winner = valid[0];
            }
            final needed = ((second + remaining - first) / 2).floor() + 1;
            votesToWin = needed < 0 ? 0 : needed;
          } else {
            votesToWin = first >= majority ? 0 : majority - first;
          }
          if (closed) {
            // Candidato unico senza voti: nessun eletto (WIN-002).
            final elected = !tieAtTop && first > 0;
            status = tieAtTop ? WinnerStatus.tie : WinnerStatus.none;
            if (elected) status = WinnerStatus.elected;
            winner = elected ? valid[0] : null;
          }
        case VictoryRule.absoluteMajority:
          // `sure`: maggioranza certa anche nel caso peggiore; `possible`:
          // il primo può ancora arrivarci se le schede mancanti vanno a lui.
          final bool sure;
          final bool possible;
          final r = remaining < 0 ? 0 : remaining;
          switch (majorityBase) {
            case MajorityBase.allBallots:
              sure = first >= majority;
              possible = first + r >= majority;
              votesToWin = sure ? 0 : majority - first;
            case MajorityBase.validVotes:
              // Soglia sui voti validi `v`, senza bianche e nulle. Caso
              // peggiore: le schede mancanti sono valide e vanno agli altri
              // (2·primo > v + r). Caso migliore: vanno tutte al primo
              // (2·primo + r > v). Con bianche in arrivo la soglia scende.
              final v = [for (final i in valid) votes[i]]
                  .fold<int>(0, (sum, x) => sum + x);
              sure = first > 0 && 2 * first > v + r;
              possible = 2 * first + r > v;
              final needed = ((v + r - 2 * first) / 2).floor() + 1;
              votesToWin = sure ? 0 : (needed < 0 ? 0 : needed);
          }
          if (sure) {
            status = closed ? WinnerStatus.elected : WinnerStatus.mathematical;
            winner = valid[0];
          } else if (closed) {
            // Pareggio solo se tutti i candidati votati sono pari in testa
            // (5-5, 0-0): con 40-40-20 i primi due vanno al ballottaggio
            // (WIN-003).
            final voted = valid.where((i) => votes[i] > 0).length;
            final tiedAtTop = valid.where((i) => votes[i] == first).length;
            if (first == 0 || (tieAtTop && tiedAtTop >= voted)) {
              status = WinnerStatus.tie;
            } else {
              status = WinnerStatus.noMajority;
              final clearSecond =
                  valid.length < 3 || votes[valid[1]] > votes[valid[2]];
              runoff = clearSecond ? [valid[0], valid[1]] : const [];
            }
          } else if (!possible) {
            // Nessuno può più arrivare alla maggioranza. I due del
            // ballottaggio si dicono solo se il terzo non può più
            // raggiungere il secondo, anche con tutte le schede mancanti.
            status = WinnerStatus.noMajority;
            final third = valid.length >= 3 ? votes[valid[2]] : 0;
            if (valid.length >= 2 && votes[valid[1]] > third + r) {
              runoff = [valid[0], valid[1]];
            }
          }
      }

      if (!quorumReached && (closed || status != WinnerStatus.none)) {
        status = WinnerStatus.noQuorum;
        winner = null;
        runoff = null;
      }
    }

    return ScrutinyOutcome(
      totalAssigned: total,
      remaining: remaining,
      ranks: ranks,
      status: status,
      winnerIndex: winner,
      votesToWin: votesToWin,
      runoff: runoff,
    );
  }
}
