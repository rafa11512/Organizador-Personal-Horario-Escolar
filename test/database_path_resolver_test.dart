import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:path/path.dart' as p;

void main() {
  group('DatabasePathResolver', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('horario_path_test_');
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('en Windows usa carpeta del ejecutable cuando tiene permiso de escritura', () async {
      final exeDir = Directory(p.join(tempRoot.path, 'portable'))..createSync();
      final supportDir = Directory(p.join(tempRoot.path, 'appdata'))
        ..createSync();

      final result = await DatabasePathResolver.resolve(
        isWindowsOverride: true,
        windowsExecutableDirOverride: exeDir.path,
        appSupportDirProvider: () async => supportDir,
      );

      expect(result.mode, DatabaseStorageMode.portableExecutableDir);
      expect(result.usedFallback, isFalse);
      expect(result.noticeMessage, isNull);
      expect(result.filePath, p.join(exeDir.path, AppConstants.dbFileName));
    });

    test('en Windows hace fallback a AppData si la carpeta portable no existe o no es escribible', () async {
      final missingExeDir = p.join(tempRoot.path, 'no_existe_protegido');
      final supportDir = Directory(p.join(tempRoot.path, 'appdata'))
        ..createSync();

      final result = await DatabasePathResolver.resolve(
        isWindowsOverride: true,
        windowsExecutableDirOverride: missingExeDir,
        appSupportDirProvider: () async => supportDir,
      );

      expect(result.mode, DatabaseStorageMode.appSupportFallback);
      expect(result.usedFallback, isTrue);
      expect(result.noticeMessage, isNotNull);
      expect(
        result.filePath,
        p.join(
          supportDir.path,
          AppConstants.fallbackFolderName,
          AppConstants.dbFileName,
        ),
      );
    });

    test('fuera de Windows usa directorio privado movil', () async {
      final supportDir = Directory(p.join(tempRoot.path, 'android_support'))
        ..createSync();

      final result = await DatabasePathResolver.resolve(
        isWindowsOverride: false,
        appSupportDirProvider: () async => supportDir,
      );

      expect(result.mode, DatabaseStorageMode.mobilePrivate);
      expect(result.usedFallback, isFalse);
      expect(result.noticeMessage, isNull);
      expect(result.filePath, p.join(supportDir.path, AppConstants.dbFileName));
    });
  });
}
