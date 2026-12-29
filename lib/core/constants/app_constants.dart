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
  static const String defaultGridStyle = 'default';
  static const String defaultTerm = 'Semestre Actual';

  /// Escala base calibrada: 100% mostrado equivale a 90% del factor previo.
  static const double defaultScheduleZoom = 1.0;
  static const double minScheduleZoom = 0.6;
  static const double maxScheduleZoom = 1.8;
  static const double scheduleZoomVisualBaseline = 0.90;

  /// Tamano base de tipografia para la vista principal (Normal = 14).
  static const int defaultFontSize = 14;
  static const int minFontSize = 11;
  static const int maxFontSize = 18;
  static const List<int> fontSizeOptions = <int>[11, 12, 13, 14, 15, 16, 17, 18];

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
