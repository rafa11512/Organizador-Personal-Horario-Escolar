import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';

/// Sincroniza el horario activo hacia el widget nativo de inicio en Android.
class AndroidWidgetService {
  AndroidWidgetService._();

  static const MethodChannel _channel = MethodChannel(
    'io.github.rafa11512.horarioescolar/widget',
  );
  static String? _lastSyncedPayload;

  /// Construye la representacion JSON compacta por dia para el widget Android.
  static String buildPayloadJson(
    ScheduleSnapshot snapshot,
    ScheduleMetrics metrics,
  ) {
    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final selectedEntries = ScheduleCalculator.getSelectedGroups(snapshot);

    final daysMap = <String, List<Map<String, dynamic>>>{
      for (final day in AppConstants.allDays) day: <Map<String, dynamic>>[],
    };

    for (final entry in selectedEntries) {
      for (final slot in entry.group.schedule) {
        if (!daysMap.containsKey(slot.day)) continue;
        daysMap[slot.day]!.add(<String, dynamic>{
          'subject': entry.subject.name,
          'group': entry.group.groupCode,
          'classroom': entry.group.classroom,
          'color': entry.subject.colorHex,
          'startMinutes': slot.startMinutes,
          'start': TimeUtils.formatMinutesToTime(slot.startMinutes),
          'end': TimeUtils.formatMinutesToTime(slot.endMinutes),
        });
      }
    }

    for (final list in daysMap.values) {
      list.sort(
        (a, b) => (a['startMinutes'] as int).compareTo(b['startMinutes'] as int),
      );
    }

    final draftName = snapshot.activeDraft?.name ?? 'Horario Escolar';
    final summaryText =
        '${metrics.selectedSubjectsCount} mat · ${metrics.totalHoursPerWeek} hrs · ${metrics.totalCredits} cred';

    return jsonEncode(<String, dynamic>{
      'draftName': draftName,
      'term': snapshot.settings.term,
      'hasCollisions': metrics.hasCollisions,
      'summaryText': summaryText,
      'activeDays': activeDays,
      'days': daysMap,
    });
  }

  /// Envia el estado actual al widget nativo cuando se ejecuta en Android.
  static Future<void> syncIfAndroid(
    ScheduleSnapshot snapshot,
    ScheduleMetrics metrics,
  ) async {
    if (!Platform.isAndroid) return;
    final payload = buildPayloadJson(snapshot, metrics);
    if (payload == _lastSyncedPayload) return;
    try {
      await _channel.invokeMethod<bool>(
        'updateScheduleWidget',
        <String, Object>{'payload': payload},
      );
      _lastSyncedPayload = payload;
    } on PlatformException {
      // Ignorar si la plataforma nativa aun no inicializo o en pruebas.
    } on MissingPluginException {
      // Ignorar en entornos sin canal de plataforma (ej. tests en host).
    }
  }
}
