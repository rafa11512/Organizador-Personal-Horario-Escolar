import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/data/export/schedule_pdf_generator.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/domain/services/timetable_layout_engine.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:pdf/pdf.dart';

/// Lienzo completo sin scroll usado para capturar el horario en PNG HD.
class ScheduleExportCanvas extends StatelessWidget {
  const ScheduleExportCanvas({
    super.key,
    required this.snapshot,
    required this.metrics,
    required this.palette,
  });

  final ScheduleSnapshot snapshot;
  final ScheduleMetrics metrics;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final startHour = snapshot.settings.startHour;
    final endHour = snapshot.settings.endHour < startHour
        ? startHour
        : snapshot.settings.endHour;
    final totalHours = (endHour - startHour) + 1;

    const timeColWidth = 62.0;
    const dayColWidth = 152.0;
    const hourHeight = 56.0;
    const headerHeight = 40.0;
    final canvasWidth =
        (timeColWidth + activeDays.length * dayColWidth + 34).clamp(760.0, 1400.0);
    final actualDayWidth = (canvasWidth - 34 - timeColWidth) / activeDays.length;
    final bodyHeight = totalHours * hourHeight;

    final selectedEntries = ScheduleCalculator.getSelectedGroups(snapshot)
        .map((e) => (subject: e.subject, group: e.group))
        .toList(growable: false);

    final draftName = snapshot.activeDraft?.name ?? 'Principal';
    final gapStr =
        '${metrics.gapHours.toStringAsFixed(metrics.gapHours % 1 == 0 ? 0 : 1)}h libres';

