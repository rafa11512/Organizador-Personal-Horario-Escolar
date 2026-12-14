import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Modo de almacenamiento resuelto segun la plataforma y permisos de escritura.
enum DatabaseStorageMode {
  portableExecutableDir,
  appSupportFallback,
  mobilePrivate,
}

/// Resultado de resolucion de ruta para la base de datos SQLite.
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

  File get file => File(filePath);
}

/// Resuelve la ubicacion de `horario.db` con modo portable en Windows y
/// respaldo automatico a `AppData` si la carpeta del ejecutable es de solo lectura.
class DatabasePathResolver {
  DatabasePathResolver._();

  static Future<DatabaseLocationInfo> resolve({
    String? windowsExecutableDirOverride,
    Future<Directory> Function()? appSupportDirProvider,
    bool? isWindowsOverride,
  }) async {
    final isWindows = isWindowsOverride ?? Platform.isWindows;
    final resolveAppSupportDir =
        appSupportDirProvider ?? getApplicationSupportDirectory;

    if (!isWindows) {
      final supportDir = await resolveAppSupportDir();
      await supportDir.create(recursive: true);
      return DatabaseLocationInfo(
        filePath: p.join(supportDir.path, AppConstants.dbFileName),
        mode: DatabaseStorageMode.mobilePrivate,
        usedFallback: false,
      );
    }

    final exeDirPath = windowsExecutableDirOverride ??
        File(Platform.resolvedExecutable).parent.path;
    final portableDbPath = p.join(exeDirPath, AppConstants.dbFileName);

    if (await _canWritePortableLocation(exeDirPath, portableDbPath)) {
      return DatabaseLocationInfo(
        filePath: portableDbPath,
        mode: DatabaseStorageMode.portableExecutableDir,
        usedFallback: false,
      );
    }

    final supportDir = await resolveAppSupportDir();
    final fallbackDir = Directory(
      p.join(supportDir.path, AppConstants.fallbackFolderName),
    );
    await fallbackDir.create(recursive: true);
    final fallbackPath = p.join(fallbackDir.path, AppConstants.dbFileName);

    return DatabaseLocationInfo(
      filePath: fallbackPath,
      mode: DatabaseStorageMode.appSupportFallback,
      usedFallback: true,
      noticeMessage:
          'No se pudo escribir en la carpeta del ejecutable ($exeDirPath). '
          'Tus horarios se guardaran en la carpeta del usuario: $fallbackPath.',
    );
  }

  static Future<bool> _canWritePortableLocation(
    String directoryPath,
    String dbPath,
  ) async {
    try {
      final dir = Directory(directoryPath);
      if (!await dir.exists()) return false;

      final probeFile = File(
        p.join(directoryPath, '.horario_write_test_${DateTime.now().microsecondsSinceEpoch}'),
      );
      await probeFile.writeAsString('ok', flush: true);
      await probeFile.delete();

      final existingDb = File(dbPath);
      if (await existingDb.exists()) {
        final handle = await existingDb.open(mode: FileMode.append);
        await handle.close();
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
