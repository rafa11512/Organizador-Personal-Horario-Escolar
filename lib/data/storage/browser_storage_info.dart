import 'package:flutter/foundation.dart';

/// Modos de persistencia disponibles en la version Web.
enum DatabaseStorageMode {
  browserLocalStorage,
  memoryFallback,
}

/// Informacion descriptiva sobre el almacenamiento activo en el navegador.
@immutable
class DatabaseLocationInfo {
  const DatabaseLocationInfo({
    required this.filePath,
    required this.mode,
    required this.usedFallback,
    this.noticeMessage,
  });

  final String filePath;
  final DatabaseStorageMode mode;
  final bool usedFallback;
  final String? noticeMessage;
}
