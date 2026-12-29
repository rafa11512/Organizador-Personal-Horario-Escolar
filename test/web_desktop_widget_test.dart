import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/backup/backup_io_service.dart';
import 'package:horario_escolar/data/export/export_delivery_service.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/data/storage/browser_storage_info.dart';
import 'package:horario_escolar/data/storage/web_key_value_store_memory.dart';
import 'package:horario_escolar/main.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:pdf/pdf.dart';

class _FakeWebBackupIoService extends BackupIoService {
  const _FakeWebBackupIoService();

  @override
  Future<BackupExportOutcome> exportJsonContent(
    String jsonContent, {
    String suggestedFileName = 'horario_respaldo.json',
  }) async {
    return const BackupExportOutcome(
      completed: true,
      message: 'Copia de seguridad descargada en prueba.',
    );
  }
}

class _FakeWebExportDeliveryService extends ExportDeliveryService {
  Uint8List? lastPngBytes;
  Uint8List? lastPdfBytes;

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
      message: 'Imagen PNG descargada en prueba.',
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
    return const ExportOutcome(
      completed: true,
      message: 'Documento PDF descargado en prueba.',
    );
  }
}

void main() {
  late String seedJson;

  setUpAll(() {
    seedJson = File('assets/initial_data.json').readAsStringSync();
  });

  Future<({ScheduleRepository repo, _FakeWebExportDeliveryService exportService})>
  pumpWebDesktop(
    WidgetTester tester, {
    bool showOnboarding = false,
  }) async {
    tester.view.physicalSize = const Size(1360, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final store = InMemoryWebKeyValueStore();
    final repo = ScheduleRepository(store);
    final exportService = _FakeWebExportDeliveryService();
    await tester.runAsync(() => repo.ensureInitialized(seedJson: seedJson));
    if (!showOnboarding) {
      await tester.runAsync(() => repo.updateSettings(hasSeenOnboarding: true));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          webKeyValueStoreProvider.overrideWithValue(store),
          databaseLocationProvider.overrideWith(
            (ref) async => const DatabaseLocationInfo(
              filePath: 'window.localStorage (clave: horario_escolar_v2_state)',
              mode: DatabaseStorageMode.browserLocalStorage,
              usedFallback: false,
            ),
          ),
          scheduleRepositoryProvider.overrideWith((ref) async => repo),
          initialSeedJsonProvider.overrideWith((ref) async => seedJson),
          backupIoServiceProvider.overrideWithValue(
            const _FakeWebBackupIoService(),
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

    return (repo: repo, exportService: exportService);
  }

  Future<void> settleAsync(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('Web escritorio: guia 3 pasos, comparador, vista fantasma, atajos, Undo y Configuracion', (
    WidgetTester tester,
  ) async {
    final env = await pumpWebDesktop(tester, showOnboarding: true);

    // 1. Guia rapida en 3 pasos tras la animacion inicial
    expect(find.text('Guia rapida (1/3)'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Guia rapida (2/3)'), findsOneWidget);
    expect(find.text('Rapida, intuitiva y con atajos'), findsOneWidget);
    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Guia rapida (3/3)'), findsOneWidget);
    await tester.tap(find.text('Comenzar'));
    await settleAsync(tester);

    final afterGuide = await tester.runAsync(env.repo.loadSnapshot);
    expect(afterGuide!.settings.hasSeenOnboarding, isTrue);

    // Menu lateral sin boton Acerca de
    expect(find.text('Acerca de'), findsNothing);

    // 2. Comparador lado a lado de borradores
    await tester.tap(find.text('Comparar'));
    await tester.pumpAndSettle();
    expect(find.text('Comparador de Borradores'), findsOneWidget);
    expect(find.text('Comparativa rapida'), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    // 3. Vista previa fantasma con raton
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
    await mouse.moveTo(const Offset(5, 5));
    await tester.pumpAndSettle();

    // 4. Configuracion Web con localStorage y Acerca de integrado
    await tester.tap(find.text('Configuracion'));
    await tester.pumpAndSettle();
    expect(
      find.text('Almacenamiento en Navegador y Copias de Seguridad'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Memoria del navegador (localStorage)'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Rafael Piedra S.'));
    await tester.pumpAndSettle();
    expect(find.text('Rafael Piedra S.'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    // 5. Atajo Ctrl+3 -> Gestor de Materias, eliminar y Deshacer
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

    // 6. Exportar PDF desde la barra de Horario (shortcut Ctrl+P) y Exportar PNG
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settleAsync(tester);

    await tester.tap(find.text('Exportar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documento PDF'));
    await settleAsync(tester);
    expect(find.text('Vista previa PDF de prueba'), findsOneWidget);
    await tester.tap(find.text('Guardar PDF'));
    await settleAsync(tester);
    expect(env.exportService.lastPdfBytes, isNotNull);

    await tester.tap(find.text('Exportar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Imagen PNG (HD)'));
    final pngTitle = find.text('Vista previa de imagen (PNG)');
    for (var i = 0; i < 40 && pngTitle.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
    expect(pngTitle, findsOneWidget);
    await tester.tap(find.text('Guardar'));
    for (var i = 0; i < 12 && env.exportService.lastPngBytes == null; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await tester.pump();
    }
    expect(env.exportService.lastPngBytes, isNotNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(env.repo.dispose);
  });
}
