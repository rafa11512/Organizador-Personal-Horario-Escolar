import 'dart:async';

import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/data/storage/web_key_value_store.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:uuid/uuid.dart';

/// Repositorio principal para Web respaldado por `localStorage` del navegador.
///
/// Serializa y valida el snapshot mediante [JsonBackupService] bajo la clave
/// `horario_escolar_v2_state` y migra automaticamente datos previos de v1
/// (`horarioAppData`) si existen en el navegador.
class ScheduleRepository {
  ScheduleRepository(this._store);

  static const String storageKey = 'horario_escolar_v2_state';
  static const String legacyV1StorageKey = 'horarioAppData';
  static const _uuid = Uuid();

  final WebKeyValueStore _store;
  final StreamController<ScheduleSnapshot> _controller =
      StreamController<ScheduleSnapshot>.broadcast();

  ScheduleSnapshot? _cached;

  /// Stream reactivo del estado completo del horario.
  Stream<ScheduleSnapshot> watchSnapshot() async* {
    yield await loadSnapshot();
    yield* _controller.stream;
  }

  /// Libera recursos del stream reactivo al cerrar el provider.
  Future<void> dispose() async {
    await _controller.close();
  }

  /// Inicializa el almacenamiento del navegador con estado previo o datos semilla.
  Future<void> ensureInitialized({String? seedJson}) async {
    if (_cached != null) return;

    final rawV2 = _store.getItem(storageKey);
    if (rawV2 != null && rawV2.trim().isNotEmpty) {
      try {
        _cached = _normalizeSnapshot(JsonBackupService.parseAndValidate(rawV2));
        return;
      } catch (_) {
        // Si el JSON guardado se corrompio, intenta migrar o restaurar seed.
      }
    }

    final rawLegacy = _store.getItem(legacyV1StorageKey);
    if (rawLegacy != null && rawLegacy.trim().isNotEmpty) {
      try {
        final migrated = _normalizeSnapshot(
          JsonBackupService.parseAndValidate(rawLegacy),
        );
        _commit(migrated);
        return;
      } catch (_) {
        // Ignorar v1 invalido y continuar con seed por defecto.
      }
    }

    if (seedJson != null && seedJson.trim().isNotEmpty) {
      final seeded = _normalizeSnapshot(
        JsonBackupService.parseAndValidate(seedJson),
      );
      _commit(seeded);
      return;
    }

    _commit(_emptySnapshot());
  }

  /// Carga el estado actual desde cache o navegador.
  Future<ScheduleSnapshot> loadSnapshot() async {
    if (_cached != null) return _cached!;
    await ensureInitialized();
    return _cached!;
  }

  /// Reemplaza el estado completo de forma atomica y notifica suscriptores.
  Future<void> replaceAllData(ScheduleSnapshot snapshot) async {
    _commit(_normalizeSnapshot(snapshot));
  }

  /// Crea o actualiza una materia existente sin perder sus grupos.
  Future<String> upsertSubject({
    String? id,
    required String code,
    required String name,
    required String colorHex,
    required int credits,
    required int hoursPerWeek,
  }) async {
    final current = await loadSnapshot();
    final subjectId = (id != null && id.trim().isNotEmpty)
        ? id.trim()
        : 'sub-${_uuid.v4()}';

    final existingIdx = current.subjects.indexWhere((s) => s.id == subjectId);
    final updatedSubjects = List<SubjectModel>.of(current.subjects);

    if (existingIdx >= 0) {
      updatedSubjects[existingIdx] = current.subjects[existingIdx].copyWith(
        code: code.trim(),
        name: name.trim(),
        colorHex: colorHex.trim(),
        credits: credits,
        hoursPerWeek: hoursPerWeek,
      );
    } else {
      updatedSubjects.add(
        SubjectModel(
          id: subjectId,
          code: code.trim(),
          name: name.trim(),
          colorHex: colorHex.trim(),
          credits: credits,
          hoursPerWeek: hoursPerWeek,
          groups: const <SubjectGroupModel>[],
        ),
      );
    }

    _commit(current.copyWith(subjects: List.unmodifiable(updatedSubjects)));
    return subjectId;
  }

  /// Elimina una materia y en cascada sus grupos y selecciones en borradores.
  Future<void> deleteSubject(String subjectId) async {
    final current = await loadSnapshot();
    final removedSubject = current.subjects
        .where((s) => s.id == subjectId)
        .firstOrNull;
    if (removedSubject == null) return;

    final removedGroupIds = removedSubject.groups.map((g) => g.id).toSet();
    final updatedSubjects = current.subjects
        .where((s) => s.id != subjectId)
        .toList(growable: false);
    final updatedDrafts = current.drafts
        .map(
          (d) => d.copyWith(
            selectedGroupIds: d.selectedGroupIds
                .where((gid) => !removedGroupIds.contains(gid))
                .toList(growable: false),
          ),
        )
        .toList(growable: false);

    _commit(
      current.copyWith(
        subjects: List.unmodifiable(updatedSubjects),
        drafts: List.unmodifiable(updatedDrafts),
      ),
    );
  }

