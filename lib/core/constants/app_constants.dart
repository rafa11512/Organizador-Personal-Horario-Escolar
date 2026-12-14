/// Constantes globales de configuracion y dominio de la aplicacion.
class AppConstants {
  AppConstants._();

  static const String dbFileName = 'horario.db';
  static const String fallbackFolderName = 'HorarioEscolar';
  static const String initialSeedAssetPath = 'assets/initial_data.json';

  /// Version actual del formato de respaldo JSON exportado por v2.
  static const int backupFormatVersion = 1;

  static const List<String> allDays = <String>[
    'Lun',
    'Mar',
    'Mie',
    'Jue',
    'Vie',
    'Sab',
    'Dom',
  ];

  static const List<String> defaultActiveDays = <String>[
    'Lun',
    'Mar',
    'Mie',
    'Jue',
    'Vie',
  ];

  static const int defaultStartHour = 7;
  static const int defaultEndHour = 20;
  static const String defaultTheme = 'dark';
  static const String defaultGridStyle = 'glass';
  static const String defaultTerm = 'Semestre Actual';

  static const List<String> supportedThemes = <String>[
    'dark',
    'light',
    'cyberpunk',
    'dracula',
    'pastel',
    'nordic',
    'sepia',
  ];

  static const List<String> supportedGridStyles = <String>[
    'default',
    'glass',
    'rounded',
    'dots',
  ];
}
