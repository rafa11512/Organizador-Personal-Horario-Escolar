import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/data/export/schedule_pdf_generator.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';

void main() {
  group('SchedulePdfGenerator', () {
    late ScheduleSnapshot sampleSnapshot;
    late ByteData regularFont;
    late ByteData boldFont;

    setUpAll(() async {
      final rawSeed = await File('assets/initial_data.json').readAsString();
      sampleSnapshot = JsonBackupService.parseAndValidate(rawSeed);
      regularFont = ByteData.sublistView(
        await File('assets/fonts/Roboto-Regular.ttf').readAsBytes(),
      );
      boldFont = ByteData.sublistView(
        await File('assets/fonts/Roboto-Bold.ttf').readAsBytes(),
      );
    });

    test('genera PDF de horario de 1 hoja con fuente Roboto Unicode', () async {
      final theme = await SchedulePdfGenerator.loadPdfTheme(
        regularFontBytes: regularFont,
        boldFontBytes: boldFont,
      );
      final metrics = ScheduleCalculator.calculateMetrics(sampleSnapshot);

      final bytes = await SchedulePdfGenerator.buildSchedulePdfBytes(
        sampleSnapshot,
        metrics,
        themeOverride: theme,
      );

      expect(bytes.length, greaterThan(1000));
      expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    });

    test('genera PDF de horario sin error cuando hay empalmes o sin materias', () async {
      final theme = await SchedulePdfGenerator.loadPdfTheme(
        regularFontBytes: regularFont,
        boldFontBytes: boldFont,
      );

      final emptySnapshot = ScheduleSnapshot(
        settings: sampleSnapshot.settings,
        subjects: const [],
        drafts: const [
          DraftModel(
            id: 'draft-1',
            name: 'Vacio',
            sortOrder: 0,
            selectedGroupIds: [],
          ),
        ],
      );
      final emptyMetrics = ScheduleCalculator.calculateMetrics(emptySnapshot);

      final bytes = await SchedulePdfGenerator.buildSchedulePdfBytes(
        emptySnapshot,
        emptyMetrics,
        themeOverride: theme,
      );

      expect(bytes.length, greaterThan(500));
      expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    });

    test('genera PDF del catalogo completo de materias y grupos', () async {
      final theme = await SchedulePdfGenerator.loadPdfTheme(
        regularFontBytes: regularFont,
        boldFontBytes: boldFont,
      );

      final bytes = await SchedulePdfGenerator.buildCatalogReportPdfBytes(
        sampleSnapshot,
        themeOverride: theme,
      );

      expect(bytes.length, greaterThan(1000));
      expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    });
  });
}