  /// Crea o actualiza un grupo y reemplaza sus bloques horarios.
  Future<String> upsertGroup({
    String? id,
    required String subjectId,
    required String groupCode,
    required String classroom,
    required String professor,
    required double professorRating,
    required String professorDifficulty,
    required List<String> tags,
    required String review,
    required List<ScheduleSlotModel> schedule,
  }) async {
    final current = await loadSnapshot();
    final groupId = (id != null && id.trim().isNotEmpty)
        ? id.trim()
        : 'grp-${_uuid.v4()}';

    final usedSlotIds = <String>{};
    final normalizedSlots = schedule
        .map((slot) {
          var slotId = slot.id.trim();
          if (slotId.isEmpty || !usedSlotIds.add(slotId)) {
            slotId = '${groupId}_slot_${_uuid.v4()}';
            usedSlotIds.add(slotId);
          }
          return slot.copyWith(id: slotId);
        })
        .toList(growable: false);

    final updatedSubjects = current.subjects
        .map((subject) {
          if (subject.id != subjectId) return subject;
          final groups = List<SubjectGroupModel>.of(subject.groups);
          final existingIdx = groups.indexWhere((g) => g.id == groupId);
          final model = SubjectGroupModel(
            id: groupId,
            subjectId: subjectId,
            groupCode: groupCode.trim(),
            classroom: classroom.trim(),
            professor: professor.trim(),
            professorRating: professorRating.clamp(0.0, 5.0),
            professorDifficulty: professorDifficulty.trim(),
            tags: List.unmodifiable(tags),
            review: review.trim(),
            schedule: List.unmodifiable(normalizedSlots),
          );
          if (existingIdx >= 0) {
            groups[existingIdx] = model;
          } else {
            groups.add(model);
          }
          return subject.copyWith(groups: List.unmodifiable(groups));
        })
        .toList(growable: false);

    _commit(current.copyWith(subjects: List.unmodifiable(updatedSubjects)));
    return groupId;
  }

  /// Elimina un grupo y limpia sus referencias en borradores.
  Future<void> deleteGroup(String groupId) async {
    final current = await loadSnapshot();
    final updatedSubjects = current.subjects
        .map(
          (s) => s.copyWith(
            groups: List.unmodifiable(
              s.groups.where((g) => g.id != groupId).toList(growable: false),
            ),
          ),
        )
        .toList(growable: false);
    final updatedDrafts = current.drafts
        .map(
          (d) => d.copyWith(
            selectedGroupIds: List.unmodifiable(
              d.selectedGroupIds
                  .where((id) => id != groupId)
                  .toList(growable: false),
            ),
          ),
        )
        .toList(growable: false);

    _commit(
      current.copyWith(
        subjects: List.unmodifiable(updatedSubjects),
        drafts: List.unmodifiable(updatedDrafts),
      ),
    );
  }

  /// Actualiza la evaluacion de un docente para un grupo especifico.
  Future<void> updateGroupEvaluation({
    required String groupId,
    required double rating,
    required String difficulty,
    required List<String> tags,
    required String review,
  }) async {
    final current = await loadSnapshot();
    final updatedSubjects = current.subjects
        .map((subject) {
          final hasGroup = subject.groups.any((g) => g.id == groupId);
          if (!hasGroup) return subject;
          final updatedGroups = subject.groups
              .map((g) {
                if (g.id != groupId) return g;
                return g.copyWith(
                  professorRating: rating.clamp(0.0, 5.0),
                  professorDifficulty: difficulty.trim(),
                  tags: List.unmodifiable(tags),
                  review: review.trim(),
                );
              })
              .toList(growable: false);
          return subject.copyWith(groups: List.unmodifiable(updatedGroups));
        })
        .toList(growable: false);

    _commit(current.copyWith(subjects: List.unmodifiable(updatedSubjects)));
  }

