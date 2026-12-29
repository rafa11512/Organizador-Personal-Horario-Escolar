import 'package:flutter/foundation.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

/// Par materia + grupo seleccionado dentro de un horario activo.
@immutable
class SelectedGroupEntry {
  const SelectedGroupEntry({required this.subject, required this.group});

  final SubjectModel subject;
  final SubjectGroupModel group;
}

/// Metricas calculadas en tiempo real para el horario seleccionado.
@immutable
class ScheduleMetrics {
  const ScheduleMetrics({
    required this.selectedSubjectsCount,
    required this.selectedGroupsCount,
    required this.totalHoursPerWeek,
    required this.scheduledHoursPerWeek,
    required this.totalCredits,
    required this.averageProfessorRating,
    required this.gapHours,
    required this.collidingGroupIds,
  });

  final int selectedSubjectsCount;
  final int selectedGroupsCount;
  final int totalHoursPerWeek;
  final double scheduledHoursPerWeek;
  final int totalCredits;
  final double averageProfessorRating;
  final double gapHours;
  final Set<String> collidingGroupIds;

  bool get hasCollisions => collidingGroupIds.isNotEmpty;
}

/// Diferencia de seleccion de grupo para una misma materia entre dos borradores.
@immutable
class DraftGroupDiff {
  const DraftGroupDiff({
    required this.subject,
    required this.leftGroup,
    required this.rightGroup,
  });

  final SubjectModel subject;
  final SubjectGroupModel? leftGroup;
  final SubjectGroupModel? rightGroup;
}

/// Servicio puro para calculos de carga academica, empalmes y horas muertas.
class ScheduleCalculator {
  ScheduleCalculator._();

  /// Resuelve los grupos actualmente seleccionados dentro del borrador activo.
  static List<SelectedGroupEntry> getSelectedGroups(ScheduleSnapshot snapshot) {
    return getSelectedGroupsForIds(snapshot, snapshot.selectedGroupIds);
  }

  /// Resuelve los grupos seleccionados para un listado concreto de IDs de grupo.
  static List<SelectedGroupEntry> getSelectedGroupsForIds(
    ScheduleSnapshot snapshot,
    List<String> selectedGroupIds,
  ) {
    final selectedSet = selectedGroupIds.toSet();
    final entries = <SelectedGroupEntry>[];

    for (final subject in snapshot.subjects) {
      for (final group in subject.groups) {
        if (selectedSet.contains(group.id)) {
          entries.add(SelectedGroupEntry(subject: subject, group: group));
        }
      }
    }
    return entries;
  }

  /// Obtiene la hora de inicio mas temprana y la hora de salida mas tardia
  /// entre los bloques contenidos en [activeDays].
  static ({int? earliestStartMinutes, int? latestEndMinutes}) getTimeRange(
    List<SelectedGroupEntry> selectedGroups,
    List<String> activeDays,
  ) {
    final activeSet = activeDays.toSet();
    int? earliest;
    int? latest;

    for (final entry in selectedGroups) {
      for (final slot in entry.group.schedule) {
        if (!activeSet.contains(slot.day)) continue;
        if (slot.endMinutes <= slot.startMinutes) continue;
        if (earliest == null || slot.startMinutes < earliest) {
          earliest = slot.startMinutes;
        }
        if (latest == null || slot.endMinutes > latest) {
          latest = slot.endMinutes;
        }
      }
    }
    return (earliestStartMinutes: earliest, latestEndMinutes: latest);
  }

  /// Calcula las metricas para cualquier [DraftModel] especifico del snapshot.
  static ScheduleMetrics calculateMetricsForDraft(
    ScheduleSnapshot snapshot,
    DraftModel draft,
  ) {
    return _calculateMetricsFromEntries(
      selected: getSelectedGroupsForIds(snapshot, draft.selectedGroupIds),
      activeDays: snapshot.settings.activeDays,
    );
  }

  /// Devuelve las materias donde [leftDraft] y [rightDraft] difieren en grupo.
  static List<DraftGroupDiff> diffDraftGroups({
    required ScheduleSnapshot snapshot,
    required DraftModel leftDraft,
    required DraftModel rightDraft,
  }) {
    final leftSet = leftDraft.selectedGroupIds.toSet();
    final rightSet = rightDraft.selectedGroupIds.toSet();
    final diffs = <DraftGroupDiff>[];

    for (final subject in snapshot.subjects) {
      SubjectGroupModel? leftGroup;
      SubjectGroupModel? rightGroup;
      for (final group in subject.groups) {
        if (leftGroup == null && leftSet.contains(group.id)) {
          leftGroup = group;
        }
        if (rightGroup == null && rightSet.contains(group.id)) {
          rightGroup = group;
        }
      }
      if (leftGroup?.id != rightGroup?.id) {
        diffs.add(
          DraftGroupDiff(
            subject: subject,
            leftGroup: leftGroup,
            rightGroup: rightGroup,
          ),
        );
      }
    }
    return diffs;
  }