    return Material(
      color: palette.bgPrimary,
      child: Container(
        width: canvasWidth,
        padding: const EdgeInsets.all(16),
        color: palette.bgPrimary,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: palette.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Horario Escolar - ${snapshot.settings.term}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: palette.textMain,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Borrador: $draftName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _ExportChip(
                        label: '${metrics.selectedSubjectsCount} materias',
                        palette: palette,
                      ),
                      _ExportChip(
                        label: '${metrics.totalCredits} creditos',
                        palette: palette,
                      ),
                      _ExportChip(
                        label: '${metrics.totalHoursPerWeek} hrs/sem',
                        palette: palette,
                      ),
                      _ExportChip(label: gapStr, palette: palette),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: palette.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    height: headerHeight,
                    decoration: BoxDecoration(
                      color: palette.timetableHeaderBg,
                      border: Border(
                        bottom: BorderSide(
                          color: palette.timetableHeaderBorder,
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: timeColWidth,
                          child: Center(
                            child: Text(
                              'Hora',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.timetableHeaderText,
                              ),
                            ),
                          ),
                        ),
                        for (final day in activeDays)
                          Container(
                            width: actualDayWidth,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: palette.timetableHeaderBorder,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.timetableHeaderText,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: bodyHeight,
                    child: Stack(
                      children: [
                        for (var h = 0; h < totalHours; h++)
                          Positioned(
                            top: h * hourHeight,
                            left: 0,
                            right: 0,
                            height: hourHeight,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: palette.borderColor),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: timeColWidth,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        '${(startHour + h).toString().padLeft(2, '0')}:00',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        for (var dIdx = 0; dIdx < activeDays.length; dIdx++)
                          Positioned(
                            top: 0,
                            left: timeColWidth + dIdx * actualDayWidth,
                            width: actualDayWidth,
                            height: bodyHeight,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: palette.borderColor),
                                ),
                              ),
                              child: ClipRect(
                                child: Stack(
                                  children: _buildDayBlocks(
                                    day: activeDays[dIdx],
                                    dayWidth: actualDayWidth,
                                    startHour: startHour,
                                    endHour: endHour,
                                    hourHeight: hourHeight,
                                    selectedEntries: selectedEntries,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDayBlocks({
    required String day,
    required double dayWidth,
    required int startHour,
    required int endHour,
    required double hourHeight,
    required List<({SubjectModel subject, SubjectGroupModel group})>
        selectedEntries,
  }) {
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedEntries,
      collidingGroupIds: metrics.collidingGroupIds,
    );

    final blocks = <Widget>[];

    for (final placed in placedSlots) {
      final bounds = TimetableLayoutEngine.computeBlockBounds(
        placed: placed,
        columnWidth: dayWidth,
        startHour: startHour,
        endHour: endHour,
        hourHeight: hourHeight,
        minBlockWidth: 20.0,
      );
      if (bounds == null) continue;

      final fillColor = parseHexColor(placed.subject.colorHex);
      final textColor = contrastForegroundFor(fillColor);
      final startStr = TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
      final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);
      final visibleHeight = bounds.height;

      blocks.add(
        Positioned(
          top: bounds.top,
          left: bounds.left,
          width: bounds.width,
          height: visibleHeight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: placed.hasCollision
                    ? palette.dangerBorder
                    : Colors.black.withValues(alpha: 0.18),
                width: placed.hasCollision ? 2 : 1,
              ),
            ),
            child: ClipRect(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      placed.subject.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    if (visibleHeight >= 32)
                      Text(
                        '$startStr-$endStr | Gpo ${placed.group.groupCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: textColor.withValues(alpha: 0.92),
                        ),
                      ),
                    if (visibleHeight >= 48 &&
                        placed.group.classroom.isNotEmpty)
                      Text(
                        placed.group.classroom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return blocks;
  }
}

class _ExportChip extends StatelessWidget {
  const _ExportChip({required this.label, required this.palette});

  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette.bgSecondary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: palette.textMain,
        ),
      ),
    );
  }
}

/// Acciones de UI para exportar el horario en PNG HD o PDF y reportes del catalogo.
class ScheduleExportActions {
  ScheduleExportActions._();

  /// Renderiza el horario completo fuera de pantalla y devuelve los bytes PNG.
  static Future<Uint8List> captureSchedulePngBytes(
    BuildContext context, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
    double pixelRatio = 2.5,
  }) async {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final overlay = Overlay.of(context);
    final boundaryKey = GlobalKey();

    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -20000,
        top: 0,
        child: IgnorePointer(
          child: Theme(
            data: theme,
            child: RepaintBoundary(
              key: boundaryKey,
              child: ScheduleExportCanvas(
                snapshot: snapshot,
                metrics: metrics,
                palette: palette,
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    try {
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;

      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('No se pudo preparar el lienzo de captura PNG.');
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (byteData == null) {
          throw StateError('No se pudieron generar los bytes PNG.');
        }
        return byteData.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      entry.remove();
    }
  }

  /// Exporta el horario completo a PNG HD y lo guarda o comparte segun la plataforma.
  static Future<void> exportSchedulePng(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pngBytes = await captureSchedulePngBytes(
        context,
        snapshot: snapshot,
        metrics: metrics,
      );
      final delivery = ref.read(exportDeliveryServiceProvider);
      final outcome = await delivery.deliverPng(
        pngBytes,
        suggestedFileName: 'horario_escolar.png',
      );
      if (!context.mounted) return;
      if (outcome.completed) {
        messenger.showSnackBar(SnackBar(content: Text(outcome.message)));
      }
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo exportar la imagen: $err')),
      );
    }
  }

  /// Muestra opciones para imprimir/previsualizar o guardar el horario en PDF (1 hoja).
  static Future<void> exportSchedulePdf(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
  }) async {
    await _runPdfExportMenu(
      context,
      ref,
      title: 'Exportar Horario en PDF',
      documentName: 'Horario_${snapshot.settings.term}',
      fileName: 'horario_escolar.pdf',
      initialFormat: PdfPageFormat.letter.landscape,
      buildBytes: (format) => SchedulePdfGenerator.buildSchedulePdfBytes(
        snapshot,
        metrics,
        format: format,
      ),
    );
  }

  /// Exporta el catalogo completo de materias y grupos a PDF.
  static Future<void> exportCatalogReportPdf(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
  }) async {
    await _runPdfExportMenu(
      context,
      ref,
      title: 'Reporte Completo de Materias (PDF)',
      documentName: 'Catalogo_${snapshot.settings.term}',
      fileName: 'catalogo_materias.pdf',
      initialFormat: PdfPageFormat.letter,
      buildBytes: (format) => SchedulePdfGenerator.buildCatalogReportPdfBytes(
        snapshot,
        format: format,
      ),
    );
  }

  static Future<void> _runPdfExportMenu(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String documentName,
    required String fileName,
    required PdfPageFormat initialFormat,
    required Future<Uint8List> Function(PdfPageFormat format) buildBytes,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final action = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: const Text(
          'Elige si deseas abrir la vista previa de impresion del sistema o guardar/compartir directamente el archivo PDF.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancelar'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(dialogCtx).pop('save'),
            icon: const Icon(Icons.download_outlined, size: 18),
            label: const Text('Guardar / Compartir'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogCtx).pop('preview'),
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Vista previa / Imprimir'),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;

    final delivery = ref.read(exportDeliveryServiceProvider);
    try {
      if (action == 'preview') {
        final outcome = await delivery.previewAndPrintPdf(
          onLayout: buildBytes,
          initialFormat: initialFormat,
          documentName: documentName,
        );
        if (!context.mounted) return;
        if (outcome.completed) {
          messenger.showSnackBar(SnackBar(content: Text(outcome.message)));
        }
      } else {
        final pdfBytes = await buildBytes(initialFormat);
        final outcome = await delivery.saveOrSharePdf(
          pdfBytes,
          suggestedFileName: fileName,
        );
        if (!context.mounted) return;
        if (outcome.completed) {
          messenger.showSnackBar(SnackBar(content: Text(outcome.message)));
        }
      }
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Error al generar el PDF: $err')),
      );
    }
  }
}
