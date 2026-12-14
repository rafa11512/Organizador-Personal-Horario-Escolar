import 'package:flutter/material.dart';

/// Paleta de 30 colores disponibles para identificar materias.
const List<String> kSubjectColorPalette = <String>[
  '#ef4444',
  '#f97316',
  '#f59e0b',
  '#84cc16',
  '#22c55e',
  '#10b981',
  '#14b8a6',
  '#06b6d4',
  '#0ea5e9',
  '#3b82f6',
  '#6366f1',
  '#8b5cf6',
  '#a855f7',
  '#d946ef',
  '#ec4899',
  '#f43f5e',
  '#1f2937',
  '#4b5563',
  '#71717a',
  '#4c1d95',
  '#8b0000',
  '#006400',
  '#00008b',
  '#ff1493',
  '#ff8c00',
  '#00ced1',
  '#ff00ff',
  '#2f4f4f',
  '#808000',
  '#4682b4',
];

/// Metadatos de los 7 temas completos disponibles en Configuracion.
class ThemeOptionInfo {
  const ThemeOptionInfo({
    required this.id,
    required this.name,
    required this.previewColor,
  });

  final String id;
  final String name;
  final Color previewColor;
}

const List<ThemeOptionInfo> kThemeOptions = <ThemeOptionInfo>[
  ThemeOptionInfo(id: 'dark', name: 'Oscuro', previewColor: Color(0xFF121212)),
  ThemeOptionInfo(id: 'light', name: 'Claro', previewColor: Color(0xFFF1F5F9)),
  ThemeOptionInfo(
    id: 'cyberpunk',
    name: 'Cyberpunk',
    previewColor: Color(0xFFFF0055),
  ),
  ThemeOptionInfo(
    id: 'dracula',
    name: 'Dracula',
    previewColor: Color(0xFFBD93F9),
  ),
  ThemeOptionInfo(
    id: 'pastel',
    name: 'Pastel',
    previewColor: Color(0xFFB5838D),
  ),
  ThemeOptionInfo(
    id: 'nordic',
    name: 'Nordic',
    previewColor: Color(0xFF88C0D0),
  ),
  ThemeOptionInfo(
    id: 'sepia',
    name: 'Retro Sepia',
    previewColor: Color(0xFF9E472A),
  ),
];

/// Metadatos de los 4 estilos de cuadricula disponibles.
class GridStyleOptionInfo {
  const GridStyleOptionInfo({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

const List<GridStyleOptionInfo> kGridStyleOptions = <GridStyleOptionInfo>[
  GridStyleOptionInfo(
    id: 'default',
    name: 'Estandar',
    description: 'Lineas limpias e interfaz solida',
  ),
  GridStyleOptionInfo(
    id: 'glass',
    name: 'Glassmorphism',
    description: 'Efecto cristal traslucido y sombras',
  ),
  GridStyleOptionInfo(
    id: 'rounded',
    name: 'Redondeado',
    description: 'Bordes suaves y tarjetas flotantes',
  ),
  GridStyleOptionInfo(
    id: 'dots',
    name: 'Puntos Minimalistas',
    description: 'Fondo de cuadricula de puntos',
  ),
];

/// Tokens semanticos de color fieles a las paletas personalizadas del proyecto.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgCard,
    required this.bgHover,
    required this.borderColor,
    required this.borderLight,
    required this.textMain,
    required this.textMuted,
    required this.textDim,
    required this.accentPrimary,
    required this.accentHover,
    required this.accentLight,
    required this.success,
    required this.warning,
    required this.danger,
    required this.dangerLight,
    required this.dangerBorder,
    required this.sidebarBg,
    required this.sidebarBorder,
    required this.sidebarText,
    required this.timetableHeaderBg,
    required this.timetableHeaderBorder,
    required this.timetableHeaderText,
    required this.subjectCardBg,
    required this.subjectCardBorder,
    required this.settingsSurfaceBg,
    required this.settingsSurfaceBorder,
    required this.settingsSurfaceText,
  });

