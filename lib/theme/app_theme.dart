import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/trend_colors.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Identità "Scheda" (UI-012): carta calda e grafite, come il verbale dello
/// scrutatore. Il colore resta ai candidati: l'interfaccia è solo carta,
/// inchiostro e un'ocra per gli esiti senza vincitore.
class AppTheme {
  /// Grafite del brand: seed dei ruoli che lo schema carta non ridefinisce.
  static const Color primarySeed = Color(0xFF33353A);

  /// Carattere di titoli e numeri (asset in `assets/fonts`, licenza OFL).
  static const String displayFont = 'Bitter';

  /// Temi del brand: usati quando il colore di sistema è spento (default) o
  /// non c'è (iOS, desktop, Android < 12), e per l'immagine social.
  static final ThemeData lightTheme = build(Brightness.light);
  static final ThemeData darkTheme = build(Brightness.dark);

  /// Costruisce il tema. Con [systemPrimary] (colore dinamico del sistema,
  /// solo se l'utente lo attiva) lo schema nasce da quel colore con la
  /// variante `tonalSpot` di Material You; senza, è lo schema carta e grafite
  /// di [brandScheme]. Carattere e forme sono gli stessi nei due casi.
  ///
  /// Con [highContrast] (testo ad alto contrasto del telefono) testo
  /// secondario e bordi si scuriscono: testo almeno 7:1, bordi 3:1 (UI
  /// Constitution, Brand; controllo UI, voce 22).
  static ThemeData build(
    Brightness brightness, {
    Color? systemPrimary,
    bool highContrast = false,
  }) {
    final base = systemPrimary == null
        ? brandScheme(brightness)
        : ColorScheme.fromSeed(
            seedColor: systemPrimary,
            brightness: brightness,
            dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
          );
    final colorScheme = highContrast ? _highContrast(base) : base;
    final textTheme = _textTheme(brightness, colorScheme);

    return ThemeData(
      useMaterial3: true,
      extensions: [TrendColors.forScheme(colorScheme)],
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,

      textTheme: textTheme,

      // App Bar - Center Aligned, Surface Color
      appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
          statusBarIconBrightness: brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
          systemNavigationBarIconBrightness: brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
        ),
        backgroundColor: colorScheme.surface,
        surfaceTintColor:
            Colors.transparent, // Avoid tint on scroll for cleaner look
        foregroundColor: colorScheme.onSurface,
        // Titoli sempre a sinistra, come nella Home (controllo UI, voce 13).
        centerTitle: false,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),

