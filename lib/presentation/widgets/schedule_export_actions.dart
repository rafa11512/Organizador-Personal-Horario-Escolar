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
import 'package:horario_escolar/presentation/widgets/app_notifications.dart';
import 'package:horario_escolar/presentation/widgets/schedule_slot_block_card.dart';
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
    final canvasWidth = (timeColWidth + activeDays.length * dayColWidth + 34)
        .clamp(760.0, 1400.0);
    final actualDayWidth =
        (canvasWidth - 34 - timeColWidth) / activeDays.length;
    final bodyHeight = totalHours * hourHeight;

    final selectedEntries = ScheduleCalculator.getSelectedGroups(
      snapshot,
    ).map((e) => (subject: e.subject, group: e.group)).toList(growable: false);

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
                        if (snapshot.settings.gridStyle == 'dots')
                          Positioned.fill(
                            child: CustomPaint(
                              painter: DotGridPainter(
                                dotColor: palette.borderLight.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                            ),
                          ),
                        for (var h = 0; h < totalHours; h++) ...[
                          Positioned(
                            top: h * hourHeight,
                            left: 0,
                            right: 0,
                            height: hourHeight,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: palette.borderColor,
                                  ),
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
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: (h * hourHeight) + (hourHeight / 2),
                            left: timeColWidth,
                            right: 0,
                            height: 1,
                            child: ColoredBox(
                              color: palette.borderColor.withValues(
                                alpha: snapshot.settings.gridStyle == 'dots'
                                    ? 0.12
                                    : 0.35,
                              ),
                            ),
                          ),
                        ],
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

      final baseColor = parseHexColor(placed.subject.colorHex);
      final startStr = TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
      final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);
      final visibleHeight = bounds.height;

      blocks.add(
        Positioned(
          top: bounds.top,
          left: bounds.left,
          width: bounds.width,
          height: visibleHeight,
          child: ScheduleSlotBlockCard(
            title: placed.subject.name,
            timeAndGroup: '$startStr-$endStr | Gpo ${placed.group.groupCode}',
            classroom: placed.group.classroom,
            baseColor: baseColor,
            gridStyle: snapshot.settings.gridStyle,
            visibleHeight: visibleHeight,
            hasCollision: placed.hasCollision,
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

  static bool _capturingPng = false;

  static String _sanitizeDocumentName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]+'), '_')
        .replaceAll(RegExp(r'\s+'), '_');
    return cleaned.isEmpty ? 'Documento' : cleaned;
  }

  /// Renderiza el horario completo fuera de pantalla y devuelve los bytes PNG.
  static Future<Uint8List> captureSchedulePngBytes(
    BuildContext context, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
    double pixelRatio = 2.5,
  }) async {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final overlay = Overlay.of(context);
    final boundaryKey = GlobalKey();

    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -20000,
        top: 0,
        child: IgnorePointer(
          child: MediaQuery(
            data: media.copyWith(textScaler: const TextScaler.linear(1.0)),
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
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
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

  /// Muestra una vista previa flotante del horario en PNG con opcion de guardar o cancelar.
  static Future<void> exportSchedulePng(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
  }) async {
    if (_capturingPng) return;
    _capturingPng = true;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pngBytes = await captureSchedulePngBytes(
        context,
        snapshot: snapshot,
        metrics: metrics,
      );
      if (!context.mounted) return;

      final shouldSave = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => _ExportPreviewModalShell(
          title: 'Vista previa de imagen (PNG)',
          icon: Icons.image_outlined,
          previewChild: InteractiveViewer(
            minScale: 0.5,
            maxScale: 3.0,
            child: Image.memory(pngBytes, fit: BoxFit.contain),
          ),
          actions: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Cancelar'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Guardar'),
            ),
          ],
        ),
      );
      if (shouldSave != true || !context.mounted) return;

      final delivery = ref.read(exportDeliveryServiceProvider);
      final outcome = await delivery.deliverPng(
        pngBytes,
        suggestedFileName: 'horario_escolar.png',
      );
      if (!context.mounted) return;
      if (outcome.completed) {
        showSuccessNotification(context, outcome.message);
      }
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo exportar la imagen: $err')),
      );
    } finally {
      _capturingPng = false;
    }
  }

  /// Abre vista previa flotante del horario en PDF (1 hoja) con guardar/imprimir.
  static Future<void> exportSchedulePdf(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
    required ScheduleMetrics metrics,
  }) async {
    await _runPdfExportMenu(
      context,
      ref,
      title: 'Vista previa - Horario Escolar (PDF)',
      documentName: _sanitizeDocumentName('Horario_${snapshot.settings.term}'),
      fileName: 'horario_escolar.pdf',
      initialFormat: PdfPageFormat.letter.landscape,
      buildBytes: (format) => SchedulePdfGenerator.buildSchedulePdfBytes(
        snapshot,
        metrics,
        format: format,
      ),
    );
  }

  /// Abre vista previa flotante del catalogo completo de materias y grupos en PDF.
  static Future<void> exportCatalogReportPdf(
    BuildContext context,
    WidgetRef ref, {
    required ScheduleSnapshot snapshot,
  }) async {
    await _runPdfExportMenu(
      context,
      ref,
      title: 'Vista previa - Reporte de Materias (PDF)',
      documentName: _sanitizeDocumentName('Catalogo_${snapshot.settings.term}'),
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
    final delivery = ref.read(exportDeliveryServiceProvider);

    final resultMessage = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => _PdfPreviewModal(
        title: title,
        documentName: documentName,
        fileName: fileName,
        initialFormat: initialFormat,
        buildBytes: buildBytes,
        delivery: delivery,
        onError: (err) {
          if (!context.mounted) return;
          messenger.showSnackBar(
            SnackBar(content: Text('Error al generar el PDF: $err')),
          );
        },
      ),
    );
    if (!context.mounted || resultMessage == null) return;
    showSuccessNotification(context, resultMessage);
  }
}