  final bool isDark;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgCard;
  final Color bgHover;
  final Color borderColor;
  final Color borderLight;
  final Color textMain;
  final Color textMuted;
  final Color textDim;
  final Color accentPrimary;
  final Color accentHover;
  final Color accentLight;
  final Color success;
  final Color warning;
  final Color danger;
  final Color dangerLight;
  final Color dangerBorder;
  final Color sidebarBg;
  final Color sidebarBorder;
  final Color sidebarText;
  final Color timetableHeaderBg;
  final Color timetableHeaderBorder;
  final Color timetableHeaderText;
  final Color subjectCardBg;
  final Color subjectCardBorder;
  final Color settingsSurfaceBg;
  final Color settingsSurfaceBorder;
  final Color settingsSurfaceText;

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? darkPalette;
  }

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? bgPrimary,
    Color? bgSecondary,
    Color? bgCard,
    Color? bgHover,
    Color? borderColor,
    Color? borderLight,
    Color? textMain,
    Color? textMuted,
    Color? textDim,
    Color? accentPrimary,
    Color? accentHover,
    Color? accentLight,
    Color? success,
    Color? warning,
    Color? danger,
    Color? dangerLight,
    Color? dangerBorder,
    Color? sidebarBg,
    Color? sidebarBorder,
    Color? sidebarText,
    Color? timetableHeaderBg,
    Color? timetableHeaderBorder,
    Color? timetableHeaderText,
    Color? subjectCardBg,
    Color? subjectCardBorder,
    Color? settingsSurfaceBg,
    Color? settingsSurfaceBorder,
    Color? settingsSurfaceText,
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      bgCard: bgCard ?? this.bgCard,
      bgHover: bgHover ?? this.bgHover,
      borderColor: borderColor ?? this.borderColor,
      borderLight: borderLight ?? this.borderLight,
      textMain: textMain ?? this.textMain,
      textMuted: textMuted ?? this.textMuted,
      textDim: textDim ?? this.textDim,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentHover: accentHover ?? this.accentHover,
      accentLight: accentLight ?? this.accentLight,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      dangerLight: dangerLight ?? this.dangerLight,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      sidebarBg: sidebarBg ?? this.sidebarBg,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      sidebarText: sidebarText ?? this.sidebarText,
      timetableHeaderBg: timetableHeaderBg ?? this.timetableHeaderBg,
      timetableHeaderBorder:
          timetableHeaderBorder ?? this.timetableHeaderBorder,
      timetableHeaderText: timetableHeaderText ?? this.timetableHeaderText,
      subjectCardBg: subjectCardBg ?? this.subjectCardBg,
      subjectCardBorder: subjectCardBorder ?? this.subjectCardBorder,
      settingsSurfaceBg: settingsSurfaceBg ?? this.settingsSurfaceBg,
      settingsSurfaceBorder:
          settingsSurfaceBorder ?? this.settingsSurfaceBorder,
      settingsSurfaceText: settingsSurfaceText ?? this.settingsSurfaceText,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgHover: Color.lerp(bgHover, other.bgHover, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      borderLight: Color.lerp(borderLight, other.borderLight, t)!,
      textMain: Color.lerp(textMain, other.textMain, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDim: Color.lerp(textDim, other.textDim, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentLight: Color.lerp(accentLight, other.accentLight, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerLight: Color.lerp(dangerLight, other.dangerLight, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      sidebarBorder: Color.lerp(sidebarBorder, other.sidebarBorder, t)!,
      sidebarText: Color.lerp(sidebarText, other.sidebarText, t)!,
      timetableHeaderBg:
          Color.lerp(timetableHeaderBg, other.timetableHeaderBg, t)!,
      timetableHeaderBorder:
          Color.lerp(timetableHeaderBorder, other.timetableHeaderBorder, t)!,
      timetableHeaderText:
          Color.lerp(timetableHeaderText, other.timetableHeaderText, t)!,
      subjectCardBg: Color.lerp(subjectCardBg, other.subjectCardBg, t)!,
      subjectCardBorder:
          Color.lerp(subjectCardBorder, other.subjectCardBorder, t)!,
      settingsSurfaceBg:
          Color.lerp(settingsSurfaceBg, other.settingsSurfaceBg, t)!,
      settingsSurfaceBorder:
          Color.lerp(settingsSurfaceBorder, other.settingsSurfaceBorder, t)!,
      settingsSurfaceText:
          Color.lerp(settingsSurfaceText, other.settingsSurfaceText, t)!,
    );
  }

  static const AppPalette darkPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF121212),
    bgSecondary: Color(0xFF1E1E1E),
    bgCard: Color(0xFF1E1E1E),
    bgHover: Color(0xFF2C2C2C),
    borderColor: Color(0xFF2C2C2C),
    borderLight: Color(0xFF3A3A3A),
    textMain: Color(0xFFE0E0E0),
    textMuted: Color(0xFFA0A0A0),
    textDim: Color(0xFF757575),
    accentPrimary: Color(0xFF3B82F6),
    accentHover: Color(0xFF2563EB),
    accentLight: Color(0x263B82F6),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    dangerLight: Color(0x33EF4444),
    dangerBorder: Color(0xFFF87171),
    sidebarBg: Color(0xFF1E1E1E),
    sidebarBorder: Color(0xFF2C2C2C),
    sidebarText: Color(0xFFE0E0E0),
    timetableHeaderBg: Color(0xFF1E1E1E),
    timetableHeaderBorder: Color(0xFF3A3A3A),
    timetableHeaderText: Color(0xFFE0E0E0),
    subjectCardBg: Color(0xFF1E1E1E),
    subjectCardBorder: Color(0xFF2C2C2C),
    settingsSurfaceBg: Color(0xFF1E1E1E),
    settingsSurfaceBorder: Color(0xFF2C2C2C),
    settingsSurfaceText: Color(0xFFE0E0E0),
  );

  static const AppPalette lightPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFF1F5F9),
    bgSecondary: Color(0xFFE2E8F0),
    bgCard: Color(0xFFF8FAFC),
    bgHover: Color(0xFFCBD5E1),
    borderColor: Color(0xFFCBD5E1),
    borderLight: Color(0xFF94A3B8),
    textMain: Color(0xFF1E293B),
    textMuted: Color(0xFF475569),
    textDim: Color(0xFF64748B),
    accentPrimary: Color(0xFF0EA5E9),
    accentHover: Color(0xFF0284C7),
    accentLight: Color(0x260EA5E9),
    success: Color(0xFF10B981),
    warning: Color(0xFFD97706),
    danger: Color(0xFFEF4444),
    dangerLight: Color(0x33EF4444),
    dangerBorder: Color(0xFFF87171),
    sidebarBg: Color(0xFFCBD5E1),
    sidebarBorder: Color(0xFF94A3B8),
    sidebarText: Color(0xFF1E293B),
    timetableHeaderBg: Color(0xFFE0F2FE),
    timetableHeaderBorder: Color(0xFFBAE6FD),
    timetableHeaderText: Color(0xFF0C4A6E),
    subjectCardBg: Color(0xFFE2E8F0),
    subjectCardBorder: Color(0xFFCBD5E1),
    settingsSurfaceBg: Color(0xFFE2E8F0),
    settingsSurfaceBorder: Color(0xFF94A3B8),
    settingsSurfaceText: Color(0xFF0F172A),
  );

  static const AppPalette cyberpunkPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF09090E),
    bgSecondary: Color(0xFF12131C),
    bgCard: Color(0xFF161824),
    bgHover: Color(0xFF26293D),
    borderColor: Color(0xFFFF0055),
    borderLight: Color(0xFF00F0FF),
    textMain: Color(0xFF00F0FF),
    textMuted: Color(0xFFFF0055),
    textDim: Color(0xFFFEFE54),
    accentPrimary: Color(0xFFFF0055),
    accentHover: Color(0xFFD60047),
    accentLight: Color(0x33FF0055),
    success: Color(0xFF10B981),
    warning: Color(0xFFFEFE54),
    danger: Color(0xFFFF3366),
    dangerLight: Color(0x33FF3366),
    dangerBorder: Color(0xFFFF6688),
    sidebarBg: Color(0xFF12131C),
    sidebarBorder: Color(0xFFFF0055),
    sidebarText: Color(0xFF00F0FF),
    timetableHeaderBg: Color(0xFF12131C),
    timetableHeaderBorder: Color(0xFF00F0FF),
    timetableHeaderText: Color(0xFF00F0FF),
    subjectCardBg: Color(0xFF161824),
    subjectCardBorder: Color(0xFFFF0055),
    settingsSurfaceBg: Color(0xFF161824),
    settingsSurfaceBorder: Color(0xFFFF0055),
    settingsSurfaceText: Color(0xFF00F0FF),
  );

  static const AppPalette draculaPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF282A36),
    bgSecondary: Color(0xFF21222C),
    bgCard: Color(0xFF343746),
    bgHover: Color(0xFF44475A),
    borderColor: Color(0xFF6272A4),
    borderLight: Color(0xFFBD93F9),
    textMain: Color(0xFFF8F8F2),
    textMuted: Color(0xFFBD93F9),
    textDim: Color(0xFF8BE9FD),
    accentPrimary: Color(0xFFFF79C6),
    accentHover: Color(0xFFFF92D0),
    accentLight: Color(0x33FF79C6),
    success: Color(0xFF50FA7B),
    warning: Color(0xFFFFB86C),
    danger: Color(0xFFFF5555),
    dangerLight: Color(0x33FF5555),
    dangerBorder: Color(0xFFFF6E6E),
    sidebarBg: Color(0xFF21222C),
    sidebarBorder: Color(0xFF6272A4),
    sidebarText: Color(0xFFF8F8F2),
    timetableHeaderBg: Color(0xFF21222C),
    timetableHeaderBorder: Color(0xFFBD93F9),
    timetableHeaderText: Color(0xFFF8F8F2),
    subjectCardBg: Color(0xFF343746),
    subjectCardBorder: Color(0xFF6272A4),
    settingsSurfaceBg: Color(0xFF343746),
    settingsSurfaceBorder: Color(0xFF6272A4),
    settingsSurfaceText: Color(0xFFF8F8F2),
  );

  static const AppPalette pastelPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFFAF7F2),
    bgSecondary: Color(0xFFFFFEFB),
    bgCard: Color(0xFFFFFFFF),
    bgHover: Color(0xFFF3EDE2),
    borderColor: Color(0xFFE6DECB),
    borderLight: Color(0xFFD8CDB5),
    textMain: Color(0xFF4A443B),
    textMuted: Color(0xFF7C7263),
    textDim: Color(0xFFA39785),
    accentPrimary: Color(0xFFB5838D),
    accentHover: Color(0xFF9C6671),
    accentLight: Color(0x26B5838D),
    success: Color(0xFF10B981),
    warning: Color(0xFFD97706),
    danger: Color(0xFFE11D48),
    dangerLight: Color(0x33E11D48),
    dangerBorder: Color(0xFFFB7185),
    sidebarBg: Color(0xFFF3EDE2),
    sidebarBorder: Color(0xFFD8CDB5),
    sidebarText: Color(0xFF4A443B),
    timetableHeaderBg: Color(0xFFF3EDE2),
    timetableHeaderBorder: Color(0xFFD8CDB5),
    timetableHeaderText: Color(0xFF4A443B),
    subjectCardBg: Color(0xFFFFFFFF),
    subjectCardBorder: Color(0xFFE6DECB),
    settingsSurfaceBg: Color(0xFFFFFEFB),
    settingsSurfaceBorder: Color(0xFFE6DECB),
    settingsSurfaceText: Color(0xFF4A443B),
  );

  static const AppPalette nordicPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF2E3440),
    bgSecondary: Color(0xFF3B4252),
    bgCard: Color(0xFF434C5E),
    bgHover: Color(0xFF4C566A),
    borderColor: Color(0xFF4C566A),
    borderLight: Color(0xFF88C0D0),
    textMain: Color(0xFFECEFF4),
    textMuted: Color(0xFFE5E9F0),
    textDim: Color(0xFFD8DEE9),
    accentPrimary: Color(0xFF88C0D0),
    accentHover: Color(0xFF81A1C1),
    accentLight: Color(0x3388C0D0),
    success: Color(0xFFA3BE8C),
    warning: Color(0xFFEBCB8B),
    danger: Color(0xFFBF616A),
    dangerLight: Color(0x33BF616A),
    dangerBorder: Color(0xFFD08770),
    sidebarBg: Color(0xFF3B4252),
    sidebarBorder: Color(0xFF4C566A),
    sidebarText: Color(0xFFECEFF4),
    timetableHeaderBg: Color(0xFF3B4252),
    timetableHeaderBorder: Color(0xFF88C0D0),
    timetableHeaderText: Color(0xFFECEFF4),
    subjectCardBg: Color(0xFF434C5E),
    subjectCardBorder: Color(0xFF4C566A),
    settingsSurfaceBg: Color(0xFF434C5E),
    settingsSurfaceBorder: Color(0xFF4C566A),
    settingsSurfaceText: Color(0xFFECEFF4),
  );

  static const AppPalette sepiaPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFF4EBD9),
    bgSecondary: Color(0xFFEEE2CC),
    bgCard: Color(0xFFE5D7BE),
    bgHover: Color(0xFFD9C7AA),
    borderColor: Color(0xFFCBB694),
    borderLight: Color(0xFFBA9F77),
    textMain: Color(0xFF433422),
    textMuted: Color(0xFF6B553B),
    textDim: Color(0xFF927756),
    accentPrimary: Color(0xFF9E472A),
    accentHover: Color(0xFF82381F),
    accentLight: Color(0x269E472A),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    danger: Color(0xFFB91C1C),
    dangerLight: Color(0x33B91C1C),
    dangerBorder: Color(0xFFEF4444),
    sidebarBg: Color(0xFFEEE2CC),
    sidebarBorder: Color(0xFFCBB694),
    sidebarText: Color(0xFF433422),
    timetableHeaderBg: Color(0xFFEEE2CC),
    timetableHeaderBorder: Color(0xFFBA9F77),
    timetableHeaderText: Color(0xFF433422),
    subjectCardBg: Color(0xFFE5D7BE),
    subjectCardBorder: Color(0xFFCBB694),
    settingsSurfaceBg: Color(0xFFE5D7BE),
    settingsSurfaceBorder: Color(0xFFCBB694),
    settingsSurfaceText: Color(0xFF433422),
  );

  static AppPalette resolve(String themeId) {
    switch (themeId) {
      case 'light':
        return lightPalette;
      case 'cyberpunk':
        return cyberpunkPalette;
      case 'dracula':
        return draculaPalette;
      case 'pastel':
        return pastelPalette;
      case 'nordic':
        return nordicPalette;
      case 'sepia':
        return sepiaPalette;
      case 'dark':
      default:
        return darkPalette;
    }
  }
}

