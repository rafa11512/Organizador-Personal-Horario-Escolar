import 'package:flutter/foundation.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

/// Posicion geometrica normalizada de un bloque dentro de un dia de la cuadricula.
@immutable
class PlacedScheduleSlot {
  const PlacedScheduleSlot({
    required this.subject,
    required this.group,
    required this.slot,
    required this.columnIndex,
    required this.totalColumns,
    required this.hasCollision,
  });

  final SubjectModel subject;
  final SubjectGroupModel group;
  final ScheduleSlotModel slot;
  final int columnIndex;
  final int totalColumns;
  final bool hasCollision;
}

/// Motor puro para asignar columnas lado a lado cuando varios grupos se
/// empalman dentro de un mismo dia.
class TimetableLayoutEngine {
  TimetableLayoutEngine._();

  /// Calcula la geometria visible y acotada de un bloque dentro de la cuadricula
  /// `[startHour, endHour + 1)`. Devuelve `null` si el bloque queda fuera de
  /// rango o su altura visible es menor a [minVisibleHeight].
  static ({double top, double height, double left, double width})?
      computeBlockBounds({
    required PlacedScheduleSlot placed,
    required double columnWidth,
    required int startHour,
    required int endHour,
    required double hourHeight,
    double horizontalInset = 2.0,
    double verticalGap = 2.0,
    double minBlockHeight = 24.0,
    double minVisibleHeight = 4.0,
    double minBlockWidth = 12.0,
  }) {
    final safeEndHour = endHour < startHour ? startHour : endHour;
    final maxGridHeight = ((safeEndHour - startHour) + 1) * hourHeight;
    final baselineMinutes = startHour * 60;
    final pxPerMin = hourHeight / 60.0;

    final rawTop = (placed.slot.startMinutes - baselineMinutes) * pxPerMin;
    final rawHeight =
        (placed.slot.durationMinutes * pxPerMin).clamp(minBlockHeight, 2000.0);
    final rawBottom = rawTop + rawHeight;

    final visibleTop = rawTop.clamp(0.0, maxGridHeight);
    final visibleBottom = rawBottom.clamp(0.0, maxGridHeight);
    final visibleHeight = visibleBottom - visibleTop - verticalGap;
    if (visibleHeight < minVisibleHeight) return null;

    final colWidth = columnWidth / placed.totalColumns;
    final left = placed.columnIndex * colWidth + horizontalInset;
    final width = (colWidth - horizontalInset * 2).clamp(minBlockWidth, 2000.0);

    return (
      top: visibleTop,
      height: visibleHeight,
      left: left,
      width: width,
    );
  }

  static List<PlacedScheduleSlot> layoutDaySlots({
    required String day,
    required List<({SubjectModel subject, SubjectGroupModel group})>
        selectedGroups,
    required Set<String> collidingGroupIds,
  }) {
    final dayEntries = <({
      SubjectModel subject,
      SubjectGroupModel group,
      ScheduleSlotModel slot,
    })>[];

    for (final entry in selectedGroups) {
      for (final slot in entry.group.schedule) {
        if (slot.day == day && slot.endMinutes > slot.startMinutes) {
          dayEntries.add((
            subject: entry.subject,
            group: entry.group,
            slot: slot,
          ));
        }
      }
    }

    if (dayEntries.isEmpty) return const [];

    dayEntries.sort((a, b) {
      final byStart = a.slot.startMinutes.compareTo(b.slot.startMinutes);
      if (byStart != 0) return byStart;
      return b.slot.endMinutes.compareTo(a.slot.endMinutes);
    });

    // Agrupar por componentes conexos de traslape para que bloques que no se
    // cruzan entre si puedan usar el 100% del ancho de la columna del dia.
    final clusters = <List<({
      SubjectModel subject,
      SubjectGroupModel group,
      ScheduleSlotModel slot,
    })>>[];

    var currentCluster = <({
      SubjectModel subject,
      SubjectGroupModel group,
      ScheduleSlotModel slot,
    })>[dayEntries.first];
    var clusterEnd = dayEntries.first.slot.endMinutes;

    for (var i = 1; i < dayEntries.length; i++) {
      final item = dayEntries[i];
      if (item.slot.startMinutes < clusterEnd) {
        currentCluster.add(item);
        if (item.slot.endMinutes > clusterEnd) {
          clusterEnd = item.slot.endMinutes;
        }
      } else {
        clusters.add(currentCluster);
        currentCluster = [item];
        clusterEnd = item.slot.endMinutes;
      }
    }
    clusters.add(currentCluster);

    final placed = <PlacedScheduleSlot>[];

    for (final cluster in clusters) {
      final columnEnds = <int>[];
      final assignments = <({
        SubjectModel subject,
        SubjectGroupModel group,
        ScheduleSlotModel slot,
        int columnIndex,
      })>[];

      for (final item in cluster) {
        var assignedCol = -1;
        for (var c = 0; c < columnEnds.length; c++) {
          if (columnEnds[c] <= item.slot.startMinutes) {
            assignedCol = c;
            columnEnds[c] = item.slot.endMinutes;
            break;
          }
        }
        if (assignedCol == -1) {
          assignedCol = columnEnds.length;
          columnEnds.add(item.slot.endMinutes);
        }
        assignments.add((
          subject: item.subject,
          group: item.group,
          slot: item.slot,
          columnIndex: assignedCol,
        ));
      }

      final totalCols = columnEnds.length;
      for (final item in assignments) {
        placed.add(
          PlacedScheduleSlot(
            subject: item.subject,
            group: item.group,
            slot: item.slot,
            columnIndex: item.columnIndex,
            totalColumns: totalCols,
            hasCollision:
                totalCols > 1 || collidingGroupIds.contains(item.group.id),
          ),
        );
      }
    }

    return placed;
  }
}
