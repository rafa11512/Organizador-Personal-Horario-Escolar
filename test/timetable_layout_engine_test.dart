import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/timetable_layout_engine.dart';

void main() {
  SubjectModel makeSubject(String id, String name) => SubjectModel(
        id: id,
        code: id.toUpperCase(),
        name: name,
        colorHex: '#0ea5e9',
        credits: 4,
        hoursPerWeek: 4,
        groups: const [],
      );

  SubjectGroupModel makeGroup(
    String id,
    String subjectId,
    List<ScheduleSlotModel> slots,
  ) =>
      SubjectGroupModel(
        id: id,
        subjectId: subjectId,
        groupCode: id,
        classroom: 'A1',
        professor: 'Docente',
        professorRating: 4.0,
        professorDifficulty: 'Media',
        tags: const [],
        review: '',
        schedule: slots,
      );

  group('TimetableLayoutEngine', () {
    test('asigna columna unica cuando no hay traslapes', () {
      final s1 = makeSubject('s1', 'Calculo');
      final s2 = makeSubject('s2', 'Fisica');
      final g1 = makeGroup('g1', 's1', const [
        ScheduleSlotModel(
          id: 'sl1',
          day: 'Lun',
          startMinutes: 480,
          endMinutes: 600,
        ),
      ]);
      final g2 = makeGroup('g2', 's2', const [
        ScheduleSlotModel(
          id: 'sl2',
          day: 'Lun',
          startMinutes: 600,
          endMinutes: 720,
        ),
      ]);

      final placed = TimetableLayoutEngine.layoutDaySlots(
        day: 'Lun',
        selectedGroups: [(subject: s1, group: g1), (subject: s2, group: g2)],
        collidingGroupIds: const {},
      );

      expect(placed, hasLength(2));
      expect(placed[0].totalColumns, 1);
      expect(placed[0].columnIndex, 0);
      expect(placed[0].hasCollision, isFalse);
      expect(placed[1].totalColumns, 1);
      expect(placed[1].columnIndex, 0);
      expect(placed[1].hasCollision, isFalse);
    });

    test('divide en columnas un empalme sin afectar bloques posteriores libres', () {
      final s1 = makeSubject('s1', 'Calculo');
      final s2 = makeSubject('s2', 'Fisica');
      final s3 = makeSubject('s3', 'Historia');

      final g1 = makeGroup('g1', 's1', const [
        ScheduleSlotModel(
          id: 'sl1',
          day: 'Mar',
          startMinutes: 480, // 08:00-10:00
          endMinutes: 600,
        ),
      ]);
      final g2 = makeGroup('g2', 's2', const [
        ScheduleSlotModel(
          id: 'sl2',
          day: 'Mar',
          startMinutes: 540, // 09:00-11:00 (empalme)
          endMinutes: 660,
        ),
      ]);
      final g3 = makeGroup('g3', 's3', const [
        ScheduleSlotModel(
          id: 'sl3',
          day: 'Mar',
          startMinutes: 720, // 12:00-14:00 (libre)
          endMinutes: 840,
        ),
      ]);

      final placed = TimetableLayoutEngine.layoutDaySlots(
        day: 'Mar',
        selectedGroups: [
          (subject: s1, group: g1),
          (subject: s2, group: g2),
          (subject: s3, group: g3),
        ],
        collidingGroupIds: const {'g1', 'g2'},
      );

      expect(placed, hasLength(3));
      expect(placed[0].totalColumns, 2);
      expect(placed[0].columnIndex, 0);
      expect(placed[0].hasCollision, isTrue);

      expect(placed[1].totalColumns, 2);
      expect(placed[1].columnIndex, 1);
      expect(placed[1].hasCollision, isTrue);

      expect(placed[2].totalColumns, 1);
      expect(placed[2].columnIndex, 0);
      expect(placed[2].hasCollision, isFalse);
    });
  });
}
