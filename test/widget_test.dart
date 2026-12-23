import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/backup/backup_io_service.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/data/export/export_delivery_service.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/main.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:pdf/pdf.dart';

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

class _FakeExportDeliveryService extends ExportDeliveryService {
  Uint8List? lastPngBytes;
  Uint8List? lastPdfBytes;
  String? lastPdfFileName;

  @override
  Future<ExportOutcome> deliverPng(
    Uint8List pngBytes, {
    String suggestedFileName = 'mi_horario.png',
  }) async {
    lastPngBytes = pngBytes;
    return const ExportOutcome(
      completed: true,
      message: 'Imagen PNG exportada en prueba.',
    );
  }

  @override
  Future<ExportOutcome> previewAndPrintPdf({
    required Future<Uint8List> Function(PdfPageFormat format) onLayout,
    required PdfPageFormat initialFormat,
    required String documentName,
  }) async {
    lastPdfBytes = await onLayout(initialFormat);
    return const ExportOutcome(
      completed: true,
      message: 'Vista previa PDF ejecutada en prueba.',
    );
  }

  @override
  Future<ExportOutcome> saveOrSharePdf(
    Uint8List pdfBytes, {
    String suggestedFileName = 'horario.pdf',
  }) async {
    lastPdfBytes = pdfBytes;
    lastPdfFileName = suggestedFileName;
    return const ExportOutcome(
      completed: true,
      message: 'Documento PDF guardado en prueba.',
    );
  }
}

