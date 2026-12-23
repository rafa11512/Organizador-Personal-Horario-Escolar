import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter/services.dart' show rootBundle;
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/domain/services/timetable_layout_engine.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generador nativo de reportes PDF (horario en 1 hoja y catalogo completo).
class SchedulePdfGenerator {
  SchedulePdfGenerator._();

  /// Carga el tema tipografico Roboto desde assets (100% offline) o usa
  /// Helvetica como respaldo en entornos sin bundle de assets.
  static Future<pw.ThemeData> loadPdfTheme({
    ByteData? regularFontBytes,
    ByteData? boldFontBytes,
  }) async {
    try {
      final reg = regularFontBytes ??
          await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
      final bold = boldFontBytes ??
          await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
      final ttfRegular = pw.Font.ttf(reg);
      final ttfBold = pw.Font.ttf(bold);
      return pw.ThemeData.withFont(base: ttfRegular, bold: ttfBold);
    } catch (_) {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      );
    }
  }

  /// Genera un PDF de 1 hoja con la cuadricula semanal y el resumen de carga.
  static Future<Uint8List> buildSchedulePdfBytes(
    ScheduleSnapshot snapshot,
    ScheduleMetrics metrics, {
    PdfPageFormat format = PdfPageFormat.letter,
    pw.ThemeData? themeOverride,
  }) async {
    final landscapeFormat = format.landscape;
    final theme = themeOverride ?? await loadPdfTheme();
    final doc = pw.Document(
      theme: theme,
      title: 'Horario Escolar - ${snapshot.settings.term}',
      author: 'Organizador de Horario Escolar',
    );

    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final startHour = snapshot.settings.startHour;
    final endHour = snapshot.settings.endHour < startHour
        ? startHour
        : snapshot.settings.endHour;
    final totalHours = (endHour - startHour) + 1;

    final selectedEntries = ScheduleCalculator.getSelectedGroups(snapshot);
    final selectedPairs = selectedEntries
        .map((e) => (subject: e.subject, group: e.group))
        .toList(growable: false);

    const pageMargin = 22.0;
    final usableWidth = landscapeFormat.availableWidth > 0
        ? landscapeFormat.availableWidth
        : landscapeFormat.width - (pageMargin * 2);
    final usableHeight = landscapeFormat.availableHeight > 0
        ? landscapeFormat.availableHeight
        : landscapeFormat.height - (pageMargin * 2);

    const headerSectionHeight = 52.0;
    const footerSectionHeight = 52.0;
    const dayHeaderHeight = 22.0;
    const timeColWidth = 42.0;

    final gridBodyHeight = (usableHeight -
            headerSectionHeight -
            footerSectionHeight -
            dayHeaderHeight -
            16)
        .clamp(160.0, 520.0);
    final hourHeight = gridBodyHeight / totalHours;
    final dayWidth = (usableWidth - timeColWidth) / activeDays.length;

    doc.addPage(
      pw.Page(
        pageFormat: landscapeFormat,
        margin: const pw.EdgeInsets.all(pageMargin),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _buildScheduleHeader(snapshot, metrics, headerSectionHeight),
              pw.SizedBox(height: 6),
              // Cabecera de dias
              pw.Container(
                height: dayHeaderHeight,
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#e0f2fe'),
                  border: pw.Border.all(
                    color: PdfColor.fromHex('#94a3b8'),
                    width: 0.8,
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Container(
                      width: timeColWidth,
                      alignment: pw.Alignment.center,
                      child: pw.Text(
                        'Hora',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#0c4a6e'),
                        ),
                      ),
                    ),
                    for (final day in activeDays)
                      pw.Container(
                        width: dayWidth,
                        alignment: pw.Alignment.center,
                        decoration: pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(
                              color: PdfColor.fromHex('#94a3b8'),
                              width: 0.6,
                            ),
                          ),
                        ),
                        child: pw.Text(
                          day,
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColor.fromHex('#0c4a6e'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Cuerpo de la cuadricula
              pw.Container(
                height: gridBodyHeight,
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    left: pw.BorderSide(
                      color: PdfColor.fromHex('#94a3b8'),
                      width: 0.8,
                    ),
                    right: pw.BorderSide(
                      color: PdfColor.fromHex('#94a3b8'),
                      width: 0.8,
                    ),
                    bottom: pw.BorderSide(
                      color: PdfColor.fromHex('#94a3b8'),
                      width: 0.8,
                    ),
                  ),
                ),
                child: pw.Stack(
                  children: [
                    for (var h = 0; h < totalHours; h++)
                      pw.Positioned(
                        top: h * hourHeight,
                        left: 0,
                        right: 0,
                        child: pw.Container(
                          height: hourHeight,
                          decoration: pw.BoxDecoration(
                            border: pw.Border(
                              bottom: pw.BorderSide(
                                color: PdfColor.fromHex('#cbd5e1'),
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: timeColWidth,
                                padding: const pw.EdgeInsets.only(top: 3),
                                alignment: pw.Alignment.topCenter,
                                child: pw.Text(
                                  '${(startHour + h).toString().padLeft(2, '0')}:00',
                                  style: pw.TextStyle(
                                    fontSize: 7.5,
                                    color: PdfColor.fromHex('#475569'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    for (var dIdx = 0; dIdx < activeDays.length; dIdx++)
                      pw.Positioned(
                        top: 0,
                        left: timeColWidth + dIdx * dayWidth,
                        child: pw.Container(
                          width: dayWidth,
                          height: gridBodyHeight,
                          decoration: pw.BoxDecoration(
                            border: pw.Border(
                              left: pw.BorderSide(
                                color: PdfColor.fromHex('#cbd5e1'),
                                width: 0.6,
                              ),
                            ),
                          ),
                          child: pw.ClipRect(
                            child: pw.Stack(
                              children: _buildPdfDayBlocks(
                                day: activeDays[dIdx],
                                dayWidth: dayWidth,
                                startHour: startHour,
                                endHour: endHour,
                                hourHeight: hourHeight,
                                selectedPairs: selectedPairs,
                                collidingGroupIds: metrics.collidingGroupIds,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),
              _buildSelectedFooter(selectedEntries, footerSectionHeight),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildScheduleHeader(
    ScheduleSnapshot snapshot,
    ScheduleMetrics metrics,
    double height,
  ) {
    final draftName = snapshot.activeDraft?.name ?? 'Principal';
    final gapLabel =
        '${metrics.gapHours.toStringAsFixed(metrics.gapHours % 1 == 0 ? 0 : 1)}h libres';

    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#f1f5f9'),
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColor.fromHex('#cbd5e1'), width: 0.8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'Horario Escolar - ${snapshot.settings.term}',
                  maxLines: 1,
                  style: pw.TextStyle(
                    fontSize: 13.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#0f172a'),
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Borrador: $draftName',
                  maxLines: 1,
                  style: pw.TextStyle(
                    fontSize: 9,
                    color: PdfColor.fromHex('#475569'),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Wrap(
            spacing: 8,
            children: [
              _pdfPill('${metrics.selectedSubjectsCount} materias'),
              _pdfPill('${metrics.totalCredits} creditos'),
              _pdfPill('${metrics.totalHoursPerWeek} hrs/sem'),
              _pdfPill(gapLabel),
              _pdfPill(
                metrics.hasCollisions ? 'Con empalmes' : 'Sin empalmes',
                bgHex: metrics.hasCollisions ? '#fee2e2' : '#dcfce7',
                textHex: metrics.hasCollisions ? '#991b1b' : '#166534',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfPill(
    String text, {
    String bgHex = '#e2e8f0',
    String textHex = '#1e293b',
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex(bgHex),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex(textHex),
        ),
      ),
    );
  }

  static List<pw.Widget> _buildPdfDayBlocks({
    required String day,
    required double dayWidth,
    required int startHour,
    required int endHour,
    required double hourHeight,
    required List<({SubjectModel subject, SubjectGroupModel group})>
        selectedPairs,
    required Set<String> collidingGroupIds,
  }) {
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedPairs,
      collidingGroupIds: collidingGroupIds,
    );

    final widgets = <pw.Widget>[];

    for (final placed in placedSlots) {
      final bounds = TimetableLayoutEngine.computeBlockBounds(
        placed: placed,
        columnWidth: dayWidth,
        startHour: startHour,
        endHour: endHour,
        hourHeight: hourHeight,
        horizontalInset: 1.5,
        verticalGap: 1.5,
        minBlockHeight: 14.0,
        minVisibleHeight: 6.0,
        minBlockWidth: 12.0,
      );
      if (bounds == null) continue;

      final bgColor = _toPdfColor(placed.subject.colorHex);
      final textColor = _contrastPdfText(placed.subject.colorHex);
      final startStr =
          TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
      final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);
      final visibleHeight = bounds.height;

      widgets.add(
        pw.Positioned(
          top: bounds.top,
          left: bounds.left,
          child: pw.Container(
            width: bounds.width,
            height: visibleHeight,
            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: pw.BoxDecoration(
              color: bgColor,
              borderRadius: pw.BorderRadius.circular(3.5),
              border: placed.hasCollision
                  ? pw.Border.all(color: PdfColor.fromHex('#dc2626'), width: 1.4)
                  : null,
            ),
            child: pw.ClipRect(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    placed.subject.name,
                    maxLines: 1,
                    style: pw.TextStyle(
                      fontSize: 7.5,
                      fontWeight: pw.FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  if (visibleHeight >= 18)
                    pw.Text(
                      '$startStr-$endStr | Gpo ${placed.group.groupCode}',
                      maxLines: 1,
                      style: pw.TextStyle(fontSize: 6.5, color: textColor),
                    ),
                  if (visibleHeight >= 28 &&
                      placed.group.classroom.isNotEmpty)
                    pw.Text(
                      placed.group.classroom,
                      maxLines: 1,
                      style: pw.TextStyle(fontSize: 6.2, color: textColor),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  static pw.Widget _buildSelectedFooter(
    List<SelectedGroupEntry> selectedEntries,
    double maxHeight,
  ) {
    if (selectedEntries.isEmpty) {
      return pw.SizedBox(
        height: maxHeight,
        child: pw.Text(
          'No hay grupos seleccionados en este borrador.',
          style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#64748b')),
        ),
      );
    }

    return pw.Container(
      constraints: pw.BoxConstraints(maxHeight: maxHeight),
      child: pw.ClipRect(
        child: pw.Wrap(
          spacing: 8,
          runSpacing: 4,
          children: selectedEntries.map((entry) {
          final prof = entry.group.professor.isEmpty
              ? ''
              : ' - ${entry.group.professor}';
          return pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#f8fafc'),
              border: pw.Border.all(
                color: PdfColor.fromHex('#cbd5e1'),
                width: 0.6,
              ),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Row(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Container(
                  width: 6,
                  height: 6,
                  decoration: pw.BoxDecoration(
                    color: _toPdfColor(entry.subject.colorHex),
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.SizedBox(width: 4),
                pw.Text(
                  '${entry.subject.name} (Gpo ${entry.group.groupCode}$prof)',
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    color: PdfColor.fromHex('#1e293b'),
                  ),
                ),
              ],
            ),
          );
        }).toList(growable: false),
        ),
      ),
    );
  }

  /// Genera un reporte PDF completo del catalogo de materias y grupos.
  static Future<Uint8List> buildCatalogReportPdfBytes(
    ScheduleSnapshot snapshot, {
    PdfPageFormat format = PdfPageFormat.letter,
    pw.ThemeData? themeOverride,
  }) async {
    final theme = themeOverride ?? await loadPdfTheme();
    final doc = pw.Document(
      theme: theme,
      title: 'Catalogo de Materias - ${snapshot.settings.term}',
      author: 'Organizador de Horario Escolar',
    );
    final selectedSet = snapshot.selectedGroupIds.toSet();

    doc.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 12),
          padding: const pw.EdgeInsets.only(bottom: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: PdfColor.fromHex('#cbd5e1'),
                width: 0.8,
              ),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Catalogo de Materias - ${snapshot.settings.term}',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0f172a'),
                ),
              ),
              pw.Text(
                'Pagina ${ctx.pageNumber} de ${ctx.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromHex('#64748b'),
                ),
              ),
            ],
          ),
        ),
        build: (ctx) {
          if (snapshot.subjects.isEmpty) {
            return [
              pw.Text(
                'No hay materias registradas en la base de datos.',
                style: pw.TextStyle(
                  fontSize: 11,
                  color: PdfColor.fromHex('#475569'),
                ),
              ),
            ];
          }

          return [
            for (final subject in snapshot.subjects) ...[
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(
                    color: PdfColor.fromHex('#cbd5e1'),
                    width: 0.8,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Row(
                            children: [
                              pw.Container(
                                width: 10,
                                height: 10,
                                decoration: pw.BoxDecoration(
                                  color: _toPdfColor(subject.colorHex),
                                  shape: pw.BoxShape.circle,
                                ),
                              ),
                              pw.SizedBox(width: 6),
                              pw.Expanded(
                                child: pw.Text(
                                  subject.name,
                                  style: pw.TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 8),
                        pw.Text(
                          '${subject.code.isEmpty ? "Sin clave" : subject.code} | ${subject.credits} cred. | ${subject.hoursPerWeek} hrs/sem',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfColor.fromHex('#475569'),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    if (subject.groups.isEmpty)
                      pw.Text(
                        'Sin grupos registrados.',
                        style: pw.TextStyle(
                          fontSize: 9,
                          color: PdfColor.fromHex('#64748b'),
                        ),
                      )
                    else
                      pw.TableHelper.fromTextArray(
                        headerStyle: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        cellStyle: const pw.TextStyle(fontSize: 8),
                        headerDecoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#f1f5f9'),
                        ),
                        headers: const [
                          'Grupo',
                          'Estado',
                          'Profesor',
                          'Calif.',
                          'Aula',
                          'Horario',
                        ],
                        data: subject.groups.map((g) {
                          final scheduleStr = g.schedule.isEmpty
                              ? 'Sin horario'
                              : g.schedule
                                  .map(
                                    (s) =>
                                        '${s.day} ${TimeUtils.formatMinutesToTime(s.startMinutes)}-${TimeUtils.formatMinutesToTime(s.endMinutes)}',
                                  )
                                  .join(', ');
                          return [
                            g.groupCode,
                            selectedSet.contains(g.id) ? 'Activo' : 'Inactivo',
                            g.professor.isEmpty ? '-' : g.professor,
                            g.professorRating > 0
                                ? g.professorRating.toStringAsFixed(1)
                                : '-',
                            g.classroom.isEmpty ? '-' : g.classroom,
                            scheduleStr,
                          ];
                        }).toList(growable: false),
                      ),
                  ],
                ),
              ),
            ],
          ];
        },
      ),
    );

    return doc.save();
  }

  static PdfColor _toPdfColor(String hexColor) {
    final c = parseHexColor(hexColor);
    return PdfColor(c.r, c.g, c.b);
  }

  static PdfColor _contrastPdfText(String hexColor) {
    final bg = parseHexColor(hexColor);
    final fg = contrastForegroundFor(bg);
    return fg == const Color(0xFF0F172A) ? PdfColors.black : PdfColors.white;
  }
}
