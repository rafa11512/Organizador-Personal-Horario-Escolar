import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/data/storage/web_key_value_store_memory.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

void main() {
  group('Web ScheduleRepository (localStorage)', () {
    late InMemoryWebKeyValueStore store;
    late ScheduleRepository repo;
    late String seedJson;

    setUpAll(() async {
      seedJson = await File('assets/initial_data.json').readAsString();
    });

    setUp(() {
      store = InMemoryWebKeyValueStore();
      repo = ScheduleRepository(store);
    });

    tearDown(() async {
      await repo.dispose();
    });

    test('inicializa con seed una sola vez y persiste en store', () async {
      await repo.ensureInitialized(seedJson: seedJson);
      final first = await repo.loadSnapshot();
      expect(first.subjects, hasLength(6));
      expect(first.drafts, hasLength(2));
      expect(store.getItem(ScheduleRepository.storageKey), isNotNull);

      await repo.updateSettings(term: '2027-1');
      // Nuevo repositorio leyendo el mismo store conserva los cambios
      final repo2 = ScheduleRepository(store);
      await repo2.ensureInitialized(seedJson: seedJson);
      final loaded = await repo2.loadSnapshot();
      expect(loaded.settings.term, '2027-1');
      await repo2.dispose();
    });

    test('migra automaticamente datos legacy v1 desde horarioAppData', () async {
      store.setItem(ScheduleRepository.legacyV1StorageKey, seedJson);
      await repo.ensureInitialized(seedJson: null);

      final snap = await repo.loadSnapshot();
      expect(snap.subjects, hasLength(6));
      expect(store.getItem(ScheduleRepository.storageKey), isNotNull);
    });

    test('CRUD completo, borradores, hasSeenOnboarding y clearAllData', () async {
      await repo.ensureInitialized(seedJson: seedJson);

      final subId = await repo.upsertSubject(
        code: 'WEB-101',
        name: 'Desarrollo Web',
        colorHex: '#0ea5e9',
        credits: 6,
        hoursPerWeek: 4,
      );
      final grpId = await repo.upsertGroup(
        subjectId: subId,
        groupCode: 'A',
        classroom: 'Lab Web',
        professor: 'Prof. Torres',
        professorRating: 4.9,
        professorDifficulty: 'Media',
        tags: const ['Practico'],
        review: 'Muy claro',
        schedule: const [
          ScheduleSlotModel(
            id: '',
            day: 'Vie',
            startMinutes: 840,
            endMinutes: 960,
          ),
        ],
      );

      await repo.toggleGroupInActiveDraft(grpId);
      await repo.updateSettings(
        hasSeenOnboarding: true,
        scheduleZoom: 1.1,
        fontSize: 16,
      );

      var snap = await repo.loadSnapshot();
      expect(snap.selectedGroupIds, contains(grpId));
      expect(snap.settings.hasSeenOnboarding, isTrue);
      expect(snap.settings.scheduleZoom, 1.1);
      expect(snap.settings.fontSize, 16);

      await repo.clearAllData();
      snap = await repo.loadSnapshot();
      expect(snap.subjects, isEmpty);
      expect(snap.drafts, hasLength(1));
      expect(snap.settings.hasSeenOnboarding, isTrue);
      expect(snap.settings.fontSize, 16);

      await repo.resetToSeed(seedJson);
      snap = await repo.loadSnapshot();
      expect(snap.subjects, hasLength(6));
      expect(snap.settings.hasSeenOnboarding, isTrue);
    });
  });
}
