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

    test('genera PDF sin desbordar cuando hay bloques fuera del rango horario y muchas materias', () async {
      final theme = await SchedulePdfGenerator.loadPdfTheme(
        regularFontBytes: regularFont,
        boldFontBytes: boldFont,
      );

      final subjects = List.generate(12, (idx) {
        final subId = 'sub-$idx';
        final grpId = 'grp-$idx';
        return SubjectModel(
          id: subId,
          code: 'COD-$idx',
          name: 'Materia Extendida Numero $idx',
          colorHex: '#0ea5e9',
          credits: 5,
          hoursPerWeek: 4,
          groups: [
            SubjectGroupModel(
              id: grpId,
              subjectId: subId,
              groupCode: 'A',
              classroom: 'Lab-$idx',
              professor: 'Docente $idx',
              professorRating: 4.5,
              professorDifficulty: 'Media',
              tags: const [],
              review: '',
              schedule: idx == 0
                  ? const [
                      ScheduleSlotModel(
                        id: 's-early',
                        day: 'Lun',
                        startMinutes: 405, // 06:45 (antes de startHour=8)
                        endMinutes: 482, // 08:02 (solo 2 min visibles)
                      ),
                      ScheduleSlotModel(
                        id: 's-late',
                        day: 'Mar',
                        startMinutes: 1170, // 19:30 (despues de endHour=18)
                        endMinutes: 1320, // 22:00
                      ),
                    ]
                  : const [],
            ),
          ],
        );
      });

      final crowdedSnapshot = ScheduleSnapshot(
        settings: sampleSnapshot.settings.copyWith(startHour: 8, endHour: 18),
        subjects: subjects,
        drafts: [
          DraftModel(
            id: 'draft-1',
            name: 'Cargado',
            sortOrder: 0,
            selectedGroupIds: subjects.map((s) => s.groups.first.id).toList(),
          ),
        ],
      );
      final metrics = ScheduleCalculator.calculateMetrics(crowdedSnapshot);

      final bytes = await SchedulePdfGenerator.buildSchedulePdfBytes(
        crowdedSnapshot,
        metrics,
        themeOverride: theme,
      );

      expect(bytes.length, greaterThan(1000));
      expect(ascii.decode(bytes.take(5).toList()), '%PDF-');

      final catalogSnapshot = ScheduleSnapshot(
        settings: crowdedSnapshot.settings.copyWith(
          term: 'Semestre Extendido de Ingenieria en Sistemas Computacionales',
        ),
        subjects: [
          crowdedSnapshot.subjects.first.copyWith(
            name:
                'Desarrollo Avanzado de Aplicaciones Multiplataforma y Arquitectura Limpia',
          ),
          ...crowdedSnapshot.subjects.skip(1),
        ],
        drafts: crowdedSnapshot.drafts,
      );
      final catalogBytes = await SchedulePdfGenerator.buildCatalogReportPdfBytes(
        catalogSnapshot,
        themeOverride: theme,
      );
      expect(catalogBytes.length, greaterThan(1000));
      expect(ascii.decode(catalogBytes.take(5).toList()), '%PDF-');
    });

    test('buildCatalogReportPdfBytes divide en varias paginas una materia con muchos grupos', () async {
      final theme = await SchedulePdfGenerator.loadPdfTheme(
        regularFontBytes: regularFont,
        boldFontBytes: boldFont,
      );

      final manyGroups = List.generate(
        26,
        (idx) => SubjectGroupModel(
          id: 'grp-many-$idx',
          subjectId: 'sub-many',
          groupCode: 'G${idx + 1}',
          classroom: 'Edificio B Salon ${100 + idx}',
          professor: 'Profesor Titular Numero ${idx + 1}',
          professorRating: 4.5,
          professorDifficulty: 'Media',
          tags: const ['Teoria', 'Practicas'],
          review: '',
          schedule: const [
            ScheduleSlotModel(
              id: 'slot-a',
              day: 'Lun',
              startMinutes: 420,
              endMinutes: 540,
            ),
            ScheduleSlotModel(
              id: 'slot-b',
              day: 'Mie',
              startMinutes: 420,
              endMinutes: 540,
            ),
          ],
        ),
      );

      final multiPageSnapshot = ScheduleSnapshot(
        settings: sampleSnapshot.settings,
        subjects: [
          SubjectModel(
            id: 'sub-many',
            code: 'MULT-1',
            name: 'Materia con Oferta Masiva',
            colorHex: '#0ea5e9',
            credits: 6,
            hoursPerWeek: 4,
            groups: manyGroups,
          ),
        ],
        drafts: sampleSnapshot.drafts,
      );

      final bytes = await SchedulePdfGenerator.buildCatalogReportPdfBytes(
        multiPageSnapshot,
        themeOverride: theme,
      );
      expect(bytes.length, greaterThan(1500));
      expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    });
  });
}
