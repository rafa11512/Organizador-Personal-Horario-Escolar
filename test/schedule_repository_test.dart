import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

void main() {
  group('ScheduleRepository + AppDatabase', () {
    late AppDatabase db;
    late ScheduleRepository repo;
    late String seedJson;

    setUpAll(() async {
      seedJson = await File('assets/initial_data.json').readAsString();
    });

    setUp(() {
      db = AppDatabase.inMemory();
      repo = ScheduleRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('inicializa con seed una sola vez sin duplicar datos', () async {
      await repo.ensureInitialized(seedJson: seedJson);
      final firstSnapshot = await repo.loadSnapshot();

      expect(firstSnapshot.subjects, hasLength(1));
      expect(firstSnapshot.drafts, hasLength(1));
      expect(firstSnapshot.selectedGroupIds, ['grp-demo-a']);

      // Modificar y volver a llamar ensureInitialized no debe resetear datos.
      await repo.updateSettings(term: '2027-1');
      await repo.ensureInitialized(seedJson: seedJson);

      final secondSnapshot = await repo.loadSnapshot();
      expect(secondSnapshot.settings.term, '2027-1');
    });

    test('CRUD de materias y grupos con borrado en cascada en SQLite', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final subId = await repo.upsertSubject(
        code: 'ING-202',
        name: 'Bases de Datos',
        colorHex: '#6366f1',
        credits: 8,
        hoursPerWeek: 5,
      );

      final grpId = await repo.upsertGroup(
        subjectId: subId,
        groupCode: '01',
        classroom: 'B-12',
        professor: 'Dra. Ada',
        professorRating: 5.0,
        professorDifficulty: 'Media',
        tags: ['SQL', 'Lab'],
        review: 'Excelente clase',
        schedule: const [
          ScheduleSlotModel(
            id: '',
            day: 'Mar',
            startMinutes: 540,
            endMinutes: 660,
          ),
        ],
      );

      await repo.toggleGroupInActiveDraft(grpId);
      var snapshot = await repo.loadSnapshot();
      expect(snapshot.subjects, hasLength(2));
      expect(snapshot.selectedGroupIds, contains(grpId));

      // Actualizar materia no debe borrar su grupo.
      await repo.upsertSubject(
        id: subId,
        code: 'ING-202',
        name: 'Bases de Datos II',
        colorHex: '#6366f1',
        credits: 8,
        hoursPerWeek: 5,
      );
      snapshot = await repo.loadSnapshot();
      final updatedSub = snapshot.subjects.firstWhere((s) => s.id == subId);
      expect(updatedSub.name, 'Bases de Datos II');
      expect(updatedSub.groups, hasLength(1));

      // Borrar materia debe eliminar grupo, slots y seleccion del borrador en cascada.
      await repo.deleteSubject(subId);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.subjects, hasLength(1));
      expect(snapshot.selectedGroupIds, isNot(contains(grpId)));

      final remainingSlots = await db.select(db.scheduleSlots).get();
      expect(
        remainingSlots.where((s) => s.groupId == grpId),
        isEmpty,
      );
    });

    test('gestiona borradores, copia seleccion y protege ultimo borrador', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final draft2Id = await repo.createDraft(
        name: 'Plan B',
        copyCurrentSelection: true,
      );

      var snapshot = await repo.loadSnapshot();
      expect(snapshot.drafts, hasLength(2));
      expect(snapshot.settings.activeDraftId, draft2Id);
      expect(snapshot.selectedGroupIds, ['grp-demo-a']);

      await repo.renameDraft(draftId: draft2Id, newName: 'Turno Matutino');
      await repo.toggleGroupInActiveDraft('grp-demo-b');

      snapshot = await repo.loadSnapshot();
      expect(snapshot.activeDraft?.name, 'Turno Matutino');
      expect(snapshot.selectedGroupIds, containsAll(['grp-demo-a', 'grp-demo-b']));

      // Eliminar Plan B vuelve al primer borrador.
      expect(await repo.deleteDraft(draft2Id), isTrue);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.drafts, hasLength(1));
      expect(snapshot.settings.activeDraftId, 'draft-1');

      // No se puede eliminar el ultimo borrador.
      expect(await repo.deleteDraft('draft-1'), isFalse);
    });

    test('watchSnapshot emite cambios reactivamente y export/import preserva datos', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final emittedTerms = <String>[];
      final sub = repo.watchSnapshot().listen((s) {
        emittedTerms.add(s.settings.term);
      });

      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.updateSettings(term: '2026-2', theme: 'light');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await sub.cancel();
      expect(emittedTerms, containsAllInOrder(['Semestre de Ejemplo', '2026-2']));

      final exported = await repo.exportBackupJson();
      await repo.resetToSeed(seedJson);
      var resetSnapshot = await repo.loadSnapshot();
      expect(resetSnapshot.settings.term, 'Semestre de Ejemplo');

      await repo.importBackupJson(exported);
      resetSnapshot = await repo.loadSnapshot();
      expect(resetSnapshot.settings.term, '2026-2');
      expect(resetSnapshot.settings.theme, 'light');
    });
  });
}
