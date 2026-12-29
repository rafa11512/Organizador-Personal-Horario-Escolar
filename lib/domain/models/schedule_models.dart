import 'package:flutter/foundation.dart';

/// Bloque horario individual dentro de un grupo.
@immutable
class ScheduleSlotModel {
  const ScheduleSlotModel({
    required this.id,
    required this.day,
    required this.startMinutes,
    required this.endMinutes,
  });

  final String id;
  final String day;
  final int startMinutes;
  final int endMinutes;

  int get durationMinutes =>
      endMinutes > startMinutes ? endMinutes - startMinutes : 0;

  ScheduleSlotModel copyWith({
    String? id,
    String? day,
    int? startMinutes,
    int? endMinutes,
  }) {
    return ScheduleSlotModel(
      id: id ?? this.id,
      day: day ?? this.day,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScheduleSlotModel &&
        other.id == id &&
        other.day == day &&
        other.startMinutes == startMinutes &&
        other.endMinutes == endMinutes;
  }

  @override
  int get hashCode => Object.hash(id, day, startMinutes, endMinutes);
}

/// Grupo ofertado para una materia.
@immutable
class SubjectGroupModel {
  const SubjectGroupModel({
    required this.id,
    required this.subjectId,
    required this.groupCode,
    required this.classroom,
    required this.professor,
    required this.professorRating,
    required this.professorDifficulty,
    required this.tags,
    required this.review,
    required this.schedule,
  });

  final String id;
  final String subjectId;
  final String groupCode;
  final String classroom;
  final String professor;
  final double professorRating;
  final String professorDifficulty;
  final List<String> tags;
  final String review;
  final List<ScheduleSlotModel> schedule;

  SubjectGroupModel copyWith({
    String? id,
    String? subjectId,
    String? groupCode,
    String? classroom,
    String? professor,
    double? professorRating,
    String? professorDifficulty,
    List<String>? tags,
    String? review,
    List<ScheduleSlotModel>? schedule,
  }) {
    return SubjectGroupModel(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      groupCode: groupCode ?? this.groupCode,
      classroom: classroom ?? this.classroom,
      professor: professor ?? this.professor,
      professorRating: professorRating ?? this.professorRating,
      professorDifficulty: professorDifficulty ?? this.professorDifficulty,
      tags: tags ?? this.tags,
      review: review ?? this.review,
      schedule: schedule ?? this.schedule,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubjectGroupModel &&
        other.id == id &&
        other.subjectId == subjectId &&
        other.groupCode == groupCode &&
        other.classroom == classroom &&
        other.professor == professor &&
        other.professorRating == professorRating &&
        other.professorDifficulty == professorDifficulty &&
        listEquals(other.tags, tags) &&
        other.review == review &&
        listEquals(other.schedule, schedule);
  }

  @override
  int get hashCode => Object.hash(
        id,
        subjectId,
        groupCode,
        classroom,
        professor,
        professorRating,
        professorDifficulty,
        Object.hashAll(tags),
        review,
        Object.hashAll(schedule),
      );
}

/// Materia registrada en el catalogo.
@immutable
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.code,
    required this.name,
    required this.colorHex,
    required this.credits,
    required this.hoursPerWeek,
    required this.groups,
  });

  final String id;
  final String code;
  final String name;
  final String colorHex;
  final int credits;
  final int hoursPerWeek;
  final List<SubjectGroupModel> groups;

  SubjectModel copyWith({
    String? id,
    String? code,
    String? name,
    String? colorHex,
    int? credits,
    int? hoursPerWeek,
    List<SubjectGroupModel>? groups,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      credits: credits ?? this.credits,
      hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
      groups: groups ?? this.groups,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubjectModel &&
        other.id == id &&
        other.code == code &&
        other.name == name &&
        other.colorHex == colorHex &&
        other.credits == credits &&
        other.hoursPerWeek == hoursPerWeek &&
        listEquals(other.groups, groups);
  }

  @override
  int get hashCode => Object.hash(
        id,
        code,
        name,
        colorHex,
        credits,
        hoursPerWeek,
        Object.hashAll(groups),
      );
}