  /// Detecta todos los IDs de grupos cuyos bloques horarios se empalman en un
  /// mismo dia.
  static Set<String> detectCollidingGroupIds(
    List<SelectedGroupEntry> selectedGroups,
  ) {
    final collidingIds = <String>{};
    final byDay = <String, List<({String groupId, int start, int end})>>{};

    for (final entry in selectedGroups) {
      for (final slot in entry.group.schedule) {
        byDay.putIfAbsent(slot.day, () => []).add((
          groupId: entry.group.id,
          start: slot.startMinutes,
          end: slot.endMinutes,
        ));
      }
    }

    for (final daySlots in byDay.values) {
      for (var i = 0; i < daySlots.length; i++) {
        for (var j = i + 1; j < daySlots.length; j++) {
          final a = daySlots[i];
          final b = daySlots[j];
          if (TimeUtils.slotsOverlap(a.start, a.end, b.start, b.end)) {
            collidingIds.add(a.groupId);
            collidingIds.add(b.groupId);
          }
        }
      }
    }

    return collidingIds;
  }

  /// Calcula los minutos muertos totales entre bloques dentro de los dias activos.
  ///
  /// Los bloques traslapados en un mismo dia se fusionan antes de sumar los
  /// huecos intermedios para evitar valores negativos.
  static int calculateGapMinutes(
    List<SelectedGroupEntry> selectedGroups,
    List<String> activeDays,
  ) {
    final activeSet = activeDays.toSet();
    final byDay = <String, List<({int start, int end})>>{};

    for (final entry in selectedGroups) {
      for (final slot in entry.group.schedule) {
        if (!activeSet.contains(slot.day)) continue;
        if (slot.endMinutes <= slot.startMinutes) continue;
        byDay.putIfAbsent(slot.day, () => []).add((
          start: slot.startMinutes,
          end: slot.endMinutes,
        ));
      }
    }

    var totalGapMinutes = 0;

    for (final daySlots in byDay.values) {
      if (daySlots.length < 2) continue;
      daySlots.sort((a, b) => a.start.compareTo(b.start));

      var mergedEnd = daySlots.first.end;
      for (var i = 1; i < daySlots.length; i++) {
        final next = daySlots[i];
        if (next.start > mergedEnd) {
          totalGapMinutes += next.start - mergedEnd;
          mergedEnd = next.end;
        } else if (next.end > mergedEnd) {
          mergedEnd = next.end;
        }
      }
    }

    return totalGapMinutes;
  }

  /// Calcula todas las metricas consolidadas para un [ScheduleSnapshot].
  static ScheduleMetrics calculateMetrics(ScheduleSnapshot snapshot) {
    return _calculateMetricsFromEntries(
      selected: getSelectedGroups(snapshot),
      activeDays: snapshot.settings.activeDays,
    );
  }

  static ScheduleMetrics _calculateMetricsFromEntries({
    required List<SelectedGroupEntry> selected,
    required List<String> activeDays,
  }) {
    final collidingIds = detectCollidingGroupIds(selected);

    final uniqueSubjectIds = <String>{};
    var totalCredits = 0;
    var totalHoursPerWeek = 0;
    var totalScheduledMinutes = 0;
    var ratingSum = 0.0;
    var ratedCount = 0;

    for (final entry in selected) {
      if (uniqueSubjectIds.add(entry.subject.id)) {
        totalCredits += entry.subject.credits;
        totalHoursPerWeek += entry.subject.hoursPerWeek;
      }

      for (final slot in entry.group.schedule) {
        totalScheduledMinutes += slot.durationMinutes;
      }

      if (entry.group.professorRating > 0) {
        ratingSum += entry.group.professorRating;
        ratedCount++;
      }
    }

    final gapMinutes = calculateGapMinutes(selected, activeDays);

    return ScheduleMetrics(
      selectedSubjectsCount: uniqueSubjectIds.length,
      selectedGroupsCount: selected.length,
      totalHoursPerWeek: totalHoursPerWeek,
      scheduledHoursPerWeek: totalScheduledMinutes / 60.0,
      totalCredits: totalCredits,
      averageProfessorRating: ratedCount == 0 ? 0.0 : ratingSum / ratedCount,
      gapHours: gapMinutes / 60.0,
      collidingGroupIds: collidingIds,
    );
  }
}
