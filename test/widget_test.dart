import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  Widget buildPdfPreviewWidget({
    required Future<Uint8List> Function(PdfPageFormat format) onLayout,
    required PdfPageFormat initialFormat,
    required String documentName,
  }) {
    return FutureBuilder<Uint8List>(
      future: onLayout(initialFormat),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return const Center(child: Text('Vista previa PDF de prueba'));
      },
    );
  }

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
    })
  >
  pumpTestApp(
    WidgetTester tester, {
    required Size surfaceSize,
    bool showOnboarding = false,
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
    if (!showOnboarding) {
      await tester.runAsync(() => repo.updateSettings(hasSeenOnboarding: true));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseLocationProvider.overrideWith((ref) async => locationInfo),
          appDatabaseProvider.overrideWith((ref) async => db),
          scheduleRepositoryProvider.overrideWith((ref) async => repo),
          initialSeedJsonProvider.overrideWith((ref) async => seedJson),
          backupIoServiceProvider.overrideWithValue(
            const _FakeBackupIoService(),
          ),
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

  Future<void> waitForFinder(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 20));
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
      final env = await pumpTestApp(tester, surfaceSize: const Size(1280, 800));

      expect(find.text('Mi Horario'), findsOneWidget);
      expect(find.text('Semestre Ago - Dic 2026'), findsOneWidget);
      expect(find.text('Resumen de Carga'), findsOneWidget);
      expect(find.text('Materias y Grupos'), findsWidgets);
      expect(find.text('Calculo Vectorial'), findsWidgets);
      expect(find.text('Exportar'), findsOneWidget);
      expect(find.text('Respaldo'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);

      // Verifica menu unificado de Respaldo (Cargar Copia / Guardar Copia)
      await tester.tap(find.text('Respaldo'));
      await tester.pumpAndSettle();
      expect(find.text('Cargar Copia (.json)'), findsOneWidget);
      expect(find.text('Guardar Copia (.json)'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Pulsa "Horas muertas:" para resaltar huecos libres en el horario y vuelve a ocultarlos
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('weekly_gap_'),
        ),
        findsNothing,
      );
      await tester.tap(find.text('Horas muertas:'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('weekly_gap_'),
        ),
        findsWidgets,
      );
      await tester.tap(find.text('Horas muertas:'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('weekly_gap_'),
        ),
        findsNothing,
      );

      // Ajustar zoom y comprobar persistencia en SQLite
      await tester.tap(find.byTooltip('Alejar (Ctrl+-)'));
      await settleAsync(tester);
      expect(find.text('90%'), findsOneWidget);
      final afterZoomSnap = await tester.runAsync(env.repo.loadSnapshot);
      expect(afterZoomSnap!.settings.scheduleZoom, 0.9);
      await tester.tap(find.text('90%'));
      await settleAsync(tester);
      expect(find.text('100%'), findsOneWidget);

      // Abrir lista estructurada de borradores y probar Opcion B (Con empalmes)
      await tester.tap(find.text('Opcion A (Sin empalmes)'));
      await tester.pumpAndSettle();
      expect(find.text('Opcion B (Con empalmes)'), findsOneWidget);
      await tester.tap(find.text('Opcion B (Con empalmes)'));
      await settleAsync(tester);
      expect(find.text('Con empalmes'), findsOneWidget);

      // Plegar menu lateral izquierdo tipo hamburguesa y probar Resumen de Carga flotante
      await tester.tap(find.byTooltip('Plegar menu'));
      await tester.pumpAndSettle();
      expect(find.text('Ranking Profesores'), findsNothing);
      expect(find.text('Resumen de Carga'), findsNothing);

      await tester.tap(find.byTooltip('Mostrar Resumen de Carga'));
      await tester.pumpAndSettle();
      expect(find.text('Resumen de Carga'), findsOneWidget);

      await tester.tap(find.byTooltip('Ocultar Resumen de Carga'));
      await tester.pumpAndSettle();
      expect(find.text('Resumen de Carga'), findsNothing);

      await tester.tap(find.byTooltip('Desplegar menu'));
      await tester.pumpAndSettle();
      expect(find.text('Ranking Profesores'), findsOneWidget);
      expect(find.text('Resumen de Carga'), findsOneWidget);

      // Exportar horario a PDF desde menu Exportar
      await tester.tap(find.text('Exportar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Documento PDF'));
      await settleAsync(tester);
      expect(find.text('Vista previa PDF de prueba'), findsOneWidget);
      await tester.tap(find.text('Guardar PDF'));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(env.exportService.lastPdfBytes, isNotNull);
      expect(env.exportService.lastPdfFileName, 'horario_escolar.pdf');
      expect(find.text('Documento PDF guardado en prueba.'), findsOneWidget);
      await tester.pumpAndSettle();

      // Exportar horario a PNG HD desde menu Exportar
      await tester.tap(find.text('Exportar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Imagen PNG (HD)'));
      await waitForFinder(tester, find.text('Vista previa de imagen (PNG)'));
      expect(find.text('Vista previa de imagen (PNG)'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      await tester.tap(find.text('Guardar'));
      for (
        var i = 0;
        i < 12 &&
            find.text('Imagen PNG exportada en prueba.').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(env.exportService.lastPngBytes, isNotNull);
      expect(env.exportService.lastPngBytes!.take(4).toList(), [
        137,
        80,
        78,
        71,
      ]);
      expect(find.text('Imagen PNG exportada en prueba.'), findsOneWidget);
      await tester.pumpAndSettle();

      // El boton de cabecera alterna entre Oscuro (muestra 'Claro') y Claro (muestra 'Oscuro').
      await tester.tap(
        find.descendant(of: find.byType(AppBar), matching: find.text('Claro')),
      );
      await settleAsync(tester);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Oscuro')),
        findsOneWidget,
      );

      // Navegar a Ranking Profesores y probar vistas Lista / Cuadricula y borde 5 estrellas
      await tester.tap(find.text('Ranking Profesores'));
      await settleAsync(tester);
      expect(find.text('Ranking de Profesores'), findsOneWidget);
      expect(find.text('Prof. Alejandro Morales'), findsOneWidget);
      expect(find.text('5.0'), findsWidgets);

      await tester.tap(find.text('Vista: Mediana'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lista'));
      await tester.pumpAndSettle();
      expect(find.text('Vista: Lista'), findsOneWidget);
      expect(find.text('Destacado 5.0'), findsWidgets);

      await tester.tap(find.text('Vista: Lista'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuadricula chica'));
      await tester.pumpAndSettle();
      expect(find.text('Vista: Chica'), findsOneWidget);

      // Navegar a Gestor de Materias, crear materia y exportar Reporte PDF desde vista previa
      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);
      expect(find.text('Nueva Materia'), findsOneWidget);
      expect(find.text('Reporte PDF'), findsOneWidget);
      final calcBar = find.byKey(const ValueKey('subject_color_bar_sub-calc'));
      expect(calcBar, findsOneWidget);
      final calcColorBox = tester.widget<ColoredBox>(
        find.descendant(of: calcBar, matching: find.byType(ColoredBox)),
      );
      expect(calcColorBox.color, const Color(0xFF2F6FA8));

      await tester.tap(find.text('Nueva Materia'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre de la materia *'),
        'Compiladores Avanzados',
      );
      await tester.tap(find.text('Guardar'));
      await settleAsync(tester);
      final manageScrollable = find.descendant(
        of: find.byKey(const ValueKey('manage_subjects_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Compiladores Avanzados'),
        260,
        scrollable: manageScrollable,
      );
      expect(find.text('Compiladores Avanzados'), findsOneWidget);

      // Encabezado del Gestor de Materias permanece fijo y visible tras hacer scroll
      expect(find.text('Reporte PDF'), findsOneWidget);
      await tester.tap(find.text('Reporte PDF'));
      await settleAsync(tester);
      expect(find.text('Vista previa PDF de prueba'), findsOneWidget);
      await tester.tap(find.text('Guardar PDF'));
      await settleAsync(tester);
      expect(env.exportService.lastPdfFileName, 'catalogo_materias.pdf');

      // Abrir Configuracion como ventana flotante, probar Tamano de Letra, vista previa de estilo y tema Nordic
      await tester.tap(find.text('Configuracion'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Tema Visual Completo'), findsOneWidget);
      expect(find.text('Tamano de Letra'), findsOneWidget);
      expect(find.text('14 (Normal)'), findsWidgets);
      expect(find.text('Vista previa de ejemplo'), findsOneWidget);
      await tester.ensureVisible(find.text('16'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await settleAsync(tester);
      final afterFontSnap = await tester.runAsync(env.repo.loadSnapshot);
      expect(afterFontSnap!.settings.fontSize, 16);

      await tester.ensureVisible(find.text('Nordic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nordic'));
      await settleAsync(tester);

      // Al volver de un tema personalizado, el boton rapido vuelve a ofrecer 'Oscuro'.
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Oscuro')),
        findsOneWidget,
      );

      // Validar bloque Acerca de integrado dentro de Configuracion y confirmar que no esta en el menu lateral
      await tester.ensureVisible(find.text('Rafael Piedra S.'));
      await tester.pumpAndSettle();
      expect(find.text('Rafael Piedra S.'), findsOneWidget);
      expect(
        find.byTooltip('Abrir perfil de GitHub (https://github.com/rafa11512)'),
        findsOneWidget,
      );

      // Cerrar ventana flotante de configuracion y comprobar que el menu lateral no incluye Acerca de
      await tester.tap(find.text('Cerrar'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Acerca de'), findsNothing);

      await disposeTestApp(tester, env.db);
    },
  );

  testWidgets(
    'Regresion: bloques al borde del rango, escalado de texto, eliminacion de bloque y validacion de rango horario',
    (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final env = await pumpTestApp(tester, surfaceSize: const Size(1280, 800));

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
      final manageScrollable = find.descendant(
        of: find.byKey(const ValueKey('manage_subjects_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Clase Temprana y Tardia'),
        260,
        scrollable: manageScrollable,
      );
      await tester.scrollUntilVisible(
        find.byTooltip('Editar grupo').last,
        120,
        scrollable: manageScrollable,
      );
      await tester.tap(find.byTooltip('Editar grupo').last);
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
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Jue'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Mar'),
        ),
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

      // Capturar PNG completo en pantalla movil desde Exportar
      await tester.tap(find.text('Exportar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Imagen PNG (HD)'));
      await waitForFinder(tester, find.text('Vista previa de imagen (PNG)'));
      expect(find.text('Vista previa de imagen (PNG)'), findsOneWidget);
      await tester.tap(find.text('Guardar'));
      await settleAsync(tester);
      expect(env.exportService.lastPngBytes, isNotNull);

      // Deslizar entre dias en vista diaria movil usando PageView
      final pager = find.byKey(const ValueKey('mobile_day_pager'));
      expect(pager, findsOneWidget);
      await tester.drag(pager, const Offset(-320, 0));
      await tester.pumpAndSettle();
      final marChip = tester.widget<ChoiceChip>(
        find.ancestor(of: find.text('Mar'), matching: find.byType(ChoiceChip)),
      );
      expect(marChip.selected, isTrue);

      // Tocar rapido dos chips seguidos (Jue -> Mie) valida cancelacion limpia de animacion
      await tester.tap(find.text('Jue'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.text('Mie'));
      await tester.pumpAndSettle();
      final mieChip = tester.widget<ChoiceChip>(
        find.ancestor(of: find.text('Mie'), matching: find.byType(ChoiceChip)),
      );
      expect(mieChip.selected, isTrue);

      // Abrir hoja inferior de Grupos, validar barra en vivo y activar Grupo B
      await tester.tap(find.text('Grupos'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('groups_sheet_live_metrics')),
        findsOneWidget,
      );
      expect(find.textContaining('Grupo B'), findsWidgets);
      await tester.tap(find.textContaining('Grupo B').first);
      await settleAsync(tester);
      expect(
        find.byKey(const ValueKey('groups_sheet_live_metrics')),
        findsOneWidget,
      );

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

      // Verifica que dificultad vacia ('Sin definir') no se sobreescribe a 'Media'
      final sortedGroups =
          (await mobileEnv.repo.loadSnapshot()).subjects
              .expand((s) => s.groups)
              .toList()
            ..sort((a, b) => b.professorRating.compareTo(a.professorRating));
      final topGroupId = sortedGroups.first.id;
      await mobileEnv.repo.updateGroupEvaluation(
        groupId: topGroupId,
        rating: 5.0,
        difficulty: '',
        tags: const [],
        review: '',
      );
      await settleAsync(tester);
      await tester.tap(find.text('Calificar / Editar').first);
      await tester.pumpAndSettle();
      expect(find.text('Sin definir'), findsOneWidget);
      await tester.tap(find.text('Guardar evaluacion'));
      await settleAsync(tester);
      final afterEval = (await mobileEnv.repo.loadSnapshot()).subjects
          .expand((s) => s.groups)
          .firstWhere((g) => g.id == topGroupId);
      expect(afterEval.professorDifficulty, '');

      // Movil usa solo 3 botones en barra inferior y Configuracion en la cabecera superior (con Acerca de adentro)
      expect(find.text('Ajustes'), findsNothing);
      expect(find.text('Acerca'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byType(NavigationDestination),
        ),
        findsNWidgets(3),
      );
      await tester.tap(find.byTooltip('Configuracion'));
      await settleAsync(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Tema Visual Completo'), findsOneWidget);
      await tester.ensureVisible(find.text('Rafael Piedra S.'));
      await tester.pumpAndSettle();
      expect(find.text('Rafael Piedra S.'), findsOneWidget);
      expect(
        find.byTooltip('Abrir perfil de GitHub (https://github.com/rafa11512)'),
        findsOneWidget,
      );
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

      // 3. Prueba en Android horizontal (800x360) con NavigationRail desplazable y banner ocultable
      final landscapeEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(800, 360),
        locationInfo: const DatabaseLocationInfo(
          filePath: r'C:\Users\Test\AppData\Roaming\HorarioEscolar\horario.db',
          mode: DatabaseStorageMode.appSupportFallback,
          usedFallback: true,
          noticeMessage: 'Aviso de respaldo temporal.',
        ),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Aviso de respaldo temporal.'), findsOneWidget);
      await tester.tap(find.text('Ocultar'));
      await tester.pumpAndSettle();
      expect(find.text('Aviso de respaldo temporal.'), findsNothing);
      await disposeTestApp(tester, landscapeEnv.db);

      // 4. Ventana Windows compacta (1000x480) con fuente en 18 sin desbordamiento en barra lateral
      final shortDesktopEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(1000, 480),
      );
      await shortDesktopEnv.repo.updateSettings(fontSize: 18);
      await settleAsync(tester);
      expect(find.text('Resumen de Carga'), findsOneWidget);
      await disposeTestApp(tester, shortDesktopEnv.db);
    },
  );

  testWidgets(
    'Regresion Android/Windows: horas muertas menores a 30 min, limpiar estrellas en grupo y cambio de dias activos',
    (WidgetTester tester) async {
      // 1. Hueco de 20 min (09:00-09:20) se resalta al activar Horas muertas y limpiar estrellas funciona
      final desktopEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 800),
      );
      final subId = await desktopEnv.repo.upsertSubject(
        code: 'GAP-1',
        name: 'Laboratorio Breve',
        colorHex: '#2F6FA8',
        credits: 2,
        hoursPerWeek: 2,
      );
      final grpId = await desktopEnv.repo.upsertGroup(
        subjectId: subId,
        groupCode: 'U',
        classroom: 'A-1',
        professor: 'Prof Breve',
        professorRating: 4.0,
        professorDifficulty: 'Media',
        tags: const [],
        review: '',
        schedule: const [
          ScheduleSlotModel(
            id: '',
            day: 'Lun',
            startMinutes: 720, // 12:00
            endMinutes: 750, // 12:30
          ),
          ScheduleSlotModel(
            id: '',
            day: 'Lun',
            startMinutes: 770, // 12:50 (20 min hueco)
            endMinutes: 840, // 14:00
          ),
        ],
      );
      await desktopEnv.repo.createDraft(
        name: 'Prueba Hueco Corto',
        copyCurrentSelection: false,
      );
      await desktopEnv.repo.toggleGroupInActiveDraft(grpId);
      await settleAsync(tester);

      await tester.tap(find.text('Horas muertas:'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('weekly_gap_Lun_750')), findsOneWidget);

      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);
      final manageScrollable = find.descendant(
        of: find.byKey(const ValueKey('manage_subjects_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byTooltip('Editar grupo').last,
        240,
        scrollable: manageScrollable,
      );
      await tester.tap(find.byTooltip('Editar grupo').last);
      await tester.pumpAndSettle();
      expect(find.text('Limpiar'), findsOneWidget);
      await tester.tap(find.text('Limpiar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar grupo'));
      await settleAsync(tester);
      final updatedSnap = await tester.runAsync(desktopEnv.repo.loadSnapshot);
      final updatedGroup = updatedSnap!.subjects
          .expand((s) => s.groups)
          .firstWhere((g) => g.id == grpId);
      expect(updatedGroup.professorRating, 0.0);
      await disposeTestApp(tester, desktopEnv.db);

      // 2. Movil: cambio de activeDays conservando misma longitud sincroniza el paginador diario
      final mobileEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(390, 844),
      );
      await mobileEnv.repo.updateSettings(
        activeDays: const ['Lun', 'Mar', 'Mie', 'Jue', 'Sab'],
      );
      await settleAsync(tester);
      expect(find.text('Sab'), findsOneWidget);
      await tester.ensureVisible(find.text('Sab'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sab'));
      await tester.pumpAndSettle();
      expect(
        find.text('Sin clases programadas para Sab en este borrador.'),
        findsOneWidget,
      );
      await disposeTestApp(tester, mobileEnv.db);
    },
  );

  testWidgets(
    'Nuevas funciones Android y Escritorio: gestos moviles, atajos, vista fantasma, Undo y Limpiar todo',
    (WidgetTester tester) async {
      // 1. Android: pulsar largo en tarjeta para cambiar grupo y pellizco en vista Semana
      final mobileEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(390, 844),
      );
      await tester.longPress(find.text('Calculo Vectorial').first);
      await tester.pumpAndSettle();
      expect(find.text('Cambiar de grupo'), findsOneWidget);
      await tester.tap(find.text('Cambiar de grupo'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Grupo B'));
      await settleAsync(tester);

      await tester.tap(find.text('Semana'));
      await settleAsync(tester);
      expect(find.text('100%'), findsOneWidget);

      final gridCenter = tester.getCenter(find.text('Hora'));
      final p1 = TestPointer(1, PointerDeviceKind.touch);
      final p2 = TestPointer(2, PointerDeviceKind.touch);
      await tester.sendEventToBinding(
        p1.down(gridCenter + const Offset(40, 120)),
      );
      await tester.sendEventToBinding(
        p2.down(gridCenter + const Offset(100, 120)),
      );
      await tester.pump();
      await tester.sendEventToBinding(
        p1.move(gridCenter + const Offset(10, 120)),
      );
      await tester.sendEventToBinding(
        p2.move(gridCenter + const Offset(170, 120)),
      );
      await tester.pump();
      await tester.sendEventToBinding(p1.up());
      await tester.sendEventToBinding(p2.up());
      await settleAsync(tester);
      expect(find.text('100%'), findsNothing);
      await disposeTestApp(tester, mobileEnv.db);

      // 2. Escritorio: vista fantasma al pasar el mouse, atajos de teclado, Undo y Limpiar todo
      final desktopEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 800),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final grpBText = find.textContaining('Grupo B - Prof. Carmen Vega');
      await tester.ensureVisible(grpBText);
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(grpBText));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(
                'ghost_preview_grp-calc-b_',
              ),
        ),
        findsWidgets,
      );
      // Colapsar la materia en el panel derecho debe limpiar la vista fantasma
      final panelCalcHeader = find.descendant(
        of: find.byKey(const ValueKey('right_sidebar_panel')),
        matching: find.text('Calculo Vectorial'),
      );
      await tester.ensureVisible(panelCalcHeader);
      await tester.pumpAndSettle();
      await tester.tap(panelCalcHeader);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(
                'ghost_preview_grp-calc-b_',
              ),
        ),
        findsNothing,
      );
      await mouse.moveTo(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Atajo Ctrl+3 -> Gestor de Materias, eliminar una materia y usar Deshacer
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settleAsync(tester);
      expect(find.text('Nueva Materia'), findsOneWidget);

      await tester.tap(find.byTooltip('Eliminar materia').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await settleAsync(tester);
      expect(find.text('Deshacer'), findsOneWidget);
      await tester.tap(find.text('Deshacer'));
      await settleAsync(tester);
      expect(find.text('Calculo Vectorial'), findsOneWidget);

      // Atajo Ctrl+1 -> Horario Semanal y Respaldo -> Limpiar todo + Ctrl+Z
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settleAsync(tester);
      expect(find.text('Mi Horario'), findsOneWidget);

      await tester.tap(find.text('Respaldo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Limpiar todo (En blanco)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Limpiar todo'));
      await settleAsync(tester);
      final clearedSnap = await tester.runAsync(desktopEnv.repo.loadSnapshot);
      expect(clearedSnap!.subjects, isEmpty);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settleAsync(tester);
      final restoredSnap = await tester.runAsync(desktopEnv.repo.loadSnapshot);
      expect(restoredSnap!.subjects, isNotEmpty);

      await disposeTestApp(tester, desktopEnv.db);
    },
  );

  testWidgets(
    'comparador lado a lado muestra metricas, diferencias y guia interactiva de 3 pantallas',
    (WidgetTester tester) async {
      // 1. Primera ejecucion: muestra la guia de 3 pantallas tras la intro y guarda hasSeenOnboarding
      final firstRunEnv = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 820),
        showOnboarding: true,
      );

      expect(find.text('Guia rapida (1/3)'), findsOneWidget);
      expect(
        find.text('Arma tu horario perfecto en segundos'),
        findsOneWidget,
      );

      // Mientras la guia esta abierta, los atajos del AppShell no deben activarse
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Nueva Materia'), findsNothing);

      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('Guia rapida (2/3)'), findsOneWidget);
      expect(
        find.text('Disenada para tu PC y tu telefono'),
        findsOneWidget,
      );

      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.text('Guia rapida (3/3)'), findsOneWidget);

      await tester.tap(find.text('Comenzar'));
      await settleAsync(tester);

      final seenSnap = await tester.runAsync(firstRunEnv.repo.loadSnapshot);
      expect(seenSnap!.settings.hasSeenOnboarding, isTrue);
      expect(find.text('Mi Horario'), findsOneWidget);

      // 2. Comparador de borradores lado a lado en escritorio
      await tester.tap(find.text('Comparar'));
      await tester.pumpAndSettle();

      expect(find.text('Comparador de Borradores'), findsOneWidget);
      expect(find.text('Comparativa rapida'), findsOneWidget);
      expect(find.textContaining('Diferencias de grupos'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();

      // 3. Reabrir guia de uso desde Configuracion
      await tester.tap(find.text('Configuracion'));
      await tester.pumpAndSettle();

      final guideBtn = find.text('Ver guia de uso');
      await tester.ensureVisible(guideBtn);
      await tester.pumpAndSettle();
      await tester.tap(guideBtn);
      await tester.pumpAndSettle();

      expect(find.text('Guia rapida (1/3)'), findsOneWidget);
      await tester.tap(find.text('Saltar'));
      await tester.pumpAndSettle();
      expect(find.text('Guia rapida (1/3)'), findsNothing);

      await disposeTestApp(tester, firstRunEnv.db);
    },
  );

  testWidgets(
    'dialogo de grupo impide guardar bloques empalmados dentro del mismo grupo',
    (WidgetTester tester) async {
      final env = await pumpTestApp(
        tester,
        surfaceSize: const Size(1280, 820),
      );

      await tester.tap(find.text('Gestor de Materias'));
      await settleAsync(tester);

      await tester.tap(find.text('Grupo').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Grupo *'),
        'Z',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profesor'),
        'Prof. Prueba',
      );

      final addDayBtn = find.text('Agregar dia');
      await tester.ensureVisible(addDayBtn);
      await tester.tap(addDayBtn);
      await tester.pumpAndSettle();
      await tester.tap(addDayBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar grupo'));
      await tester.pumpAndSettle();

      expect(
        find.text('Dos bloques del mismo grupo se empalman en Mie.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await disposeTestApp(tester, env.db);
    },
  );
}
