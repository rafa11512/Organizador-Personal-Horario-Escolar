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

      expect(firstSnapshot.subjects, hasLength(6));
      expect(firstSnapshot.drafts, hasLength(2));
      expect(firstSnapshot.selectedGroupIds, contains('grp-calc-a'));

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
        name: 'Teoria de Automatas',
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
        tags: ['Automatas', 'Lab'],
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
      expect(snapshot.subjects, hasLength(7));
      expect(snapshot.selectedGroupIds, contains(grpId));

      // Actualizar materia no debe borrar su grupo.
      await repo.upsertSubject(
        id: subId,
        code: 'ING-202',
        name: 'Teoria de Automatas II',
        colorHex: '#6366f1',
        credits: 8,
        hoursPerWeek: 5,
      );
      snapshot = await repo.loadSnapshot();
      final updatedSub = snapshot.subjects.firstWhere((s) => s.id == subId);
      expect(updatedSub.name, 'Teoria de Automatas II');
      expect(updatedSub.groups, hasLength(1));

      // Borrar materia debe eliminar grupo, slots y seleccion del borrador en cascada.
      await repo.deleteSubject(subId);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.subjects, hasLength(6));
      expect(snapshot.selectedGroupIds, isNot(contains(grpId)));

      final remainingSlots = await db.select(db.scheduleSlots).get();
      expect(
        remainingSlots.where((s) => s.groupId == grpId),
        isEmpty,
      );
    });

    test('gestiona borradores, copia seleccion y protege ultimo borrador', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final draft3Id = await repo.createDraft(
        name: 'Plan C',
        copyCurrentSelection: true,
      );

      var snapshot = await repo.loadSnapshot();
      expect(snapshot.drafts, hasLength(3));
      expect(snapshot.settings.activeDraftId, draft3Id);
      expect(snapshot.selectedGroupIds, contains('grp-calc-a'));

      await repo.renameDraft(draftId: draft3Id, newName: 'Turno Matutino');
      await repo.toggleGroupInActiveDraft('grp-calc-b');

      snapshot = await repo.loadSnapshot();
      expect(snapshot.activeDraft?.name, 'Turno Matutino');
      expect(snapshot.selectedGroupIds, containsAll(['grp-calc-a', 'grp-calc-b']));

      // Eliminar Plan C vuelve al primer borrador.
      expect(await repo.deleteDraft(draft3Id), isTrue);
      expect(await repo.deleteDraft('draft-2'), isTrue);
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
      expect(emittedTerms, containsAllInOrder(['Semestre Ago - Dic 2026', '2026-2']));

      final exported = await repo.exportBackupJson();
      await repo.resetToSeed(seedJson);
      var resetSnapshot = await repo.loadSnapshot();
      expect(resetSnapshot.settings.term, 'Semestre Ago - Dic 2026');

      await repo.importBackupJson(exported);
      resetSnapshot = await repo.loadSnapshot();
      expect(resetSnapshot.settings.term, '2026-2');
      expect(resetSnapshot.settings.theme, 'light');
    });

    test('upsertGroup evita colision de PK al eliminar primer bloque y agregar nuevo', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final subId = await repo.upsertSubject(
        code: 'PRU-101',
        name: 'Pruebas',
        colorHex: '#0ea5e9',
        credits: 4,
        hoursPerWeek: 4,
      );

      final grpId = await repo.upsertGroup(
        subjectId: subId,
        groupCode: 'A',
        classroom: 'A-1',
        professor: 'Prof Test',
        professorRating: 4.5,
        professorDifficulty: 'Media',
        tags: const [],
        review: '',
        schedule: const [
          ScheduleSlotModel(id: '', day: 'Lun', startMinutes: 480, endMinutes: 540),
          ScheduleSlotModel(id: '', day: 'Mie', startMinutes: 480, endMinutes: 540),
        ],
      );

      var snap = await repo.loadSnapshot();
      final savedGroup = snap.subjects
          .firstWhere((s) => s.id == subId)
          .groups
          .firstWhere((g) => g.id == grpId);
      final secondSlot = savedGroup.schedule[1];

      // Simular borrar el primer bloque (index 0) y agregar un bloque nuevo sin id (index 1)
      await repo.upsertGroup(
        id: grpId,
        subjectId: subId,
        groupCode: 'A',
        classroom: 'A-1',
        professor: 'Prof Test',
        professorRating: 4.5,
        professorDifficulty: 'Media',
        tags: const [],
        review: '',
        schedule: [
          secondSlot,
          const ScheduleSlotModel(
            id: '',
            day: 'Vie',
            startMinutes: 600,
            endMinutes: 720,
          ),
        ],
      );

      snap = await repo.loadSnapshot();
      final updatedGroup = snap.subjects
          .firstWhere((s) => s.id == subId)
          .groups
          .firstWhere((g) => g.id == grpId);
      expect(updatedGroup.schedule.map((s) => s.day).toList(), ['Mie', 'Vie']);
    });

    test('ensureInitialized y toggleGroupInActiveDraft se recuperan de activeDraftId invalido e ignoran grupos inexistentes', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      // Simular activeDraftId huerfano en app_settings
      await db.customStatement(
        "UPDATE app_settings_table SET active_draft_id = 'draft-inexistente' WHERE id = 1;",
      );

      await repo.ensureInitialized(seedJson: seedJson);
      var snap = await repo.loadSnapshot();
      expect(snap.settings.activeDraftId, 'draft-1');

      // Simular activeDraftId nulo antes de alternar grupo existente e inexistente
      await db.customStatement(
        'UPDATE app_settings_table SET active_draft_id = NULL WHERE id = 1;',
      );
      await repo.toggleGroupInActiveDraft('grp-inexistente');
      await repo.toggleGroupInActiveDraft('grp-calc-b');

      snap = await repo.loadSnapshot();
      expect(snap.settings.activeDraftId, 'draft-1');
      expect(snap.selectedGroupIds, contains('grp-calc-b'));
    });

    test('updateSettings persiste scheduleZoom y fontSize en SQLite', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      var snap = await repo.loadSnapshot();
      expect(snap.settings.scheduleZoom, 1.0);
      expect(snap.settings.fontSize, 14);

      await repo.updateSettings(scheduleZoom: 0.8, fontSize: 16);
      snap = await repo.loadSnapshot();
      expect(snap.settings.scheduleZoom, 0.8);
      expect(snap.settings.fontSize, 16);
    });

    test('setSelectedGroupsForDraft ignora IDs inexistentes sin error de FK', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      await repo.setSelectedGroupsForDraft(
        draftId: 'draft-1',
        groupIds: const ['grp-calc-a', 'grp-no-existe', 'grp-calc-a'],
      );
      await repo.setSelectedGroupsForDraft(
        draftId: 'draft-inexistente',
        groupIds: const ['grp-calc-a'],
      );

      final snap = await repo.loadSnapshot();
      expect(snap.selectedGroupIds, ['grp-calc-a']);
    });

    test('persiste hasSeenOnboarding en updateSettings y resetToSeed', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      var snap = await repo.loadSnapshot();
      expect(snap.settings.hasSeenOnboarding, isFalse);

      await repo.updateSettings(hasSeenOnboarding: true);
      snap = await repo.loadSnapshot();
      expect(snap.settings.hasSeenOnboarding, isTrue);

      // Restablecer datos de ejemplo conserva hasSeenOnboarding = true
      await repo.resetToSeed(seedJson);
      snap = await repo.loadSnapshot();
      expect(snap.settings.hasSeenOnboarding, isTrue);
    });

    test('clearAllData limpia materias y borradores conservando ajustes visuales', () async {
      await repo.ensureInitialized(seedJson: seedJson);
      await repo.updateSettings(
        theme: 'light',
        fontSize: 16,
        hasSeenOnboarding: true,
      );

      await repo.clearAllData();
      final snap = await repo.loadSnapshot();
      expect(snap.subjects, isEmpty);
      expect(snap.drafts, hasLength(1));
      expect(snap.drafts.first.name, 'Opcion A');
      expect(snap.drafts.first.selectedGroupIds, isEmpty);
      expect(snap.settings.theme, 'light');
      expect(snap.settings.fontSize, 16);
      expect(snap.settings.hasSeenOnboarding, isTrue);
    });
  });
}