  /// Activa o desactiva un grupo en el borrador actualmente seleccionado.
  Future<void> toggleGroupInActiveDraft(String groupId) async {
    final current = await loadSnapshot();
    final validGroupIds = _allGroupIds(current.subjects);
    if (!validGroupIds.contains(groupId)) return;
    if (current.drafts.isEmpty) return;

    final activeDraftId =
        current.settings.activeDraftId != null &&
            current.drafts.any((d) => d.id == current.settings.activeDraftId)
        ? current.settings.activeDraftId!
        : current.drafts.first.id;

    final updatedDrafts = current.drafts
        .map((draft) {
          if (draft.id != activeDraftId) return draft;
          final nextIds = List<String>.of(draft.selectedGroupIds);
          if (nextIds.contains(groupId)) {
            nextIds.remove(groupId);
          } else {
            nextIds.add(groupId);
          }
          return draft.copyWith(
            selectedGroupIds: List.unmodifiable(nextIds),
          );
        })
        .toList(growable: false);

    _commit(
      current.copyWith(
        settings: current.settings.copyWith(activeDraftId: activeDraftId),
        drafts: List.unmodifiable(updatedDrafts),
      ),
    );
  }

  /// Reemplaza la seleccion completa de grupos de un borrador dado.
  Future<void> setSelectedGroupsForDraft({
    required String draftId,
    required List<String> groupIds,
  }) async {
    final current = await loadSnapshot();
    final validGroupIds = _allGroupIds(current.subjects);
    final filtered = groupIds
        .where(validGroupIds.contains)
        .toSet()
        .toList(growable: false);

    final updatedDrafts = current.drafts
        .map((draft) {
          if (draft.id != draftId) return draft;
          return draft.copyWith(selectedGroupIds: List.unmodifiable(filtered));
        })
        .toList(growable: false);

    _commit(current.copyWith(drafts: List.unmodifiable(updatedDrafts)));
  }

  /// Crea un nuevo borrador y lo establece como activo.
  Future<String> createDraft({
    required String name,
    bool copyCurrentSelection = false,
  }) async {
    final current = await loadSnapshot();
    final draftId = 'draft-${_uuid.v4()}';
    final copiedSelection = copyCurrentSelection
        ? List<String>.unmodifiable(current.selectedGroupIds)
        : const <String>[];

    final updatedDrafts = <DraftModel>[
      ...current.drafts,
      DraftModel(
        id: draftId,
        name: name.trim(),
        sortOrder: current.drafts.length,
        selectedGroupIds: copiedSelection,
      ),
    ];

    _commit(
      current.copyWith(
        settings: current.settings.copyWith(activeDraftId: draftId),
        drafts: List.unmodifiable(updatedDrafts),
      ),
    );
    return draftId;
  }

  /// Cambia el borrador activo.
  Future<void> switchDraft(String draftId) async {
    final current = await loadSnapshot();
    if (!current.drafts.any((d) => d.id == draftId)) return;
    _commit(
      current.copyWith(
        settings: current.settings.copyWith(activeDraftId: draftId),
      ),
    );
  }

