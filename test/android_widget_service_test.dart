import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/platform/android_widget_service.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';

void main() {
  group('AndroidWidgetService', () {
    test('serializa payload por dia ordenado cronologicamente y marca empalmes', () {
      const settings = AppSettingsModel(
        term: 'Ago - Dic 2026',
        theme: 'dark',
        gridStyle: 'standard',
        startHour: 7,
        endHour: 20,
        activeDays: ['Lun', 'Mar', 'Mie', 'Jue', 'Vie'],
        activeDraftId: 'draft-1',
      );

      const subjectA = SubjectModel(
        id: 'sub-a',
        name: 'Calculo Vectorial',
        code: 'MAT-204',
        credits: 5,
        hoursPerWeek: 4,
        colorHex: '#0EA5E9',
        groups: [
          SubjectGroupModel(
            id: 'grp-a',
            subjectId: 'sub-a',
            groupCode: 'A',
            classroom: 'B-104',
            professor: 'Prof. Morales',
            professorRating: 4.5,
            professorDifficulty: 'Media',
            tags: [],
            review: '',
            schedule: [
              ScheduleSlotModel(
                id: 'sa-2',
                day: 'Lun',
                startMinutes: 660, // 11:00
                endMinutes: 780, // 13:00
              ),
              ScheduleSlotModel(
                id: 'sa-1',
                day: 'Lun',
                startMinutes: 420, // 07:00
                endMinutes: 540, // 09:00
              ),
            ],
          ),
        ],
      );

      const subjectB = SubjectModel(
        id: 'sub-b',
        name: 'Redes',
        code: 'ISC-401',
        credits: 4,
        hoursPerWeek: 4,
        colorHex: '#EF4444',
        groups: [
          SubjectGroupModel(
            id: 'grp-b',
            subjectId: 'sub-b',
            groupCode: 'B',
            classroom: 'Lab 2',
            professor: 'Ing. Vargas',
            professorRating: 4.2,
            professorDifficulty: 'Alta',
            tags: [],
            review: '',
            schedule: [
              ScheduleSlotModel(
                id: 'sb-1',
                day: 'Lun',
                startMinutes: 480, // 08:00 -> choca con sa-1 (07:00-09:00)
                endMinutes: 600, // 10:00
              ),
            ],
          ),
        ],
      );

      const snapshot = ScheduleSnapshot(
        settings: settings,
        subjects: [subjectA, subjectB],
        drafts: [
          DraftModel(
            id: 'draft-1',
            name: 'Opcion A',
            sortOrder: 0,
            selectedGroupIds: ['grp-a', 'grp-b'],
          ),
        ],
      );

      final metrics = ScheduleCalculator.calculateMetrics(snapshot);
      final encoded = AndroidWidgetService.buildPayloadJson(snapshot, metrics);
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;

      expect(decoded['draftName'], 'Opcion A');
      expect(decoded['term'], 'Ago - Dic 2026');
      expect(decoded['hasCollisions'], isTrue);
      expect(decoded['summaryText'], '2 mat · 8 hrs · 9 cred');
      expect(decoded['activeDays'], ['Lun', 'Mar', 'Mie', 'Jue', 'Vie']);

      final days = decoded['days'] as Map<String, dynamic>;
      expect(days.keys, containsAll(AppConstants.allDays));
      final mondaySlots = days['Lun'] as List<dynamic>;
      expect(mondaySlots, hasLength(3));
      // Orden cronologico: 07:00 -> 08:00 -> 11:00
      expect(
        mondaySlots.map((e) => (e as Map<String, dynamic>)['start']).toList(),
        ['07:00', '08:00', '11:00'],
      );
      expect(
        (mondaySlots.first as Map<String, dynamic>)['subject'],
        'Calculo Vectorial',
      );
    });
  });
}
