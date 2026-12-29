import 'dart:async';

import 'package:drift/drift.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:uuid/uuid.dart';

/// Repositorio principal que encapsula lecturas reactivas y transacciones SQLite.
class ScheduleRepository {
  ScheduleRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  /// Garantiza que la base de datos tenga configuracion inicial y, si esta vacia
  /// en su primer arranque, carga [seedJson] o una configuracion minima segura.
  Future<void> ensureInitialized({String? seedJson}) async {
    final existingSettings = await (_db.select(
      _db.appSettingsTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    final existingDrafts = await _db.select(_db.drafts).get();
    final existingSubjects = await _db.select(_db.subjects).get();

    if (existingSettings != null && existingDrafts.isNotEmpty) {
      return;
    }

    if (existingSettings == null &&
        existingDrafts.isEmpty &&
        existingSubjects.isEmpty &&
        seedJson != null &&
        seedJson.trim().isNotEmpty) {
      final snapshot = JsonBackupService.parseAndValidate(seedJson);
      await replaceAllData(snapshot);
      return;
    }

    await _db.transaction(() async {
      var activeDraftId = existingSettings?.activeDraftId;
      final draftsAfterCheck = await _db.select(_db.drafts).get();
      if (draftsAfterCheck.isEmpty) {
        activeDraftId = 'draft-1';
        await _db
            .into(_db.drafts)
            .insert(
              DraftsCompanion.insert(
                id: activeDraftId,
                name: 'Opcion A',
                sortOrder: const Value(0),
              ),
            );
      } else if (activeDraftId == null ||
          !draftsAfterCheck.any((d) => d.id == activeDraftId)) {
        activeDraftId = draftsAfterCheck.first.id;
      }

      if (existingSettings == null) {
        await _db
            .into(_db.appSettingsTable)
            .insert(
              AppSettingsTableCompanion.insert(
                id: const Value(1),
                term: AppConstants.defaultTerm,
                theme: AppConstants.defaultTheme,
                gridStyle: AppConstants.defaultGridStyle,
                startHour: AppConstants.defaultStartHour,
                endHour: AppConstants.defaultEndHour,
                activeDays: AppConstants.defaultActiveDays,
                activeDraftId: Value(activeDraftId),
              ),
            );
      } else if (existingSettings.activeDraftId != activeDraftId) {
        await (_db.update(
          _db.appSettingsTable,
        )..where((t) => t.id.equals(1))).write(
          AppSettingsTableCompanion(activeDraftId: Value(activeDraftId)),
        );
      }
    });
  }

  /// Lee de forma consistente el estado completo desde SQLite.
  Future<ScheduleSnapshot> loadSnapshot() {
    return _db.transaction(() async {
      final settingsRow = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();

      final subjectRows =
          await (_db.select(_db.subjects)..orderBy([
                (t) => OrderingTerm.asc(t.sortOrder),
                (t) => OrderingTerm.asc(t.name),
              ]))
              .get();

      final groupRows =
          await (_db.select(_db.subjectGroups)..orderBy([
                (t) => OrderingTerm.asc(t.sortOrder),
                (t) => OrderingTerm.asc(t.groupCode),
              ]))
              .get();

      final slotRows = await (_db.select(
        _db.scheduleSlots,
      )..orderBy([(t) => OrderingTerm.asc(t.startMinutes)])).get();

      final draftRows =
          await (_db.select(_db.drafts)..orderBy([
                (t) => OrderingTerm.asc(t.sortOrder),
                (t) => OrderingTerm.asc(t.name),
              ]))
              .get();

      final selectionRows = await _db.select(_db.draftSelections).get();

      final slotsByGroup = <String, List<ScheduleSlotModel>>{};
      for (final slot in slotRows) {
        slotsByGroup
            .putIfAbsent(slot.groupId, () => [])
            .add(
              ScheduleSlotModel(
                id: slot.id,
                day: slot.day,
                startMinutes: slot.startMinutes,
                endMinutes: slot.endMinutes,
              ),
            );
      }

      final groupsBySubject = <String, List<SubjectGroupModel>>{};
      for (final group in groupRows) {
        groupsBySubject
            .putIfAbsent(group.subjectId, () => [])
            .add(
              SubjectGroupModel(
                id: group.id,
                subjectId: group.subjectId,
                groupCode: group.groupCode,
                classroom: group.classroom,
                professor: group.professor,
                professorRating: group.professorRating,
                professorDifficulty: group.professorDifficulty,
                tags: group.tags,
                review: group.review,
                schedule: List.unmodifiable(
                  slotsByGroup[group.id] ?? const <ScheduleSlotModel>[],
                ),
              ),
            );
      }

      final subjects = subjectRows
          .map(
            (s) => SubjectModel(
              id: s.id,
              code: s.code,
              name: s.name,
              colorHex: s.colorHex,
              credits: s.credits,
              hoursPerWeek: s.hoursPerWeek,
              groups: List.unmodifiable(
                groupsBySubject[s.id] ?? const <SubjectGroupModel>[],
              ),
            ),
          )
          .toList(growable: false);

      final selectionsByDraft = <String, List<String>>{};
      for (final sel in selectionRows) {
        selectionsByDraft.putIfAbsent(sel.draftId, () => []).add(sel.groupId);
      }

      final drafts = draftRows
          .map(
            (d) => DraftModel(
              id: d.id,
              name: d.name,
              sortOrder: d.sortOrder,
              selectedGroupIds: List.unmodifiable(
                selectionsByDraft[d.id] ?? const <String>[],
              ),
            ),
          )
          .toList(growable: false);

      final fallbackDraftId = drafts.isNotEmpty ? drafts.first.id : null;
      final resolvedActiveDraftId =
          settingsRow?.activeDraftId != null &&
              drafts.any((d) => d.id == settingsRow!.activeDraftId)
          ? settingsRow!.activeDraftId
          : fallbackDraftId;

      final settings = settingsRow != null
          ? AppSettingsModel(
              term: settingsRow.term,
              theme: settingsRow.theme,
              gridStyle: settingsRow.gridStyle,
              startHour: settingsRow.startHour,
              endHour: settingsRow.endHour,
              activeDays: List.unmodifiable(settingsRow.activeDays),
              activeDraftId: resolvedActiveDraftId,
              scheduleZoom: settingsRow.scheduleZoom.clamp(
                AppConstants.minScheduleZoom,
                AppConstants.maxScheduleZoom,
              ),
              fontSize: settingsRow.fontSize.clamp(
                AppConstants.minFontSize,
                AppConstants.maxFontSize,
              ),
              hasSeenOnboarding: settingsRow.hasSeenOnboarding,
            )
          : AppSettingsModel(
              term: AppConstants.defaultTerm,
              theme: AppConstants.defaultTheme,
              gridStyle: AppConstants.defaultGridStyle,
              startHour: AppConstants.defaultStartHour,
              endHour: AppConstants.defaultEndHour,
              activeDays: AppConstants.defaultActiveDays,
              activeDraftId: resolvedActiveDraftId,
              scheduleZoom: AppConstants.defaultScheduleZoom,
              fontSize: AppConstants.defaultFontSize,
              hasSeenOnboarding: false,
            );

      return ScheduleSnapshot(
        settings: settings,
        subjects: List.unmodifiable(subjects),
        drafts: List.unmodifiable(drafts),
      );
    });
  }

  /// Emite el estado inicial y vuelve a emitir ante cualquier cambio en SQLite.
  Stream<ScheduleSnapshot> watchSnapshot() {
    late final StreamController<ScheduleSnapshot> controller;
    StreamSubscription<Set<TableUpdate>>? updatesSub;
    var isClosed = false;
    var isLoading = false;
    var reloadPending = false;

    Future<void> emitLatest() async {
      if (isClosed) return;
      if (isLoading) {
        reloadPending = true;
        return;
      }
      isLoading = true;
      try {
        do {
          reloadPending = false;
          final snapshot = await loadSnapshot();
          if (!isClosed) {
            controller.add(snapshot);
          }
        } while (reloadPending && !isClosed);
      } catch (err, st) {
        if (!isClosed) {
          controller.addError(err, st);
        }
      } finally {
        isLoading = false;
      }
    }

    controller = StreamController<ScheduleSnapshot>(
      onListen: () {
        updatesSub = _db.tableUpdates().listen((_) {
          emitLatest();
        });
        emitLatest();
      },
      onCancel: () async {
        isClosed = true;
        await updatesSub?.cancel();
      },
    );

    return controller.stream;
  }

  /// Reemplaza toda la base de datos dentro de una transaccion atomica.
  Future<void> replaceAllData(ScheduleSnapshot snapshot) {
    return _db.transaction(() async {
      await _db.delete(_db.draftSelections).go();
      await _db.delete(_db.scheduleSlots).go();
      await _db.delete(_db.subjectGroups).go();
      await _db.delete(_db.subjects).go();
      await _db.delete(_db.drafts).go();
      await _db.delete(_db.appSettingsTable).go();

      for (var sIdx = 0; sIdx < snapshot.subjects.length; sIdx++) {
        final subject = snapshot.subjects[sIdx];
        await _db
            .into(_db.subjects)
            .insert(
              SubjectsCompanion.insert(
                id: subject.id,
                code: subject.code,
                name: subject.name,
                colorHex: subject.colorHex,
                credits: subject.credits,
                hoursPerWeek: subject.hoursPerWeek,
                sortOrder: Value(sIdx),
              ),
            );

        for (var gIdx = 0; gIdx < subject.groups.length; gIdx++) {
          final group = subject.groups[gIdx];
          await _db
              .into(_db.subjectGroups)
              .insert(
                SubjectGroupsCompanion.insert(
                  id: group.id,
                  subjectId: subject.id,
                  groupCode: group.groupCode,
                  classroom: group.classroom,
                  professor: group.professor,
                  professorRating: Value(group.professorRating),
                  professorDifficulty: Value(group.professorDifficulty),
                  tags: group.tags,
                  review: Value(group.review),
                  sortOrder: Value(gIdx),
                ),
              );

          for (final slot in group.schedule) {
            await _db
                .into(_db.scheduleSlots)
                .insert(
                  ScheduleSlotsCompanion.insert(
                    id: slot.id,
                    groupId: group.id,
                    day: slot.day,
                    startMinutes: slot.startMinutes,
                    endMinutes: slot.endMinutes,
                  ),
                );
          }
        }
      }

      final validGroupIds = snapshot.subjects
          .expand((s) => s.groups)
          .map((g) => g.id)
          .toSet();

      for (var dIdx = 0; dIdx < snapshot.drafts.length; dIdx++) {
        final draft = snapshot.drafts[dIdx];
        await _db
            .into(_db.drafts)
            .insert(
              DraftsCompanion.insert(
                id: draft.id,
                name: draft.name,
                sortOrder: Value(dIdx),
              ),
            );

        for (final groupId in draft.selectedGroupIds.toSet()) {
          if (!validGroupIds.contains(groupId)) continue;
          await _db
              .into(_db.draftSelections)
              .insert(
                DraftSelectionsCompanion.insert(
                  draftId: draft.id,
                  groupId: groupId,
                ),
              );
        }
      }

      await _db
          .into(_db.appSettingsTable)
          .insert(
            AppSettingsTableCompanion.insert(
              id: const Value(1),
              term: snapshot.settings.term,
              theme: snapshot.settings.theme,
              gridStyle: snapshot.settings.gridStyle,
              startHour: snapshot.settings.startHour,
              endHour: snapshot.settings.endHour,
              activeDays: snapshot.settings.activeDays,
              activeDraftId: Value(snapshot.settings.activeDraftId),
              scheduleZoom: Value(
                snapshot.settings.scheduleZoom.clamp(
                  AppConstants.minScheduleZoom,
                  AppConstants.maxScheduleZoom,
                ),
              ),
              fontSize: Value(
                snapshot.settings.fontSize.clamp(
                  AppConstants.minFontSize,
                  AppConstants.maxFontSize,
                ),
              ),
              hasSeenOnboarding: Value(snapshot.settings.hasSeenOnboarding),
            ),
          );
    });
  }

  /// Crea o actualiza una materia conservando sus grupos existentes si ya existia.
  Future<String> upsertSubject({
    String? id,
    required String code,
    required String name,
    required String colorHex,
    required int credits,
    required int hoursPerWeek,
  }) async {
    final subjectId = (id != null && id.trim().isNotEmpty)
        ? id.trim()
        : 'sub-${_uuid.v4()}';

    final safeCredits = credits < 0 ? 0 : credits;
    final safeHours = hoursPerWeek < 0 ? 0 : hoursPerWeek;

    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.subjects,
      )..where((t) => t.id.equals(subjectId))).getSingleOrNull();

      if (existing != null) {
        await (_db.update(
          _db.subjects,
        )..where((t) => t.id.equals(subjectId))).write(
          SubjectsCompanion(
            code: Value(code.trim()),
            name: Value(name.trim()),
            colorHex: Value(colorHex.trim()),
            credits: Value(safeCredits),
            hoursPerWeek: Value(safeHours),
          ),
        );
      } else {
        final count = await _db.select(_db.subjects).get();
        await _db
            .into(_db.subjects)
            .insert(
              SubjectsCompanion.insert(
                id: subjectId,
                code: code.trim(),
                name: name.trim(),
                colorHex: colorHex.trim(),
                credits: safeCredits,
                hoursPerWeek: safeHours,
                sortOrder: Value(count.length),
              ),
            );
      }
    });

    return subjectId;
  }

  /// Elimina una materia y en cascada sus grupos, bloques y selecciones en borradores.
  Future<void> deleteSubject(String subjectId) {
    return (_db.delete(
      _db.subjects,
    )..where((t) => t.id.equals(subjectId))).go();
  }

  /// Crea o actualiza un grupo y reemplaza sus bloques horarios de forma atomica.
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
    final groupId = (id != null && id.trim().isNotEmpty)
        ? id.trim()
        : 'grp-${_uuid.v4()}';

    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.subjectGroups,
      )..where((t) => t.id.equals(groupId))).getSingleOrNull();

      if (existing != null) {
        await (_db.update(
          _db.subjectGroups,
        )..where((t) => t.id.equals(groupId))).write(
          SubjectGroupsCompanion(
            subjectId: Value(subjectId),
            groupCode: Value(groupCode.trim()),
            classroom: Value(classroom.trim()),
            professor: Value(professor.trim()),
            professorRating: Value(professorRating.clamp(0.0, 5.0)),
            professorDifficulty: Value(professorDifficulty.trim()),
            tags: Value(tags),
            review: Value(review.trim()),
          ),
        );
        await (_db.delete(
          _db.scheduleSlots,
        )..where((t) => t.groupId.equals(groupId))).go();
      } else {
        final siblingGroups = await (_db.select(
          _db.subjectGroups,
        )..where((t) => t.subjectId.equals(subjectId))).get();
        await _db
            .into(_db.subjectGroups)
            .insert(
              SubjectGroupsCompanion.insert(
                id: groupId,
                subjectId: subjectId,
                groupCode: groupCode.trim(),
                classroom: classroom.trim(),
                professor: professor.trim(),
                professorRating: Value(professorRating.clamp(0.0, 5.0)),
                professorDifficulty: Value(professorDifficulty.trim()),
                tags: tags,
                review: Value(review.trim()),
                sortOrder: Value(siblingGroups.length),
              ),
            );
      }

      final usedSlotIds = <String>{};
      for (var i = 0; i < schedule.length; i++) {
        final slot = schedule[i];
        var slotId = slot.id.trim();
        if (slotId.isEmpty || !usedSlotIds.add(slotId)) {
          slotId = '${groupId}_slot_${_uuid.v4()}';
          usedSlotIds.add(slotId);
        }
        await _db
            .into(_db.scheduleSlots)
            .insert(
              ScheduleSlotsCompanion.insert(
                id: slotId,
                groupId: groupId,
                day: slot.day,
                startMinutes: slot.startMinutes,
                endMinutes: slot.endMinutes,
              ),
            );
      }
    });

    return groupId;
  }

  /// Elimina un grupo y en cascada sus horarios y selecciones en borradores.
  Future<void> deleteGroup(String groupId) {
    return (_db.delete(
      _db.subjectGroups,
    )..where((t) => t.id.equals(groupId))).go();
  }

  /// Actualiza la evaluacion de un docente para un grupo especifico.
  Future<void> updateGroupEvaluation({
    required String groupId,
    required double rating,
    required String difficulty,
    required List<String> tags,
    required String review,
  }) {
    return (_db.update(
      _db.subjectGroups,
    )..where((t) => t.id.equals(groupId))).write(
      SubjectGroupsCompanion(
        professorRating: Value(rating.clamp(0.0, 5.0)),
        professorDifficulty: Value(difficulty.trim()),
        tags: Value(tags),
        review: Value(review.trim()),
      ),
    );
  }

  /// Activa o desactiva un grupo en el borrador actualmente seleccionado.
  Future<void> toggleGroupInActiveDraft(String groupId) {
    return _db.transaction(() async {
      final groupExists = await (_db.select(
        _db.subjectGroups,
      )..where((t) => t.id.equals(groupId))).getSingleOrNull();
      if (groupExists == null) return;

      final settings = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();
      var activeDraftId = settings?.activeDraftId;
      final drafts = await (_db.select(
        _db.drafts,
      )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
      if (drafts.isEmpty) return;

      if (activeDraftId == null || !drafts.any((d) => d.id == activeDraftId)) {
        activeDraftId = drafts.first.id;
        if (settings != null) {
          await (_db.update(
            _db.appSettingsTable,
          )..where((t) => t.id.equals(1))).write(
            AppSettingsTableCompanion(activeDraftId: Value(activeDraftId)),
          );
        }
      }

      final resolvedDraftId = activeDraftId;
      final existing =
          await (_db.select(_db.draftSelections)..where(
                (t) =>
                    t.draftId.equals(resolvedDraftId) &
                    t.groupId.equals(groupId),
              ))
              .getSingleOrNull();

      if (existing != null) {
        await (_db.delete(_db.draftSelections)..where(
              (t) =>
                  t.draftId.equals(resolvedDraftId) & t.groupId.equals(groupId),
            ))
            .go();
      } else {
        await _db
            .into(_db.draftSelections)
            .insert(
              DraftSelectionsCompanion.insert(
                draftId: resolvedDraftId,
                groupId: groupId,
              ),
            );
      }
    });
  }

  /// Reemplaza la seleccion completa de grupos de un borrador dado.
  Future<void> setSelectedGroupsForDraft({
    required String draftId,
    required List<String> groupIds,
  }) {
    return _db.transaction(() async {
      final draft = await (_db.select(
        _db.drafts,
      )..where((t) => t.id.equals(draftId))).getSingleOrNull();
      if (draft == null) return;

      await (_db.delete(
        _db.draftSelections,
      )..where((t) => t.draftId.equals(draftId))).go();

      final uniqueIds = groupIds.toSet();
      if (uniqueIds.isEmpty) return;

      final existingGroups = await (_db.select(
        _db.subjectGroups,
      )..where((t) => t.id.isIn(uniqueIds.toList(growable: false)))).get();
      final validGroupIds = existingGroups.map((g) => g.id).toSet();

      for (final groupId in uniqueIds) {
        if (!validGroupIds.contains(groupId)) continue;
        await _db
            .into(_db.draftSelections)
            .insert(
              DraftSelectionsCompanion.insert(
                draftId: draftId,
                groupId: groupId,
              ),
            );
      }
    });
  }

  /// Crea un nuevo borrador y lo establece como activo.
  Future<String> createDraft({
    required String name,
    bool copyCurrentSelection = false,
  }) async {
    final draftId = 'draft-${_uuid.v4()}';
    await _db.transaction(() async {
      final existingDrafts = await _db.select(_db.drafts).get();
      final settings = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();

      await _db
          .into(_db.drafts)
          .insert(
            DraftsCompanion.insert(
              id: draftId,
              name: name.trim(),
              sortOrder: Value(existingDrafts.length),
            ),
          );

      if (copyCurrentSelection && settings?.activeDraftId != null) {
        final currentSelections = await (_db.select(
          _db.draftSelections,
        )..where((t) => t.draftId.equals(settings!.activeDraftId!))).get();
        for (final sel in currentSelections) {
          await _db
              .into(_db.draftSelections)
              .insert(
                DraftSelectionsCompanion.insert(
                  draftId: draftId,
                  groupId: sel.groupId,
                ),
              );
        }
      }

      await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
          .write(AppSettingsTableCompanion(activeDraftId: Value(draftId)));
    });
    return draftId;
  }

  /// Cambia el borrador activo.
  Future<void> switchDraft(String draftId) {
    return _db.transaction(() async {
      final draft = await (_db.select(
        _db.drafts,
      )..where((t) => t.id.equals(draftId))).getSingleOrNull();
      if (draft == null) return;

      await (_db.update(_db.appSettingsTable)..where((t) => t.id.equals(1)))
          .write(AppSettingsTableCompanion(activeDraftId: Value(draftId)));
    });
  }

  /// Renombra un borrador existente.
  Future<void> renameDraft({
    required String draftId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.drafts)..where((t) => t.id.equals(draftId))).write(
      DraftsCompanion(name: Value(trimmed)),
    );
  }

  /// Elimina un borrador siempre que quede al menos uno en la base.
  Future<bool> deleteDraft(String draftId) {
    return _db.transaction(() async {
      final allDrafts = await (_db.select(
        _db.drafts,
      )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
      if (allDrafts.length <= 1) return false;

      await (_db.delete(_db.drafts)..where((t) => t.id.equals(draftId))).go();

      final remaining = allDrafts.where((d) => d.id != draftId).toList();
      final settings = await (_db.select(
        _db.appSettingsTable,
      )..where((t) => t.id.equals(1))).getSingleOrNull();

      if (settings?.activeDraftId == draftId && remaining.isNotEmpty) {
        await (_db.update(
          _db.appSettingsTable,
        )..where((t) => t.id.equals(1))).write(
          AppSettingsTableCompanion(activeDraftId: Value(remaining.first.id)),
        );
      }
      return true;
    });
  }

  /// Actualiza la configuracion visual y de horario.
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
  }) {
    final normalizedZoom = scheduleZoom?.clamp(
      AppConstants.minScheduleZoom,
      AppConstants.maxScheduleZoom,
    );
    final normalizedFontSize = fontSize?.clamp(
      AppConstants.minFontSize,
      AppConstants.maxFontSize,
    );
    return (_db.update(
      _db.appSettingsTable,
    )..where((t) => t.id.equals(1))).write(
      AppSettingsTableCompanion(
        term: term != null ? Value(term.trim()) : const Value.absent(),
        theme: theme != null ? Value(theme) : const Value.absent(),
        gridStyle: gridStyle != null ? Value(gridStyle) : const Value.absent(),
        startHour: startHour != null ? Value(startHour) : const Value.absent(),
        endHour: endHour != null ? Value(endHour) : const Value.absent(),
        activeDays: activeDays != null
            ? Value(activeDays)
            : const Value.absent(),
        scheduleZoom: normalizedZoom != null
            ? Value(normalizedZoom)
            : const Value.absent(),
        fontSize: normalizedFontSize != null
            ? Value(normalizedFontSize)
            : const Value.absent(),
        hasSeenOnboarding: hasSeenOnboarding != null
            ? Value(hasSeenOnboarding)
            : const Value.absent(),
      ),
    );
  }

  /// Exporta el estado actual como JSON compatible con v1 y versionado.
  Future<String> exportBackupJson() async {
    final snapshot = await loadSnapshot();
    return JsonBackupService.exportSnapshot(snapshot);
  }

  /// Valida un JSON de respaldo (v1 o v2) y reemplaza la base de forma atomica.
  Future<void> importBackupJson(String rawJson) async {
    final current = await loadSnapshot();
    final snapshot = JsonBackupService.parseAndValidate(rawJson);
    await replaceAllData(
      ScheduleSnapshot(
        settings: snapshot.settings.copyWith(
          hasSeenOnboarding: current.settings.hasSeenOnboarding,
        ),
        subjects: snapshot.subjects,
        drafts: snapshot.drafts,
      ),
    );
  }

  /// Restaura la base de datos al contenido de ejemplo inicial.
  Future<void> resetToSeed(String seedJson) async {
    final current = await loadSnapshot();
    final snapshot = JsonBackupService.parseAndValidate(seedJson);
    await replaceAllData(
      ScheduleSnapshot(
        settings: snapshot.settings.copyWith(
          hasSeenOnboarding: current.settings.hasSeenOnboarding,
        ),
        subjects: snapshot.subjects,
        drafts: snapshot.drafts,
      ),
    );
  }

  /// Vacia materias, grupos y borradores dejando un borrador limpio y
  /// conservando las preferencias visuales actuales del usuario.
  Future<void> clearAllData() async {
    final current = await loadSnapshot();
    final emptySnapshot = ScheduleSnapshot(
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
    );
    await replaceAllData(emptySnapshot);
  }
}