  /// Renombra un borrador existente.
  Future<void> renameDraft({
    required String draftId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final current = await loadSnapshot();
    final updatedDrafts = current.drafts
        .map((d) => d.id == draftId ? d.copyWith(name: trimmed) : d)
        .toList(growable: false);
    _commit(current.copyWith(drafts: List.unmodifiable(updatedDrafts)));
  }

  /// Elimina un borrador siempre que quede al menos uno en memoria.
  Future<bool> deleteDraft(String draftId) async {
    final current = await loadSnapshot();
    if (current.drafts.length <= 1) return false;
    final remaining = current.drafts
        .where((d) => d.id != draftId)
        .toList(growable: false);
    if (remaining.length == current.drafts.length) return false;

    final nextActiveId = current.settings.activeDraftId == draftId
        ? remaining.first.id
        : current.settings.activeDraftId;

    _commit(
      current.copyWith(
        settings: current.settings.copyWith(activeDraftId: nextActiveId),
        drafts: List.unmodifiable(remaining),
      ),
    );
    return true;
  }

  /// Actualiza las preferencias visuales y de horario.
  Future<void> updateSettings({
    String? term,
    String? theme,
    String? gridStyle,
    int? startHour,
    int? endHour,
    List<String>? activeDays,
    double? scheduleZoom,
    int? fontSize,
    bool? hasSeenOnboarding,
  }) async {
    final current = await loadSnapshot();
    final normalizedZoom = scheduleZoom?.clamp(
      AppConstants.minScheduleZoom,
      AppConstants.maxScheduleZoom,
    );
    final normalizedFontSize = fontSize?.clamp(
      AppConstants.minFontSize,
      AppConstants.maxFontSize,
    );

    final nextSettings = current.settings.copyWith(
      term: term?.trim(),
      theme: theme,
      gridStyle: gridStyle,
      startHour: startHour,
      endHour: endHour,
      activeDays: activeDays != null ? List.unmodifiable(activeDays) : null,
      scheduleZoom: normalizedZoom,
      fontSize: normalizedFontSize,
      hasSeenOnboarding: hasSeenOnboarding,
    );

    _commit(current.copyWith(settings: nextSettings));
  }

  /// Exporta el estado actual como JSON compatible con v1 y v2.
  Future<String> exportBackupJson() async {
    final snapshot = await loadSnapshot();
    return JsonBackupService.exportSnapshot(snapshot);
  }

  /// Valida un JSON de respaldo (v1 o v2) y reemplaza el estado en el navegador.
  Future<void> importBackupJson(String rawJson) async {
    final current = await loadSnapshot();
    final parsed = JsonBackupService.parseAndValidate(rawJson);
    await replaceAllData(
      ScheduleSnapshot(
        settings: parsed.settings.copyWith(
          hasSeenOnboarding: current.settings.hasSeenOnboarding,
        ),
        subjects: parsed.subjects,
        drafts: parsed.drafts,
      ),
    );
  }

  /// Restaura los datos iniciales de ejemplo conservando el estado de guia vista.
  Future<void> resetToSeed(String seedJson) async {
    final current = await loadSnapshot();
    final parsed = JsonBackupService.parseAndValidate(seedJson);
    await replaceAllData(
      ScheduleSnapshot(
        settings: parsed.settings.copyWith(
          hasSeenOnboarding: current.settings.hasSeenOnboarding,
        ),
        subjects: parsed.subjects,
        drafts: parsed.drafts,
      ),
    );
  }

  /// Vacia materias, grupos y borradores dejando un borrador limpio.
  Future<void> clearAllData() async {
    final current = await loadSnapshot();
    await replaceAllData(
      ScheduleSnapshot(
        settings: current.settings.copyWith(activeDraftId: 'draft-1'),
        subjects: const <SubjectModel>[],
        drafts: const <DraftModel>[
          DraftModel(
            id: 'draft-1',
            name: 'Opcion A',
            sortOrder: 0,
            selectedGroupIds: <String>[],
          ),
        ],
      ),
    );
  }

  Set<String> _allGroupIds(List<SubjectModel> subjects) {
    return subjects.expand((s) => s.groups).map((g) => g.id).toSet();
  }

  ScheduleSnapshot _emptySnapshot() {
    return const ScheduleSnapshot(
      settings: AppSettingsModel(
        term: AppConstants.defaultTerm,
        theme: AppConstants.defaultTheme,
        gridStyle: AppConstants.defaultGridStyle,
        startHour: AppConstants.defaultStartHour,
        endHour: AppConstants.defaultEndHour,
        activeDays: AppConstants.defaultActiveDays,
        activeDraftId: 'draft-1',
        scheduleZoom: AppConstants.defaultScheduleZoom,
        fontSize: AppConstants.defaultFontSize,
        hasSeenOnboarding: false,
      ),
      subjects: <SubjectModel>[],
      drafts: <DraftModel>[
        DraftModel(
          id: 'draft-1',
          name: 'Opcion A',
          sortOrder: 0,
          selectedGroupIds: <String>[],
        ),
      ],
    );
  }

  ScheduleSnapshot _normalizeSnapshot(ScheduleSnapshot raw) {
    final drafts = raw.drafts.isNotEmpty
        ? raw.drafts
        : const <DraftModel>[
            DraftModel(
              id: 'draft-1',
              name: 'Opcion A',
              sortOrder: 0,
              selectedGroupIds: <String>[],
            ),
          ];
    final validGroupIds = _allGroupIds(raw.subjects);
    final sanitizedDrafts = drafts
        .asMap()
        .entries
        .map(
          (entry) => entry.value.copyWith(
            sortOrder: entry.key,
            selectedGroupIds: List.unmodifiable(
              entry.value.selectedGroupIds
                  .where(validGroupIds.contains)
                  .toSet()
                  .toList(growable: false),
            ),
          ),
        )
        .toList(growable: false);

    final activeDraftId =
        raw.settings.activeDraftId != null &&
            sanitizedDrafts.any((d) => d.id == raw.settings.activeDraftId)
        ? raw.settings.activeDraftId
        : sanitizedDrafts.first.id;

    return ScheduleSnapshot(
      settings: raw.settings.copyWith(
        activeDraftId: activeDraftId,
        scheduleZoom: raw.settings.scheduleZoom.clamp(
          AppConstants.minScheduleZoom,
          AppConstants.maxScheduleZoom,
        ),
        fontSize: raw.settings.fontSize.clamp(
          AppConstants.minFontSize,
          AppConstants.maxFontSize,
        ),
      ),
      subjects: List.unmodifiable(raw.subjects),
      drafts: List.unmodifiable(sanitizedDrafts),
    );
  }

  void _commit(ScheduleSnapshot next) {
    _cached = next;
    final serialized = JsonBackupService.exportSnapshot(next);
    _store.setItem(storageKey, serialized);
    if (!_controller.isClosed) {
      _controller.add(next);
    }
  }
}
