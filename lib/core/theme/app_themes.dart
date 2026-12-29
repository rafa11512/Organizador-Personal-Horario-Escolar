import 'package:flutter/material.dart';

/// Paleta de 24 colores armonicos disponibles para identificar materias.
const List<String> kSubjectColorPalette = <String>[
  '#C94A4A',
  '#D96B38',
  '#D4882A',
  '#A38A2A',
  '#6C8E3E',
  '#3E8E63',
  '#2F8F83',
  '#2D7F9D',
  '#2F6FA8',
  '#3D5A99',
  '#585B9E',
  '#6E5A9E',
  '#94558D',
  '#B05279',
  '#B85D6E',
  '#8C5E4D',
  '#4A5568',
  '#5E6B7D',
  '#6E7B6E',
  '#7A6F64',
  '#5B8C85',
  '#5E81AC',
  '#8F6A9A',
  '#B57654',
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
  ThemeOptionInfo(id: 'dark', name: 'Oscuro', previewColor: Color(0xFF18181B)),
  ThemeOptionInfo(id: 'light', name: 'Claro', previewColor: Color(0xFFD4DAE2)),
  ThemeOptionInfo(
    id: 'cyberpunk',
    name: 'Cyberpunk',
    previewColor: Color(0xFFD93870),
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
    previewColor: Color(0xFF73AEC2),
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
    bgPrimary: Color(0xFF18181B),
    bgSecondary: Color(0xFF202023),
    bgCard: Color(0xFF26262B),
    bgHover: Color(0xFF303036),
    borderColor: Color(0xFF36363D),
    borderLight: Color(0xFF45454E),
    textMain: Color(0xFFEDEDEF),
    textMuted: Color(0xFFA1A1AA),
    textDim: Color(0xFF71717A),
    accentPrimary: Color(0xFF5B84B1),
    accentHover: Color(0xFF49709B),
    accentLight: Color(0x245B84B1),
    success: Color(0xFF3D9970),
    warning: Color(0xFFD99B3C),
    danger: Color(0xFFD65A5A),
    dangerLight: Color(0x30D65A5A),
    dangerBorder: Color(0xFFE47B7B),
    sidebarBg: Color(0xFF202023),
    sidebarBorder: Color(0xFF36363D),
    sidebarText: Color(0xFFEDEDEF),
    timetableHeaderBg: Color(0xFF232328),
    timetableHeaderBorder: Color(0xFF36363D),
    timetableHeaderText: Color(0xFFEDEDEF),
    subjectCardBg: Color(0xFF2B2B31),
    subjectCardBorder: Color(0xFF3A3A42),
    settingsSurfaceBg: Color(0xFF26262B),
    settingsSurfaceBorder: Color(0xFF36363D),
    settingsSurfaceText: Color(0xFFEDEDEF),
  );

  static const AppPalette lightPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFD4DAE2),
    bgSecondary: Color(0xFFCBD2DC),
    bgCard: Color(0xFFE4E8EE),
    bgHover: Color(0xFFBAC3CF),
    borderColor: Color(0xFFB2BCC9),
    borderLight: Color(0xFF96A3B4),
    textMain: Color(0xFF1B222C),
    textMuted: Color(0xFF4B5565),
    textDim: Color(0xFF6A7585),
    accentPrimary: Color(0xFF235789),
    accentHover: Color(0xFF1B446D),
    accentLight: Color(0x22235789),
    success: Color(0xFF1F7A58),
    warning: Color(0xFFB46412),
    danger: Color(0xFFC23E3E),
    dangerLight: Color(0x2EC23E3E),
    dangerBorder: Color(0xFFD86868),
    sidebarBg: Color(0xFFC3CBD6),
    sidebarBorder: Color(0xFFB2BCC9),
    sidebarText: Color(0xFF1B222C),
    timetableHeaderBg: Color(0xFFC5D3E3),
    timetableHeaderBorder: Color(0xFFA6B9CE),
    timetableHeaderText: Color(0xFF18314F),
    subjectCardBg: Color(0xFFDAE0E8),
    subjectCardBorder: Color(0xFFB8C2CF),
    settingsSurfaceBg: Color(0xFFE4E8EE),
    settingsSurfaceBorder: Color(0xFFB2BCC9),
    settingsSurfaceText: Color(0xFF1B222C),
  );

  static const AppPalette cyberpunkPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF0D1017),
    bgSecondary: Color(0xFF141824),
    bgCard: Color(0xFF1A1F2E),
    bgHover: Color(0xFF242B3E),
    borderColor: Color(0xFF333D54),
    borderLight: Color(0xFF67E8F9),
    textMain: Color(0xFFE5ECF6),
    textMuted: Color(0xFF98A4BE),
    textDim: Color(0xFF6B7894),
    accentPrimary: Color(0xFFD93870),
    accentHover: Color(0xFFB8295B),
    accentLight: Color(0x2BD93870),
    success: Color(0xFF2FA37B),
    warning: Color(0xFFE5C158),
    danger: Color(0xFFE5486D),
    dangerLight: Color(0x33E5486D),
    dangerBorder: Color(0xFFF2728E),
    sidebarBg: Color(0xFF141824),
    sidebarBorder: Color(0xFF472E49),
    sidebarText: Color(0xFFE5ECF6),
    timetableHeaderBg: Color(0xFF141A26),
    timetableHeaderBorder: Color(0xFF2A5B6E),
    timetableHeaderText: Color(0xFF67E8F9),
    subjectCardBg: Color(0xFF1A1F2E),
    subjectCardBorder: Color(0xFF3B314A),
    settingsSurfaceBg: Color(0xFF1A1F2E),
    settingsSurfaceBorder: Color(0xFF3B314A),
    settingsSurfaceText: Color(0xFFE5ECF6),
  );

  static const AppPalette draculaPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF282A36),
    bgSecondary: Color(0xFF21222C),
    bgCard: Color(0xFF343746),
    bgHover: Color(0xFF44475A),
    borderColor: Color(0xFF56638D),
    borderLight: Color(0xFFBD93F9),
    textMain: Color(0xFFF8F8F2),
    textMuted: Color(0xFFA6B1D6),
    textDim: Color(0xFF7F8BB2),
    accentPrimary: Color(0xFFFF79C6),
    accentHover: Color(0xFFEA64B3),
    accentLight: Color(0x33FF79C6),
    success: Color(0xFF50FA7B),
    warning: Color(0xFFFFB86C),
    danger: Color(0xFFFF5555),
    dangerLight: Color(0x33FF5555),
    dangerBorder: Color(0xFFFF6E6E),
    sidebarBg: Color(0xFF21222C),
    sidebarBorder: Color(0xFF56638D),
    sidebarText: Color(0xFFF8F8F2),
    timetableHeaderBg: Color(0xFF21222C),
    timetableHeaderBorder: Color(0xFF9E7AE0),
    timetableHeaderText: Color(0xFFF8F8F2),
    subjectCardBg: Color(0xFF343746),
    subjectCardBorder: Color(0xFF56638D),
    settingsSurfaceBg: Color(0xFF343746),
    settingsSurfaceBorder: Color(0xFF56638D),
    settingsSurfaceText: Color(0xFFF8F8F2),
  );

  static const AppPalette pastelPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFFAF7F2),
    bgSecondary: Color(0xFFF5EFE6),
    bgCard: Color(0xFFFFFEFB),
    bgHover: Color(0xFFEDE4D7),
    borderColor: Color(0xFFE3DAC7),
    borderLight: Color(0xFFD1C4AA),
    textMain: Color(0xFF4A443B),
    textMuted: Color(0xFF7A7061),
    textDim: Color(0xFF9E9280),
    accentPrimary: Color(0xFFB5838D),
    accentHover: Color(0xFF9C6671),
    accentLight: Color(0x26B5838D),
    success: Color(0xFF2E8B6E),
    warning: Color(0xFFC97A2B),
    danger: Color(0xFFC94A5A),
    dangerLight: Color(0x30C94A5A),
    dangerBorder: Color(0xFFE07381),
    sidebarBg: Color(0xFFF3EDE2),
    sidebarBorder: Color(0xFFD8CDB5),
    sidebarText: Color(0xFF4A443B),
    timetableHeaderBg: Color(0xFFF3EDE2),
    timetableHeaderBorder: Color(0xFFD8CDB5),
    timetableHeaderText: Color(0xFF4A443B),
    subjectCardBg: Color(0xFFFFFEFB),
    subjectCardBorder: Color(0xFFE3DAC7),
    settingsSurfaceBg: Color(0xFFFFFEFB),
    settingsSurfaceBorder: Color(0xFFE3DAC7),
    settingsSurfaceText: Color(0xFF4A443B),
  );

  static const AppPalette nordicPalette = AppPalette(
    isDark: true,
    bgPrimary: Color(0xFF272D37),
    bgSecondary: Color(0xFF303744),
    bgCard: Color(0xFF384150),
    bgHover: Color(0xFF434E60),
    borderColor: Color(0xFF475266),
    borderLight: Color(0xFF73AEC2),
    textMain: Color(0xFFECEFF4),
    textMuted: Color(0xFFB4BFCF),
    textDim: Color(0xFF8894A8),
    accentPrimary: Color(0xFF73AEC2),
    accentHover: Color(0xFF659BB2),
    accentLight: Color(0x3373AEC2),
    success: Color(0xFFA3BE8C),
    warning: Color(0xFFEBCB8B),
    danger: Color(0xFFBF616A),
    dangerLight: Color(0x33BF616A),
    dangerBorder: Color(0xFFD08770),
    sidebarBg: Color(0xFF303744),
    sidebarBorder: Color(0xFF475266),
    sidebarText: Color(0xFFECEFF4),
    timetableHeaderBg: Color(0xFF323A48),
    timetableHeaderBorder: Color(0xFF73AEC2),
    timetableHeaderText: Color(0xFFECEFF4),
    subjectCardBg: Color(0xFF384150),
    subjectCardBorder: Color(0xFF475266),
    settingsSurfaceBg: Color(0xFF384150),
    settingsSurfaceBorder: Color(0xFF475266),
    settingsSurfaceText: Color(0xFFECEFF4),
  );

  static const AppPalette sepiaPalette = AppPalette(
    isDark: false,
    bgPrimary: Color(0xFFF4EBD9),
    bgSecondary: Color(0xFFEEE2CC),
    bgCard: Color(0xFFF7F0E2),
    bgHover: Color(0xFFD9C7AA),
    borderColor: Color(0xFFCBB694),
    borderLight: Color(0xFFBA9F77),
    textMain: Color(0xFF433422),
    textMuted: Color(0xFF6B553B),
    textDim: Color(0xFF927756),
    accentPrimary: Color(0xFF9E472A),
    accentHover: Color(0xFF82381F),
    accentLight: Color(0x269E472A),
    success: Color(0xFF28744B),
    warning: Color(0xFFB45E14),
    danger: Color(0xFFAD2E24),
    dangerLight: Color(0x30AD2E24),
    dangerBorder: Color(0xFFC85A48),
    sidebarBg: Color(0xFFEEE2CC),
    sidebarBorder: Color(0xFFCBB694),
    sidebarText: Color(0xFF433422),
    timetableHeaderBg: Color(0xFFEEE2CC),
    timetableHeaderBorder: Color(0xFFBA9F77),
    timetableHeaderText: Color(0xFF433422),
    subjectCardBg: Color(0xFFEBE0CB),
    subjectCardBorder: Color(0xFFCBB694),
    settingsSurfaceBg: Color(0xFFEBE0CB),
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

  final baseTypography = palette.isDark
      ? Typography.material2021(platform: TargetPlatform.android).white
      : Typography.material2021(platform: TargetPlatform.android).black;
  const tabularFeatures = <FontFeature>[FontFeature.tabularFigures()];
  final textTheme = baseTypography
      .apply(
        fontFamily: 'PlusJakartaSans',
        bodyColor: palette.textMain,
        displayColor: palette.textMain,
      )
      .copyWith(
        bodyLarge: baseTypography.bodyLarge?.copyWith(
          fontFamily: 'PlusJakartaSans',
          color: palette.textMain,
          fontFeatures: tabularFeatures,
        ),
        bodyMedium: baseTypography.bodyMedium?.copyWith(
          fontFamily: 'PlusJakartaSans',
          color: palette.textMain,
          fontFeatures: tabularFeatures,
        ),
        bodySmall: baseTypography.bodySmall?.copyWith(
          fontFamily: 'PlusJakartaSans',
          color: palette.textMuted,
          fontFeatures: tabularFeatures,
        ),
        labelLarge: baseTypography.labelLarge?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontFeatures: tabularFeatures,
        ),
        labelMedium: baseTypography.labelMedium?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontFeatures: tabularFeatures,
        ),
        labelSmall: baseTypography.labelSmall?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontFeatures: tabularFeatures,
        ),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'PlusJakartaSans',
    textTheme: textTheme,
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
