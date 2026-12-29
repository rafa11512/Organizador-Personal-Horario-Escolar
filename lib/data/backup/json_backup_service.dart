import 'dart:convert';

import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

/// Error lanzado cuando un respaldo JSON no cumple la estructura esperada.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// Convierte entre el modelo de dominio [ScheduleSnapshot] y archivos JSON
/// compatibles con respaldos v1 (web) y v2 (versionados).
class JsonBackupService {
  JsonBackupService._();

  /// Serializa el estado completo a JSON legible incluyendo `"version"`.
  static String exportSnapshot(ScheduleSnapshot snapshot, {DateTime? now}) {
    final timestamp = (now ?? DateTime.now()).toUtc().toIso8601String();
    final map = <String, dynamic>{
      'version': AppConstants.backupFormatVersion,
      'exportedAt': timestamp,
      'term': snapshot.settings.term,
      'theme': snapshot.settings.theme,
      'gridStyle': snapshot.settings.gridStyle,
      'settings': <String, dynamic>{
        'startHour': snapshot.settings.startHour,
        'endHour': snapshot.settings.endHour,
        'activeDays': snapshot.settings.activeDays,
        'scheduleZoom': snapshot.settings.scheduleZoom,
        'fontSize': snapshot.settings.fontSize,
        'hasSeenOnboarding': snapshot.settings.hasSeenOnboarding,
      },
      'activeDraftId': snapshot.settings.activeDraftId,
      'selectedGroupIds': snapshot.selectedGroupIds,
      'drafts': snapshot.drafts
          .map(
            (d) => <String, dynamic>{
              'id': d.id,
              'name': d.name,
              'selectedGroupIds': d.selectedGroupIds,
            },
          )
          .toList(growable: false),
      'subjects': snapshot.subjects
          .map(
            (s) => <String, dynamic>{
              'id': s.id,
              'code': s.code,
              'name': s.name,
              'color': s.colorHex,
              'credits': s.credits,
              'hoursPerWeek': s.hoursPerWeek,
              'groups': s.groups
                  .map(
                    (g) => <String, dynamic>{
                      'id': g.id,
                      'groupCode': g.groupCode,
                      'classroom': g.classroom,
                      'professor': g.professor,
                      'professorRating': g.professorRating,
                      'professorDifficulty': g.professorDifficulty,
                      'tags': g.tags,
                      'review': g.review,
                      'schedule': g.schedule
                          .map(
                            (slot) => <String, dynamic>{
                              'id': slot.id,
                              'day': slot.day,
                              'start': TimeUtils.formatMinutesToTime(
                                slot.startMinutes,
                              ),
                              'end': TimeUtils.formatMinutesToTime(
                                slot.endMinutes,
                              ),
                            },
                          )
                          .toList(growable: false),
                    },
                  )
                  .toList(growable: false),
            },
          )
          .toList(growable: false),
    };

    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Valida y convierte un JSON de respaldo (v1 o v2) a [ScheduleSnapshot].
  static ScheduleSnapshot parseAndValidate(String rawJson) {
    final normalizedJson =
        rawJson.startsWith('\uFEFF') ? rawJson.substring(1) : rawJson;
    final Object? decoded;
    try {
      decoded = jsonDecode(normalizedJson);
    } on FormatException catch (err) {
      throw BackupFormatException('El archivo no es un JSON valido: ${err.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFormatException(
        'La raiz del archivo JSON debe ser un objeto.',
      );
    }

    final rawVersion = decoded['version'];
    if (rawVersion != null) {
      if (rawVersion is! int || rawVersion < 1) {
        throw const BackupFormatException(
          'El campo "version" del respaldo no es valido.',
        );
      }
      if (rawVersion > AppConstants.backupFormatVersion) {
        throw BackupFormatException(
          'El respaldo pertenece a una version mas reciente (v$rawVersion). '
          'Actualiza la aplicacion para importarlo.',
        );
      }
    }

    final rawSubjects = decoded['subjects'];
    if (rawSubjects is! List) {
      throw const BackupFormatException(
        'Falta la lista obligatoria "subjects" en el respaldo.',
      );
    }

    final subjects = <SubjectModel>[];
    final seenSubjectIds = <String>{};
    final seenGroupIds = <String>{};

    for (var sIdx = 0; sIdx < rawSubjects.length; sIdx++) {
      final rawSub = rawSubjects[sIdx];
      if (rawSub is! Map<String, dynamic>) {
        throw BackupFormatException(
          'La materia en la posicion $sIdx no es un objeto valido.',
        );
      }

      final subjectId = _readRequiredString(
        rawSub['id'],
        'subjects[$sIdx].id',
      );
      if (!seenSubjectIds.add(subjectId)) {
        throw BackupFormatException(
          'ID de materia duplicado en el respaldo: "$subjectId".',
        );
      }

      final subjectName = _readRequiredString(
        rawSub['name'],
        'subjects[$sIdx].name',
      );
      final subjectCode = _readOptionalString(rawSub['code']);
      final colorHex = _readOptionalString(
        rawSub['color'],
        fallback: '#0ea5e9',
      );
      final credits = _readNonNegativeInt(rawSub['credits']);
      final hoursPerWeek = _readNonNegativeInt(rawSub['hoursPerWeek']);

      final rawGroups = rawSub['groups'];
      if (rawGroups != null && rawGroups is! List) {
        throw BackupFormatException(
          'El campo "groups" de la materia "$subjectName" debe ser una lista.',
        );
      }

      final groups = <SubjectGroupModel>[];
      final groupList = rawGroups as List? ?? const [];

      for (var gIdx = 0; gIdx < groupList.length; gIdx++) {
        final rawGroup = groupList[gIdx];
        if (rawGroup is! Map<String, dynamic>) {
          throw BackupFormatException(
            'Un grupo de "$subjectName" no tiene formato de objeto.',
          );
        }

        final groupId = _readRequiredString(
          rawGroup['id'],
          'subjects[$sIdx].groups[$gIdx].id',
        );
        if (!seenGroupIds.add(groupId)) {
          throw BackupFormatException(
            'ID de grupo duplicado en el respaldo: "$groupId".',
          );
        }

        final groupCode = _readOptionalString(
          rawGroup['groupCode'],
          fallback: 'A',
        );
        final classroom = _readOptionalString(rawGroup['classroom']);
        final professor = _readOptionalString(rawGroup['professor']);
        final professorRating = _readRating(rawGroup['professorRating']);
        final professorDifficulty = _readOptionalString(
          rawGroup['professorDifficulty'],
        );
        final tags = _readStringList(rawGroup['tags']);
        final review = _readOptionalString(rawGroup['review']);

        final rawSchedule = rawGroup['schedule'];
        if (rawSchedule != null && rawSchedule is! List) {
          throw BackupFormatException(
            'El horario del grupo "$groupCode" en "$subjectName" debe ser una lista.',
          );
        }

        final slots = <ScheduleSlotModel>[];
        final scheduleList = rawSchedule as List? ?? const [];
        final seenSlotIds = <String>{};

        for (var slIdx = 0; slIdx < scheduleList.length; slIdx++) {
          final rawSlot = scheduleList[slIdx];
          if (rawSlot is! Map<String, dynamic>) {
            throw BackupFormatException(
              'Un bloque horario del grupo "$groupCode" no es valido.',
            );
          }

          final day = _readRequiredString(
            rawSlot['day'],
            'schedule[$slIdx].day',
          );
          if (!AppConstants.allDays.contains(day)) {
            throw BackupFormatException(
              'Dia invalido "$day" en el grupo "$groupCode".',
            );
          }

          final startStr = _readRequiredString(
            rawSlot['start'],
            'schedule[$slIdx].start',
          );
          final endStr = _readRequiredString(
            rawSlot['end'],
            'schedule[$slIdx].end',
          );

          final int startMinutes;
          final int endMinutes;
          try {
            startMinutes = TimeUtils.parseTimeToMinutes(startStr);
            endMinutes = TimeUtils.parseTimeToMinutes(endStr);
          } on FormatException catch (err) {
            throw BackupFormatException(
              'Horario invalido en "$subjectName" ($groupCode): ${err.message}',
            );
          }

          if (startMinutes >= endMinutes) {
            throw BackupFormatException(
              'La hora de inicio ($startStr) debe ser menor a la hora de fin ($endStr) '
              'en "$subjectName" ($groupCode).',
            );
          }

          var slotId = _readOptionalString(rawSlot['id']);
          if (slotId.isEmpty || !seenSlotIds.add(slotId)) {
            slotId = '${groupId}_slot_$slIdx';
            seenSlotIds.add(slotId);
          }

          slots.add(
            ScheduleSlotModel(
              id: slotId,
              day: day,
              startMinutes: startMinutes,
              endMinutes: endMinutes,
            ),
          );
        }

        groups.add(
          SubjectGroupModel(
            id: groupId,
            subjectId: subjectId,
            groupCode: groupCode,
            classroom: classroom,
            professor: professor,
            professorRating: professorRating,
            professorDifficulty: professorDifficulty,
            tags: tags,
            review: review,
            schedule: slots,
          ),
        );
      }

      subjects.add(
        SubjectModel(
          id: subjectId,
          code: subjectCode,
          name: subjectName,
          colorHex: colorHex,
          credits: credits,
          hoursPerWeek: hoursPerWeek,
          groups: groups,
        ),
      );
    }

    final rawSettings = decoded['settings'] as Map<String, dynamic>?;
    var startHour = rawSettings != null
        ? _readIntInRange(
            rawSettings['startHour'],
            min: 0,
            max: 23,
            fallback: AppConstants.defaultStartHour,
          )
        : AppConstants.defaultStartHour;
    var endHour = rawSettings != null
        ? _readIntInRange(
            rawSettings['endHour'],
            min: 0,
            max: 23,
            fallback: AppConstants.defaultEndHour,
          )
        : AppConstants.defaultEndHour;
    if (startHour > endHour) {
      startHour = AppConstants.defaultStartHour;
      endHour = AppConstants.defaultEndHour;
    }

    final parsedDays = rawSettings != null
        ? _readStringList(rawSettings['activeDays'])
            .where(AppConstants.allDays.contains)
            .toList(growable: false)
        : const <String>[];
    final activeDays = parsedDays.isEmpty
        ? AppConstants.defaultActiveDays
        : AppConstants.allDays
            .where(parsedDays.contains)
            .toList(growable: false);

    final scheduleZoom = rawSettings != null
        ? _readDoubleInRange(
            rawSettings['scheduleZoom'],
            min: AppConstants.minScheduleZoom,
            max: AppConstants.maxScheduleZoom,
            fallback: AppConstants.defaultScheduleZoom,
          )
        : AppConstants.defaultScheduleZoom;
    final fontSize = rawSettings != null
        ? _readIntInRange(
            rawSettings['fontSize'],
            min: AppConstants.minFontSize,
            max: AppConstants.maxFontSize,
            fallback: AppConstants.defaultFontSize,
          )
        : AppConstants.defaultFontSize;
    final hasSeenOnboarding =
        rawSettings != null && rawSettings['hasSeenOnboarding'] == true;

    final rawTheme = _readOptionalString(
      decoded['theme'],
      fallback: AppConstants.defaultTheme,
    );
    final theme = AppConstants.supportedThemes.contains(rawTheme)
        ? rawTheme
        : AppConstants.defaultTheme;

    final rawGridStyle = _readOptionalString(
      decoded['gridStyle'],
      fallback: AppConstants.defaultGridStyle,
    );
    final gridStyle = AppConstants.supportedGridStyles.contains(rawGridStyle)
        ? rawGridStyle
        : AppConstants.defaultGridStyle;

    final term = _readOptionalString(
      decoded['term'],
      fallback: AppConstants.defaultTerm,
    );

    final topSelectedIds = _readStringList(decoded['selectedGroupIds'])
        .where(seenGroupIds.contains)
        .toSet()
        .toList(growable: false);

    final drafts = <DraftModel>[];
    final seenDraftIds = <String>{};
    final rawDrafts = decoded['drafts'];

    if (rawDrafts is List) {
      for (var dIdx = 0; dIdx < rawDrafts.length; dIdx++) {
        final rawDraft = rawDrafts[dIdx];
        if (rawDraft is! Map<String, dynamic>) continue;
        final draftId = _readOptionalString(rawDraft['id']);
        if (draftId.isEmpty || !seenDraftIds.add(draftId)) continue;

        final draftName = _readOptionalString(
          rawDraft['name'],
          fallback: 'Opcion ${dIdx + 1}',
        );
        final selectedIds = _readStringList(rawDraft['selectedGroupIds'])
            .where(seenGroupIds.contains)
            .toSet()
            .toList(growable: false);

        drafts.add(
          DraftModel(
            id: draftId,
            name: draftName,
            sortOrder: dIdx,
            selectedGroupIds: selectedIds,
          ),
        );
      }
    }

    if (drafts.isEmpty) {
      final fallbackSelected = topSelectedIds.isNotEmpty
          ? topSelectedIds
          : subjects
              .where((s) => s.groups.isNotEmpty)
              .map((s) => s.groups.first.id)
              .toList(growable: false);
      drafts.add(
        DraftModel(
          id: 'draft-1',
          name: 'Opcion A',
          sortOrder: 0,
          selectedGroupIds: fallbackSelected,
        ),
      );
    }

    var activeDraftId = _readOptionalString(decoded['activeDraftId']);
    if (activeDraftId.isEmpty || !drafts.any((d) => d.id == activeDraftId)) {
      activeDraftId = drafts.first.id;
    }

    return ScheduleSnapshot(
      settings: AppSettingsModel(
        term: term,
        theme: theme,
        gridStyle: gridStyle,
        startHour: startHour,
        endHour: endHour,
        activeDays: activeDays,
        activeDraftId: activeDraftId,
        scheduleZoom: scheduleZoom,
        fontSize: fontSize,
        hasSeenOnboarding: hasSeenOnboarding,
      ),
      subjects: subjects,
      drafts: drafts,
    );
  }

  static String _readRequiredString(Object? value, String fieldName) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw BackupFormatException(
      'El campo obligatorio "$fieldName" falta o esta vacio.',
    );
  }

  static String _readOptionalString(Object? value, {String fallback = ''}) {
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? fallback : trimmed;
    }
    return fallback;
  }

  static int _readNonNegativeInt(Object? value) {
    if (value is int) return value < 0 ? 0 : value;
    if (value is num) {
      final v = value.toInt();
      return v < 0 ? 0 : v;
    }
    return 0;
  }

  static int _readIntInRange(
    Object? value, {
    required int min,
    required int max,
    required int fallback,
  }) {
    if (value is num) {
      final v = value.toInt();
      if (v >= min && v <= max) return v;
    }
    return fallback;
  }

  static double _readDoubleInRange(
    Object? value, {
    required double min,
    required double max,
    required double fallback,
  }) {
    if (value is num) {
      final v = value.toDouble();
      if (v.isFinite && v >= min && v <= max) return v;
    }
    return fallback;
  }

  static double _readRating(Object? value) {
    if (value is num) {
      final d = value.toDouble();
      if (d < 0) return 0;
      if (d > 5) return 5;
      return d;
    }
    return 0.0;
  }

  static List<String> _readStringList(Object? value) {
    if (value is! List) return const [];
    return value
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }
}