class _ExportPreviewModalShell extends StatelessWidget {
  const _ExportPreviewModalShell({
    required this.title,
    required this.icon,
    required this.previewChild,
    required this.actions,
    this.errorMessage,
  });

  final String title;
  final IconData icon;
  final Widget previewChild;
  final List<Widget> actions;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 640;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 36,
        vertical: 20,
      ),
      backgroundColor: palette.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 940,
          maxHeight: size.height * 0.86,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
              decoration: BoxDecoration(
                color: palette.sidebarBg,
                border: Border(bottom: BorderSide(color: palette.borderColor)),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: palette.accentPrimary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textMain,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.bgPrimary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: previewChild,
              ),
            ),
            if (errorMessage != null)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: palette.dangerLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.dangerBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: palette.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.textMain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: palette.bgSecondary,
                border: Border(top: BorderSide(color: palette.borderColor)),
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfPreviewModal extends StatefulWidget {
  const _PdfPreviewModal({
    required this.title,
    required this.documentName,
    required this.fileName,
    required this.initialFormat,
    required this.buildBytes,
    required this.delivery,
    required this.onError,
  });

  final String title;
  final String documentName;
  final String fileName;
  final PdfPageFormat initialFormat;
  final Future<Uint8List> Function(PdfPageFormat format) buildBytes;
  final dynamic delivery;
  final void Function(Object err) onError;

  @override
  State<_PdfPreviewModal> createState() => _PdfPreviewModalState();
}

class _PdfPreviewModalState extends State<_PdfPreviewModal> {
  bool _busy = false;
  String? _inlineError;
  PdfPageFormat? _cachedFormat;
  Future<Uint8List>? _cachedFuture;

  Future<Uint8List> _loadPdfBytes(PdfPageFormat format) {
    if (_cachedFuture != null && _cachedFormat == format) {
      return _cachedFuture!;
    }
    _cachedFormat = format;
    late final Future<Uint8List> future;
    future = widget.buildBytes(format).catchError((Object err, StackTrace st) {
      if (identical(_cachedFuture, future)) {
        _cachedFuture = null;
        _cachedFormat = null;
      }
      Error.throwWithStackTrace(err, st);
    });
    _cachedFuture = future;
    return future;
  }

  Future<void> _handleSave() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _inlineError = null;
    });
    try {
      final pdfBytes = await _loadPdfBytes(widget.initialFormat);
      final outcome = await widget.delivery.saveOrSharePdf(
        pdfBytes,
        suggestedFileName: widget.fileName,
      );
      if (!mounted) return;
      if (outcome.completed) {
        Navigator.of(context).pop(outcome.message as String);
        return;
      }
      setState(() => _busy = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _inlineError = 'Error al generar o guardar el PDF: $err';
      });
      widget.onError(err);
    }
  }

  Future<void> _handlePrint() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _inlineError = null;
    });
    try {
      final outcome = await widget.delivery.previewAndPrintPdf(
        onLayout: _loadPdfBytes,
        initialFormat: widget.initialFormat,
        documentName: widget.documentName,
      );
      if (!mounted) return;
      if (outcome.completed) {
        Navigator.of(context).pop(outcome.message as String);
        return;
      }
      setState(() => _busy = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _inlineError = 'Error al imprimir el PDF: $err';
      });
      widget.onError(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _ExportPreviewModalShell(
      title: widget.title,
      icon: Icons.picture_as_pdf_outlined,
      errorMessage: _inlineError,
      previewChild:
          widget.delivery.buildPdfPreviewWidget(
                onLayout: _loadPdfBytes,
                initialFormat: widget.initialFormat,
                documentName: widget.documentName,
              )
              as Widget,
      actions: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
          ),
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded, size: 18),
          label: const Text('Cancelar'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : _handlePrint,
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Imprimir'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
          ),
          onPressed: _busy ? null : _handleSave,
          icon: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.download_rounded, size: 18),
          label: const Text('Guardar PDF'),
        ),
      ],
    );
  }
}
