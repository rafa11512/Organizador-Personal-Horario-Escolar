import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/backup/backup_io_service.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/main.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';

class _FakeBackupIoService extends BackupIoService {
  const _FakeBackupIoService();

  @override
  Future<BackupExportOutcome> exportJsonContent(
    String jsonContent, {
    String suggestedFileName = 'horario_respaldo.json',
  }) async {
    return const BackupExportOutcome(
      completed: true,
      message: 'Copia de seguridad exportada en prueba.',
    );
  }
}

void main() {
  late String seedJson;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    seedJson = File('assets/initial_data.json').readAsStringSync();
  });

  Future<({AppDatabase db, ScheduleRepository repo})> pumpTestApp(
    WidgetTester tester, {
    required Size surfaceSize,
    DatabaseLocationInfo locationInfo = const DatabaseLocationInfo(
      filePath: ':memory:',
      mode: DatabaseStorageMode.portableExecutableDir,
      usedFallback: false,
    ),
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final repo = ScheduleRepository(db);
    await tester.runAsync(() => repo.ensureInitialized(seedJson: seedJson));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseLocationProvider.overrideWith((ref) async => locationInfo),
          appDatabaseProvider.overrideWith((ref) async => db),
          scheduleRepositoryProvider.overrideWith((ref) async => repo),
          initialSeedJsonProvider.overrideWith((ref) async => seedJson),
          backupIoServiceProvider.overrideWithValue(const _FakeBackupIoService()),
        ],
        child: const HorarioEscolarApp(),
      ),
    );

    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    return (db: db, repo: repo);
  }

  Future<void> settleAsync(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> disposeTestApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }

  testWidgets(
    'Escritorio: muestra horario, alterna tema Claro/Oscuro y navega entre vistas',
    (WidgetTester tester) async {
      final env = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 800),
      );

      expect(find.text('Mi Horario'), findsOneWidget);
      expect(find.text('Semestre de Ejemplo'), findsOneWidget);
      expect(find.text('Resumen de Carga'), findsOneWidget);
      expect(find.text('Materias y Grupos'), findsWidgets);
      expect(find.text('Materia de Ejemplo'), findsWidgets);

      // El boton de cabecera alterna entre Oscuro (muestra 'Claro') y Claro (muestra 'Oscuro').
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Claro'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Claro'),
        ),
      );
      await settleAsync(tester);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Oscuro'),
        ),
        findsOneWidget,
      );

      // Navegar a Ranking Profesores
      await tester.tap(find.text('Ranking Profesores'));
      await settleAsync(tester);
      expect(find.text('Ranking de Profesores'), findsOneWidget);
      expect(find.text('Profesor Genérico'), findsOneWidget);

      // Navegar a Gestor de Materias y crear una nueva materia
      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);
      expect(find.text('Nueva Materia'), findsOneWidget);

      await tester.tap(find.text('Nueva Materia'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre de la materia *'),
        'Estructuras de Datos',
      );
      await tester.tap(find.text('Guardar'));
      await settleAsync(tester);
      expect(find.text('Estructuras de Datos'), findsOneWidget);

      // Navegar a Configuracion y cambiar tema visual completo a Nordic
      await tester.tap(find.text('Configuracion'));
      await settleAsync(tester);
      expect(find.text('Tema Visual Completo'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Nordic'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Nordic'));
      await settleAsync(tester);

      // Al volver de un tema personalizado, el boton rapido vuelve a ofrecer 'Oscuro'.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Oscuro'),
        ),
        findsOneWidget,
      );

      // Navegar a Acerca de
      await tester.tap(find.text('Acerca de'));
      await settleAsync(tester);
      expect(find.text('Rafael Piedra Sanchez'), findsOneWidget);

      await disposeTestApp(tester, env.db);
    },
  );

  testWidgets(
    'Movil: usa barra inferior, vista por Dia y selector de Grupos en BottomSheet',
    (WidgetTester tester) async {
      final env = await pumpTestApp(
        tester,
        surfaceSize: const Size(390, 844),
        locationInfo: const DatabaseLocationInfo(
          filePath: r'C:\Users\Test\AppData\Roaming\HorarioEscolar\horario.db',
          mode: DatabaseStorageMode.appSupportFallback,
          usedFallback: true,
          noticeMessage: 'Aviso de respaldo en AppData.',
        ),
      );

      // Aviso de fallback visible en banner
      expect(find.text('Aviso de respaldo en AppData.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Dia'), findsOneWidget);
      expect(find.text('Semana'), findsOneWidget);

      // Abrir hoja inferior de Grupos y activar Grupo B
      await tester.tap(find.text('Grupos'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Grupo B'), findsOneWidget);
      await tester.tap(find.textContaining('Grupo B'));
      await settleAsync(tester);

      // Cerrar hoja y verificar cambio a vista semanal movil
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Semana'));
      await settleAsync(tester);
      expect(find.text('Hora'), findsOneWidget);

      await disposeTestApp(tester, env.db);
    },
  );
}
