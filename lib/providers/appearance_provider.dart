import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/services/app_haptics.dart';

/// Preferenze di aspetto. `useSystemColors`: usa il colore dinamico del
/// sistema (Material You su Android 12+) quando disponibile al posto dello
/// schema carta e grafite del brand. Spento di default (UI-012): acceso,
/// copre l'identità dell'app con i colori dello sfondo. Persistito su
/// `shared_preferences`.
class AppearanceProvider extends ChangeNotifier {
  static const String _key = 'use_system_colors';
  static const String _themeKey = 'theme_mode';
  static const String _hapticsKey = 'haptics';

  bool _useSystemColors = false;
  bool get useSystemColors => _useSystemColors;

  /// Tema: Automatico (quello del telefono, anche se cambia ad app aperta),
  /// Chiaro o Scuro. Automatico finché la persona non sceglie (UI
  /// Constitution, regola del 30/12; controllo UI, voce 7).
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  /// Vibrazione sul + e a scrutinio completo; si può spegnere (voce 17).
  bool get haptics => AppHaptics.enabled;

  AppearanceProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getBool(_key);
    final theme = ThemeMode.values
        .where((m) => m.name == prefs.getString(_themeKey))
        .firstOrNull;
    final haptics = prefs.getBool(_hapticsKey);
    var changed = false;
    if (stored != null && stored != _useSystemColors) {
      _useSystemColors = stored;
      changed = true;
    }
    if (theme != null && theme != _themeMode) {
      _themeMode = theme;
      changed = true;
    }
    if (haptics != null && haptics != AppHaptics.enabled) {
      AppHaptics.enabled = haptics;
      changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, value.name);
  }

  Future<void> setHaptics(bool value) async {
    if (AppHaptics.enabled == value) return;
    AppHaptics.enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, value);
  }

  Future<void> setUseSystemColors(bool value) async {
    if (_useSystemColors == value) return;
    _useSystemColors = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}