      // Card: fogli con bordo sottile e angoli più asciutti delle pillole M3.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero, // Handle margins in layout
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.large),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),

      // Dialogs - Expressive Extra Large Shape
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.medium),
          ),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.medium),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.medium),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppShapes.medium),
          ),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      // Niente iconButtonTheme: un foregroundColor globale vincerebbe anche
      // sulle varianti piene (IconButton.filled), dando un'icona grigia sul
      // primary. Il default M3 è già onSurfaceVariant per le IconButton
      // standard e onPrimary per quelle piene.

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: colorScheme.primary),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: 0, // Flat look usually preferred or low elevation
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // Sliders & Switches
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.surfaceContainerHighest,
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Schema carta e grafite. I ruoli non elencati vengono dal seed grafite.
  static ColorScheme brandScheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    );
    if (brightness == Brightness.light) {
      return base.copyWith(
        surface: const Color(0xFFF6F1E6),
        surfaceContainerLowest: const Color(0xFFFFFDF8),
        surfaceContainerLow: const Color(0xFFF1EBDD),
        surfaceContainer: const Color(0xFFECE5D6),
        surfaceContainerHigh: const Color(0xFFE6DECD),
        surfaceContainerHighest: const Color(0xFFDFD6C3),
        onSurface: const Color(0xFF23211C),
        onSurfaceVariant: const Color(0xFF59544A),
        outline: const Color(0xFF8A8272),
        outlineVariant: const Color(0xFFD3C9B4),
        primary: const Color(0xFF33353A),
        onPrimary: const Color(0xFFF6F1E6),
        primaryContainer: const Color(0xFF33353A),
        onPrimaryContainer: const Color(0xFFF6F1E6),
        secondaryContainer: const Color(0xFFDDD3BC),
        onSecondaryContainer: const Color(0xFF2E2A22),
        tertiary: const Color(0xFF6B5A2E),
        tertiaryContainer: const Color(0xFFE8D9B5),
        onTertiaryContainer: const Color(0xFF3D3216),
        inverseSurface: const Color(0xFF33353A),
        onInverseSurface: const Color(0xFFF6F1E6),
      );
    }
    return base.copyWith(
      surface: const Color(0xFF1B1A17),
      surfaceContainerLowest: const Color(0xFF151412),
      surfaceContainerLow: const Color(0xFF22211D),
      surfaceContainer: const Color(0xFF282622),
      surfaceContainerHigh: const Color(0xFF312F2A),
      surfaceContainerHighest: const Color(0xFF3B3833),
      onSurface: const Color(0xFFECE6DA),
      onSurfaceVariant: const Color(0xFFBDB5A6),
      outline: const Color(0xFF8F8778),
      outlineVariant: const Color(0xFF48443C),
      primary: const Color(0xFFECE6DA),
      onPrimary: const Color(0xFF23211C),
      primaryContainer: const Color(0xFFECE6DA),
      onPrimaryContainer: const Color(0xFF23211C),
      secondaryContainer: const Color(0xFF3A372F),
      onSecondaryContainer: const Color(0xFFE8E1D0),
      tertiary: const Color(0xFFD9C48F),
      tertiaryContainer: const Color(0xFF4A3F22),
      onTertiaryContainer: const Color(0xFFEFE0BC),
      inverseSurface: const Color(0xFFECE6DA),
      onInverseSurface: const Color(0xFF23211C),
    );
  }

  /// Testo secondario quasi come il principale, bordi netti.
  static ColorScheme _highContrast(ColorScheme s) {
    final light = s.brightness == Brightness.light;
    return s.copyWith(
      onSurfaceVariant: light
          ? const Color(0xFF3A362E)
          : const Color(0xFFDDD6C8),
      outline: light ? const Color(0xFF5E584C) : const Color(0xFFB3AB9C),
      outlineVariant: light ? const Color(0xFF7A7364) : const Color(0xFF8F8778),
    );
  }

  /// Testo M3 di sistema; titoli e numeri grandi in [displayFont].
  static TextTheme _textTheme(Brightness brightness, ColorScheme scheme) {
    final base =
        (brightness == Brightness.light
                ? Typography.material2021().black
                : Typography.material2021().white)
            .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    TextStyle? display(TextStyle? style) =>
        style?.copyWith(fontFamily: displayFont, fontWeight: FontWeight.w700);
    return base.copyWith(
      displayLarge: display(base.displayLarge),
      displayMedium: display(base.displayMedium),
      displaySmall: display(base.displaySmall),
      headlineLarge: display(base.headlineLarge),
      headlineMedium: display(base.headlineMedium),
      headlineSmall: display(base.headlineSmall),
      titleLarge: display(base.titleLarge),
    );
  }
}

/// Coppia di temi effettivi dell'app (colore di sistema o brand), esposta via
/// Provider alle schermate che forzano un tema (es. proiettore, sempre scuro).
class AppThemes {
  const AppThemes({
    required this.light,
    required this.dark,
    required this.highContrastLight,
    required this.highContrastDark,
  });

  final ThemeData light;
  final ThemeData dark;

  /// Usati da soli quando il telefono chiede l'alto contrasto.
  final ThemeData highContrastLight;
  final ThemeData highContrastDark;

  static final AppThemes brand = AppThemes(
    light: AppTheme.lightTheme,
    dark: AppTheme.darkTheme,
    highContrastLight: AppTheme.build(Brightness.light, highContrast: true),
    highContrastDark: AppTheme.build(Brightness.dark, highContrast: true),
  );

  factory AppThemes.from({Color? systemPrimary}) => systemPrimary == null
      ? brand
      : AppThemes(
          light: AppTheme.build(Brightness.light, systemPrimary: systemPrimary),
          dark: AppTheme.build(Brightness.dark, systemPrimary: systemPrimary),
          highContrastLight: AppTheme.build(
            Brightness.light,
            systemPrimary: systemPrimary,
            highContrast: true,
          ),
          highContrastDark: AppTheme.build(
            Brightness.dark,
            systemPrimary: systemPrimary,
            highContrast: true,
          ),
        );
}
