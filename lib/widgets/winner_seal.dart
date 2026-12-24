import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/candidate_palette.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Bollino a "biscotto" (Material 3 Expressive, `MaterialShapes`) nel colore
/// del vincitore, con la spunta e un anello del colore del testo del
/// riepilogo, così resta visibile anche sui candidati scuri (UI-012).
class WinnerSeal extends StatelessWidget {
  const WinnerSeal({super.key, required this.color, required this.ring});

  final Color color;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppDimensions.winnerSealSize,
        height: AppDimensions.winnerSealSize,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: color,
          shape: MaterialShapeBorder(
            shape: MaterialShapes.cookie12Sided,
            side: BorderSide(color: ring, width: 3),
          ),
        ),
        child: Icon(Icons.check, color: CandidatePalette.onColor(color)),
      ),
    );
  }
}
