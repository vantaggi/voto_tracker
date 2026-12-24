import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:voto_tracker/models/candidate.dart';
import 'package:voto_tracker/utils/app_constants.dart';

class ConfigurationService {
  /// Fa scegliere un file e ne legge i candidati. `null` se l'utente annulla.
  /// Lancia [FormatException] se il file non è una configurazione valida
  /// (prima l'errore veniva ingoiato e non succedeva niente, BUG-022).
  static Future<List<Candidate>?> importConfiguration() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null) return null;
    // readAsBytes funziona anche con gli URI content:// di Android, dove
    // `path` può essere null.
    return decode(utf8.decode(await picked.readAsBytes()));
  }

  /// Candidati di un file di configurazione. Richiede da
  /// [AppStrings.minParticipants] a [AppStrings.maxParticipants] candidati
  /// reali, altrimenti lancia [FormatException].
  static List<Candidate> decode(String content) {
    final List<Candidate> candidates;
    try {
      candidates = [
        for (final e in jsonDecode(content) as List)
          _technicalByName(Candidate.fromJson(Map<String, dynamic>.from(e))),
      ];
    } catch (e) {
      throw FormatException('configurazione illeggibile: $e');
    }
    final real = candidates.where((c) => !c.isTechnical).length;
    if (real < AppStrings.minParticipants ||
        real > AppStrings.maxParticipants) {
      throw FormatException('candidati reali: $real');
    }
    return candidates;
  }

  /// I file esportati fino alla 2.0 salvavano bianche e nulle come candidati
  /// normali: si riconoscono dal nome storico.
  static Candidate _technicalByName(Candidate c) {
    if (c.type == CandidateType.normal) {
      if (c.name == AppStrings.blankVotes) c.type = CandidateType.blank;
      if (c.name == AppStrings.nullVotes) c.type = CandidateType.spoiled;
    }
    return c;
  }

  static Future<void> exportConfiguration(List<Candidate> candidates) async {
    try {
      // Create a clean list with 0 votes for configuration template
      final configList = candidates.map((c) {
        return Candidate(
          name: c.name,
          votes: 0,
          color: c.color,
          // Senza il tipo, bianche e nulle tornavano come candidati.
          type: c.type,
          previousPercentage: c.previousPercentage,
        );
      }).toList();

      String jsonString = jsonEncode(
        configList.map((e) => e.toJson()).toList(),
      );

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/voto_tracker_config.json');
      await file.writeAsString(jsonString);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Voto Tracker Configuration',
        ),
      );
    } catch (e) {
      debugPrint("Error exporting configuration: $e");
    }
  }
}