/// Construye el [ThemeData] Material 3 para un tema dado.
ThemeData buildAppThemeData(String themeId) {
  final palette = AppPalette.resolve(themeId);
  final brightness = palette.isDark ? Brightness.dark : Brightness.light;
  final onAccent = contrastForegroundFor(palette.accentPrimary);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.accentPrimary,
    onPrimary: onAccent,
    primaryContainer: palette.accentLight,
    onPrimaryContainer: palette.textMain,
    secondary: palette.accentHover,
    onSecondary: onAccent,
    secondaryContainer: palette.bgSecondary,
    onSecondaryContainer: palette.textMain,
    surface: palette.bgCard,
    onSurface: palette.textMain,
    onSurfaceVariant: palette.textMuted,
    error: palette.danger,
    onError: Colors.white,
    outline: palette.borderColor,
    outlineVariant: palette.borderLight,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.bgPrimary,
    dividerColor: palette.borderColor,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.sidebarBg,
      foregroundColor: palette.sidebarText,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: palette.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.borderColor),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.bgCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.borderColor),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.bgSecondary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.accentPrimary, width: 1.5),
      ),
      labelStyle: TextStyle(color: palette.textMuted),
      hintStyle: TextStyle(color: palette.textDim),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.sidebarBg,
      indicatorColor: palette.accentLight,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? palette.accentPrimary : palette.sidebarText,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? palette.accentPrimary : palette.sidebarText,
        );
      }),
    ),
    extensions: <ThemeExtension<dynamic>>[palette],
  );
}

/// Convierte un color hexadecimal `#RRGGBB` o `#RGB` a [Color].
Color parseHexColor(
  String hexColor, {
  Color fallback = const Color(0xFF0EA5E9),
}) {
  var cleaned = hexColor.trim().replaceAll('#', '');
  if (cleaned.length == 3) {
    cleaned = cleaned.split('').map((c) => '$c$c').join();
  }
  if (cleaned.length == 6) {
    cleaned = 'FF$cleaned';
  }
  if (cleaned.length != 8) return fallback;
  final parsed = int.tryParse(cleaned, radix: 16);
  return parsed != null ? Color(parsed) : fallback;
}

/// Calcula blanco o negro segun luminancia YIQ para mantener contraste legible.
Color contrastForegroundFor(Color background) {
  final r = (background.r * 255.0).round();
  final g = (background.g * 255.0).round();
  final b = (background.b * 255.0).round();
  final yiq = ((r * 299) + (g * 587) + (b * 114)) / 1000.0;
  return yiq >= 128 ? const Color(0xFF0F172A) : Colors.white;
}
