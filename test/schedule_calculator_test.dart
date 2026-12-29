import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';

void main() {
  group('ScheduleCalculator', () {
    const settings = AppSettingsModel(
      term: '2026-1',
      theme: 'dark',
      gridStyle: 'glass',
      startHour: 7,
      endHour: 20,
      activeDays: ['Lun', 'Mar', 'Mie'],
      activeDraftId: 'draft-1',
    );

    const subjectA = SubjectModel(
      id: 'sub-1',
      code: 'MAT-101',
      name: 'Calculo',
      colorHex: '#0ea5e9',
      credits: 6,
      hoursPerWeek: 4,
      groups: [
        SubjectGroupModel(
          id: 'grp-1',
          subjectId: 'sub-1',
          groupCode: 'A',
          classroom: 'A1',
          professor: 'Profe Uno',
          professorRating: 4.5,
          professorDifficulty: 'Media',
          tags: ['Matutino'],
          review: '',
          schedule: [
            ScheduleSlotModel(
              id: 's1',
              day: 'Lun',
              startMinutes: 480, // 08:00
              endMinutes: 600, // 10:00
            ),
            ScheduleSlotModel(
              id: 's2',
              day: 'Sab', // dia inactivo
              startMinutes: 480,
              endMinutes: 600,
            ),
          ],
        ),
      ],
    );

    const subjectB = SubjectModel(
      id: 'sub-2',
      code: 'PRO-201',
      name: 'Programacion',
      colorHex: '#22c55e',
      credits: 8,
      hoursPerWeek: 4,
      groups: [
        SubjectGroupModel(
          id: 'grp-2',
          subjectId: 'sub-2',
          groupCode: 'B',
          classroom: 'Lab 2',
          professor: 'Profe Dos',
          professorRating: 3.5,
          professorDifficulty: 'Alta',
          tags: ['Practica'],
          review: '',
          schedule: [
            ScheduleSlotModel(
              id: 's3',
              day: 'Lun',
              startMinutes: 720, // 12:00 (2 hrs libres tras 10:00)
              endMinutes: 840, // 14:00
            ),
          ],
        ),
        SubjectGroupModel(
          id: 'grp-2-clash',
          subjectId: 'sub-2',
          groupCode: 'C',
          classroom: 'Lab 3',
          professor: 'Profe Tres',
          professorRating: 0.0, // sin calificar
          professorDifficulty: '',
          tags: [],
          review: '',
          schedule: [
            ScheduleSlotModel(
              id: 's4',
              day: 'Lun',
              startMinutes: 540, // 09:00 -> choca con 08:00-10:00
              endMinutes: 660, // 11:00
            ),
          ],
        ),
      ],
    );

    test('calcula creditos, horas muertas y promedio sin empalmes', () {
      const snapshot = ScheduleSnapshot(
        settings: settings,
        subjects: [subjectA, subjectB],
        drafts: [
          DraftModel(
            id: 'draft-1',
            name: 'Opcion A',
            sortOrder: 0,
            selectedGroupIds: ['grp-1', 'grp-2'],
          ),
        ],
      );

      final metrics = ScheduleCalculator.calculateMetrics(snapshot);
      expect(metrics.selectedSubjectsCount, 2);
      expect(metrics.selectedGroupsCount, 2);
      expect(metrics.totalCredits, 14);
      expect(metrics.totalHoursPerWeek, 8);
      expect(metrics.scheduledHoursPerWeek, 6.0);
      expect(metrics.averageProfessorRating, 4.0);
      expect(metrics.gapHours, 2.0);
      expect(metrics.hasCollisions, isFalse);
      expect(metrics.collidingGroupIds, isEmpty);
    });

    test('detecta empalmes y fusiona intervalos traslapados en horas muertas', () {
      const snapshot = ScheduleSnapshot(
        settings: settings,
        subjects: [subjectA, subjectB],
        drafts: [
          DraftModel(
            id: 'draft-1',
            name: 'Opcion B',
            sortOrder: 0,
            selectedGroupIds: ['grp-1', 'grp-2-clash', 'grp-2'],
          ),
        ],
      );

      final metrics = ScheduleCalculator.calculateMetrics(snapshot);
      expect(metrics.hasCollisions, isTrue);
      expect(metrics.collidingGroupIds, {'grp-1', 'grp-2-clash'});
      // grp-1 (08:00-10:00) y grp-2-clash (09:00-11:00) se fusionan a 08:00-11:00;
      // entre 11:00 y 12:00 de grp-2 hay exactamente 1 hora muerta.
      expect(metrics.gapHours, 1.0);
      // grp-2-clash tiene rating 0.0 y no debe bajar el promedio de los calificados.
      expect(metrics.averageProfessorRating, 4.0);
    });

    test('calcula rango horario, metricas por borrador y diferencias de grupos', () {
      const draftA = DraftModel(
        id: 'draft-1',
        name: 'Opcion A',
        sortOrder: 0,
        selectedGroupIds: ['grp-1', 'grp-2'],
      );
      const draftB = DraftModel(
        id: 'draft-2',
        name: 'Opcion B',
        sortOrder: 1,
        selectedGroupIds: ['grp-1', 'grp-2-clash'],
      );
      const snapshot = ScheduleSnapshot(
        settings: settings,
        subjects: [subjectA, subjectB],
        drafts: [draftA, draftB],
      );

      final metricsA = ScheduleCalculator.calculateMetricsForDraft(
        snapshot,
        draftA,
      );
      final metricsB = ScheduleCalculator.calculateMetricsForDraft(
        snapshot,
        draftB,
      );

      expect(metricsA.hasCollisions, isFalse);
      expect(metricsB.hasCollisions, isTrue);

      final rangeA = ScheduleCalculator.getTimeRange(
        ScheduleCalculator.getSelectedGroupsForIds(
          snapshot,
          draftA.selectedGroupIds,
        ),
        settings.activeDays,
      );
      expect(rangeA.earliestStartMinutes, 480); // 08:00
      expect(rangeA.latestEndMinutes, 840); // 14:00

      final diffs = ScheduleCalculator.diffDraftGroups(
        snapshot: snapshot,
        leftDraft: draftA,
        rightDraft: draftB,
      );
      expect(diffs, hasLength(1));
      expect(diffs.first.subject.id, 'sub-2');
      expect(diffs.first.leftGroup?.id, 'grp-2');
      expect(diffs.first.rightGroup?.id, 'grp-2-clash');
    });
  });
}