/// Borrador de horario con su seleccion de grupos.
@immutable
class DraftModel {
  const DraftModel({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.selectedGroupIds,
  });

  final String id;
  final String name;
  final int sortOrder;
  final List<String> selectedGroupIds;

  DraftModel copyWith({
    String? id,
    String? name,
    int? sortOrder,
    List<String>? selectedGroupIds,
  }) {
    return DraftModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedGroupIds: selectedGroupIds ?? this.selectedGroupIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DraftModel &&
        other.id == id &&
        other.name == name &&
        other.sortOrder == sortOrder &&
        listEquals(other.selectedGroupIds, selectedGroupIds);
  }

  @override
  int get hashCode =>
      Object.hash(id, name, sortOrder, Object.hashAll(selectedGroupIds));
}

/// Configuracion visual y funcional persistida en SQLite.
@immutable
class AppSettingsModel {
  const AppSettingsModel({
    required this.term,
    required this.theme,
    required this.gridStyle,
    required this.startHour,
    required this.endHour,
    required this.activeDays,
    required this.activeDraftId,
    this.scheduleZoom = 1.0,
    this.fontSize = 14,
    this.hasSeenOnboarding = false,
  });

  final String term;
  final String theme;
  final String gridStyle;
  final int startHour;
  final int endHour;
  final List<String> activeDays;
  final String? activeDraftId;
  final double scheduleZoom;
  final int fontSize;
  final bool hasSeenOnboarding;

  AppSettingsModel copyWith({
    String? term,
    String? theme,
    String? gridStyle,
    int? startHour,
    int? endHour,
    List<String>? activeDays,
    String? activeDraftId,
    double? scheduleZoom,
    int? fontSize,
    bool? hasSeenOnboarding,
  }) {
    return AppSettingsModel(
      term: term ?? this.term,
      theme: theme ?? this.theme,
      gridStyle: gridStyle ?? this.gridStyle,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      activeDays: activeDays ?? this.activeDays,
      activeDraftId: activeDraftId ?? this.activeDraftId,
      scheduleZoom: scheduleZoom ?? this.scheduleZoom,
      fontSize: fontSize ?? this.fontSize,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettingsModel &&
        other.term == term &&
        other.theme == theme &&
        other.gridStyle == gridStyle &&
        other.startHour == startHour &&
        other.endHour == endHour &&
        listEquals(other.activeDays, activeDays) &&
        other.activeDraftId == activeDraftId &&
        other.scheduleZoom == scheduleZoom &&
        other.fontSize == fontSize &&
        other.hasSeenOnboarding == hasSeenOnboarding;
  }

  @override
  int get hashCode => Object.hash(
        term,
        theme,
        gridStyle,
        startHour,
        endHour,
        Object.hashAll(activeDays),
        activeDraftId,
        scheduleZoom,
        fontSize,
        hasSeenOnboarding,
      );
}

/// Estado completo sincronizado desde la base de datos local.
@immutable
class ScheduleSnapshot {
  const ScheduleSnapshot({
    required this.settings,
    required this.subjects,
    required this.drafts,
  });

  final AppSettingsModel settings;
  final List<SubjectModel> subjects;
  final List<DraftModel> drafts;

  DraftModel? get activeDraft {
    if (drafts.isEmpty) return null;
    final activeId = settings.activeDraftId;
    if (activeId == null) return drafts.first;
    for (final draft in drafts) {
      if (draft.id == activeId) return draft;
    }
    return drafts.first;
  }

  List<String> get selectedGroupIds => activeDraft?.selectedGroupIds ?? const [];

  ScheduleSnapshot copyWith({
    AppSettingsModel? settings,
    List<SubjectModel>? subjects,
    List<DraftModel>? drafts,
  }) {
    return ScheduleSnapshot(
      settings: settings ?? this.settings,
      subjects: subjects ?? this.subjects,
      drafts: drafts ?? this.drafts,
    );
  }
}
