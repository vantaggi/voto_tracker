import 'dart:convert';

import 'package:voto_tracker/domain/scrutiny_engine.dart';
import 'package:voto_tracker/l10n/app_localizations.dart';
import 'package:voto_tracker/l10n/export_format.dart';
import 'package:voto_tracker/l10n/l10n_ext.dart';
import 'package:voto_tracker/services/results_snapshot.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';

/// Messaggio per la schermata TV su Chromecast (FEAT-013, passo C1).
///
/// La pagina TV non calcola niente: riceve righe già ordinate, testi già
/// tradotti, larghezze da 0 a 1 e colori, e li disegna. Ogni messaggio è lo
/// stato intero (idempotente), con versione dello schema, id dello scrutinio
/// e numero progressivo, così la TV scarta i messaggi arrivati fuori ordine.
/// Schema e regole: `specs/chromecast.md`.
class CastView {
  CastView._(this.json);

  /// Versione dello schema: la pagina TV mostra "aggiorna l'app" se non la
  /// conosce.
  static const int schemaVersion = 1;

  /// Canale Cast dei messaggi.
  static const String namespace = 'urn:x-cast:com.cioti.voto_tracker';

  /// Punti massimi della storia: oltre si ricampiona (primo e ultimo sempre).
  static const int maxHistoryPoints = 120;

  /// Tetto di un messaggio in byte UTF-8, sotto il limite di 64 KB dei
  /// messaggi Cast con ampio margine.
  static const int maxBytes = 48 * 1024;

  /// Caratteri massimi di un nome sulla TV: oltre si tronca con "…".
  static const int maxNameLength = 60;

  final Map<String, Object?> json;

  String encode() => jsonEncode(json);

  int get byteLength => utf8.encode(encode()).length;

  factory CastView.fromSnapshot(
    ResultsSnapshot s,
    AppLocalizations l10n,
    ExportFormat format, {
    required String scrutinyId,
    required int seq,
  }) {
    final candidates = s.candidates.toList();
    final technical = s.technical.toList();
    final total = s.totalVoters <= 0 ? 1 : s.totalVoters;

    Map<String, Object?> row(ResultRow r) => {
      'n': _clip(r.name),
      'v': r.votes,
      'p': format.percent(r.percent),
      'w': _fraction(r.percent / 100),
      'c': _hex(CandidatePalette.display(r.color).toARGB32()),
      if (r.rank != null) 'r': r.rank,
    };

    return CastView._({
      'v': schemaVersion,
      'id': scrutinyId,
      'seq': seq,
      'at': format.shortDateTime(s.at).split(' · ').last,
      'title': _clip(s.title, 120),
      'count': l10n.homeSubtitle(s.counted, s.totalVoters),
      'rest': s.remaining > 0
          ? l10n.summaryRemaining(s.remaining)
          : l10n.summaryCompleted,
      'outcome': _outcome(s, l10n),
      'labels': {
        'ranking': l10n.castRanking,
        'trend': l10n.chartTrend,
        'axis': l10n.chartBallotsAxis,
      },
      'rows': [for (final r in candidates) row(r)],
      'tech': [for (final r in technical) row(r)],
      'stack': [
        for (final r in [...candidates, ...technical])
          {
            'w': _fraction(r.votes / total),
            'c': _hex(CandidatePalette.display(r.color).toARGB32()),
          },
      ],
      'hist': _history(s.history, [for (final r in candidates) r.index]),
    });
  }

  /// Esito: `k` è il tipo (win, math, tie, lead_tie, need, end, none) per lo
  /// stile, `t` il testo già tradotto.
  static Map<String, Object?> _outcome(ResultsSnapshot s, AppLocalizations l) {
    switch (s.status) {
      case WinnerStatus.elected:
        return {'k': 'win', 't': '${l.winnerElected}: ${s.winnerName ?? ''}'};
      case WinnerStatus.mathematical:
        return {
          'k': 'math',
          't': '${l.winnerMathematical}: ${s.winnerName ?? ''}',
        };
      case WinnerStatus.noMajority:
        final runoff = s.runoffDetail(l);
        final head = localizedOutcomeHeadline(l, s.status, s.winnerName);
        return {'k': 'end', 't': runoff == null ? head : '$head: $runoff'};
      case WinnerStatus.tie:
      case WinnerStatus.noQuorum:
        return {
          'k': 'end',
          't': localizedOutcomeHeadline(l, s.status, s.winnerName),
        };
      case WinnerStatus.none:
        if (s.leaderTied) return {'k': 'lead_tie', 't': l.summaryLeadingTie};
        final need = s.votesToWin;
        if (need != null && need > 0 && s.counted > 0) {
          return {'k': 'need', 't': l.votesToWin(need)};
        }
        return {'k': 'none', 't': ''};
    }
  }

  /// Storia dei soli candidati reali, nell'ordine della classifica, con al
  /// massimo [maxHistoryPoints] punti.
  static List<List<int>> _history(List<List<int>> h, List<int> columns) {
    if (h.isEmpty) return const [];
    final picked = <int>[];
    if (h.length <= maxHistoryPoints) {
      for (var k = 0; k < h.length; k++) {
        picked.add(k);
      }
    } else {
      final step = (h.length - 1) / (maxHistoryPoints - 1);
      for (var j = 0; j < maxHistoryPoints; j++) {
        picked.add((j * step).round());
      }
      picked[picked.length - 1] = h.length - 1;
    }
    return [
      for (final k in picked)
        [for (final i in columns) i < h[k].length ? h[k][i] : 0],
    ];
  }

  static double _fraction(double x) {
    if (x.isNaN || x <= 0) return 0;
    if (x >= 1) return 1;
    return (x * 10000).roundToDouble() / 10000;
  }

  static String _clip(String s, [int max = maxNameLength]) {
    final runes = s.runes.toList();
    if (runes.length <= max) return s;
    return '${String.fromCharCodes(runes.take(max - 1))}…';
  }

  static String _hex(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