void main() {
  late String seedJson;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    seedJson = File('assets/initial_data.json').readAsStringSync();
  });

  Future<
      ({
        AppDatabase db,
        ScheduleRepository repo,
        _FakeExportDeliveryService exportService,
      })> pumpTestApp(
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
    final exportService = _FakeExportDeliveryService();
    await tester.runAsync(() => repo.ensureInitialized(seedJson: seedJson));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseLocationProvider.overrideWith((ref) async => locationInfo),
          appDatabaseProvider.overrideWith((ref) async => db),
          scheduleRepositoryProvider.overrideWith((ref) async => repo),
          initialSeedJsonProvider.overrideWith((ref) async => seedJson),
          backupIoServiceProvider.overrideWithValue(const _FakeBackupIoService()),
          exportDeliveryServiceProvider.overrideWithValue(exportService),
        ],
        child: const HorarioEscolarApp(),
      ),
    );

    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    return (db: db, repo: repo, exportService: exportService);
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
    'Escritorio: muestra horario, alterna tema Claro/Oscuro, exporta PDF/PNG y navega entre vistas',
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
      expect(find.text('PNG'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);

      // Exportar horario a PDF desde barra de herramientas
      await tester.tap(find.text('PDF'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar / Compartir'));
      await settleAsync(tester);
      expect(env.exportService.lastPdfBytes, isNotNull);
      expect(env.exportService.lastPdfFileName, 'horario_escolar.pdf');

      // Exportar horario a PNG HD fuera de pantalla
      await tester.tap(find.text('PNG'));
      for (var i = 0; i < 12 && env.exportService.lastPngBytes == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      expect(env.exportService.lastPngBytes, isNotNull);
      expect(
        env.exportService.lastPngBytes!.take(4).toList(),
        [137, 80, 78, 71],
      );

      // El boton de cabecera alterna entre Oscuro (muestra 'Claro') y Claro (muestra 'Oscuro').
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

      // Navegar a Gestor de Materias, crear materia y exportar Reporte PDF
      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);
      expect(find.text('Nueva Materia'), findsOneWidget);
      expect(find.text('Reporte PDF'), findsOneWidget);

      await tester.tap(find.text('Nueva Materia'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre de la materia *'),
        'Estructuras de Datos',
      );
      await tester.tap(find.text('Guardar'));
      await settleAsync(tester);
      expect(find.text('Estructuras de Datos'), findsOneWidget);

      await tester.tap(find.text('Reporte PDF'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar / Compartir'));
      await settleAsync(tester);
      expect(env.exportService.lastPdfFileName, 'catalogo_materias.pdf');

      // Abrir Configuracion como ventana flotante y cambiar tema visual completo a Nordic
      await tester.tap(find.text('Configuracion'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Tema Visual Completo'), findsOneWidget);
      await tester.ensureVisible(find.text('Nordic'));
      await tester.pumpAndSettle();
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

      // Cerrar ventana flotante de configuracion y navegar a Acerca de
      await tester.tap(find.text('Cerrar'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.text('Acerca de'));
      await settleAsync(tester);
      expect(find.text('Rafael Piedra Sanchez'), findsOneWidget);

      await disposeTestApp(tester, env.db);
    },
  );

  testWidgets(
    'Regresion: bloques al borde del rango, escalado de texto, eliminacion de bloque y validacion de rango horario',
    (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final env = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 800),
      );

      // Insertar bloque que termina apenas 2 min dentro de startHour (07:02 con startHour=7)
      await env.repo.updateSettings(startHour: 7, endHour: 18);
      final subId = await env.repo.upsertSubject(
        code: 'EDGE-1',
        name: 'Clase Temprana y Tardia',
        colorHex: '#10b981',
        credits: 4,
        hoursPerWeek: 4,
      );
      final grpId = await env.repo.upsertGroup(
        subjectId: subId,
        groupCode: 'Z',
        classroom: 'Lab 1',
        professor: 'Prof Borde',
        professorRating: 4.0,
        professorDifficulty: 'Media',
        tags: const [],
        review: '',
        schedule: const [
          ScheduleSlotModel(
            id: '',
            day: 'Mar',
            startMinutes: 400, // 06:40
            endMinutes: 422, // 07:02 (solo 2 min visibles)
          ),
          ScheduleSlotModel(
            id: '',
            day: 'Jue',
            startMinutes: 1110, // 18:30
            endMinutes: 1260, // 21:00 (desborda fin de grilla)
          ),
        ],
      );
      await env.repo.toggleGroupInActiveDraft(grpId);
      await env.repo.createDraft(
        name: 'Propuesta Extendida Turno Mixto',
        copyCurrentSelection: true,
      );
      await settleAsync(tester);

      // Abrir SettingsDialog y probar rechazo de rango invalido sin desincronizar selector
      await tester.tap(find.text('Configuracion'));
      await settleAsync(tester);
      final startHourInDialog = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('07:00'),
      );
      await tester.ensureVisible(startHourInDialog);
      await tester.tap(startHourInDialog);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('22:00'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('22:00').last);
      await settleAsync(tester);

      expect(
        find.text('La hora de inicio debe ser menor o igual a la de fin.'),
        findsOneWidget,
      );
      expect(startHourInDialog, findsOneWidget);
      await tester.tap(find.text('Cerrar'));
      await settleAsync(tester);

      // Ir a Gestor de Materias, abrir grupo con 2 bloques (Mar, Jue), eliminar el primero y verificar que queda Jue
      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);
      final editGroupButtons = find.byTooltip('Editar grupo');
      await tester.ensureVisible(editGroupButtons.last);
      await tester.tap(editGroupButtons.last);
      await tester.pumpAndSettle();

      final dialogDeleteIcons = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.delete_outline),
      );
      expect(dialogDeleteIcons, findsNWidgets(2));
      await tester.ensureVisible(dialogDeleteIcons.first);
      await tester.tap(dialogDeleteIcons.first);
      await tester.pumpAndSettle();

      // El bloque restante debe mostrar 'Jue', no el 'Mar' eliminado
      expect(
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Jue')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Mar')),
        findsNothing,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await disposeTestApp(tester, env.db);
    },
  );

  testWidgets(
    'Movil: usa barra inferior, vista por Dia, exporta PNG sin desbordamiento y abre BottomSheet',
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

      // Capturar PNG completo en pantalla movil sin overflow en Overlay
      await tester.tap(find.text('PNG'));
      for (var i = 0; i < 12 && env.exportService.lastPngBytes == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      expect(env.exportService.lastPngBytes, isNotNull);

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

  testWidgets(
    'Movil estrecho (360x780) y Tableta (768x1024): abre dialogos sin desbordamiento',
    (WidgetTester tester) async {
      // 1. Prueba en telefono estrecho 360x780 abriendo formularios modales
      final mobileEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(360, 780),
      );

      await tester.tap(find.text('Materias'));
      await settleAsync(tester);

      await tester.tap(find.text('Grupo').first);
      await tester.pumpAndSettle();
      expect(find.text('Bloques de Horario'), findsOneWidget);

      await tester.tap(find.text('Agregar dia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar grupo'));
      await settleAsync(tester);

      await tester.tap(find.text('Profes'));
      await settleAsync(tester);
      await tester.tap(find.text('Calificar / Editar').first);
      await tester.pumpAndSettle();
      expect(find.text('Guardar evaluacion'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajustes'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Tema Visual Completo'), findsOneWidget);
      await tester.tap(find.text('Cerrar'));
      await tester.pumpAndSettle();

      await disposeTestApp(tester, mobileEnv.db);

      // 2. Prueba en tableta 768x1024 usando NavigationRail
      final tabletEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(768, 1024),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      await disposeTestApp(tester, tabletEnv.db);
    },
  );
}
