import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/domain/services/timetable_layout_engine.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_notifications.dart';
import 'package:horario_escolar/presentation/widgets/schedule_slot_block_card.dart';

/// Abre la ventana flotante comparadora de borradores lado a lado (PC y Tableta).
Future<void> showDraftComparisonDialog(
  BuildContext context, {
  required ScheduleSnapshot snapshot,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => DraftComparisonDialog(snapshot: snapshot),
  );
}

/// Comparador lado a lado entre dos propuestas de horario (ej. Opcion A vs B).
class DraftComparisonDialog extends ConsumerStatefulWidget {
  const DraftComparisonDialog({super.key, required this.snapshot});

  final ScheduleSnapshot snapshot;

  @override
  ConsumerState<DraftComparisonDialog> createState() =>
      _DraftComparisonDialogState();
}

class _DraftComparisonDialogState extends ConsumerState<DraftComparisonDialog> {
  late String _leftDraftId;
  late String _rightDraftId;

  @override
  void initState() {
    super.initState();
    final drafts = widget.snapshot.drafts;
    final activeId = widget.snapshot.activeDraft?.id;
    _leftDraftId = activeId ?? drafts.first.id;
    final second = drafts.firstWhere(
      (d) => d.id != _leftDraftId,
      orElse: () => drafts.first,
    );
    _rightDraftId = second.id;
  }

  DraftModel _resolveDraft(List<DraftModel> drafts, String id) {
    return drafts.firstWhere((d) => d.id == id, orElse: () => drafts.first);
  }

  String _formatRange(({int? earliestStartMinutes, int? latestEndMinutes}) range) {
    if (range.earliestStartMinutes == null || range.latestEndMinutes == null) {
      return 'Sin clases';
    }
    final start = TimeUtils.formatMinutesToTime(range.earliestStartMinutes!);
    final end = TimeUtils.formatMinutesToTime(range.latestEndMinutes!);
    return '$start - $end';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final liveSnapshot =
        ref.watch(scheduleSnapshotProvider).asData?.value ?? widget.snapshot;
    final drafts = liveSnapshot.drafts;

    if (drafts.isEmpty) {
      return AlertDialog(
        title: const Text('Comparar borradores'),
        content: const Text('No hay borradores disponibles para comparar.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      );
    }

    final leftDraft = _resolveDraft(drafts, _leftDraftId);
    final rightDraft = _resolveDraft(drafts, _rightDraftId);

    final activeDays = liveSnapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : liveSnapshot.settings.activeDays;

    final leftEntries = ScheduleCalculator.getSelectedGroupsForIds(
      liveSnapshot,
      leftDraft.selectedGroupIds,
    );
    final rightEntries = ScheduleCalculator.getSelectedGroupsForIds(
      liveSnapshot,
      rightDraft.selectedGroupIds,
    );
    final leftMetrics =
        ScheduleCalculator.calculateMetricsForDraft(liveSnapshot, leftDraft);
    final rightMetrics =
        ScheduleCalculator.calculateMetricsForDraft(liveSnapshot, rightDraft);
    final leftRange = ScheduleCalculator.getTimeRange(leftEntries, activeDays);
    final rightRange =
        ScheduleCalculator.getTimeRange(rightEntries, activeDays);
    final groupDiffs = ScheduleCalculator.diffDraftGroups(
      snapshot: liveSnapshot,
      leftDraft: leftDraft,
      rightDraft: rightDraft,
    );

    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;

    final bothHaveClasses =
        leftMetrics.selectedSubjectsCount > 0 &&
        rightMetrics.selectedSubjectsCount > 0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      backgroundColor: palette.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1180,
          maxHeight: size.height * 0.90,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
              decoration: BoxDecoration(
                color: palette.sidebarBg,
                border: Border(bottom: BorderSide(color: palette.borderColor)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.compare_arrows_rounded,
                    size: 22,
                    color: palette.accentPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Comparador de Borradores',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.textMain,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Selectores de borradores a comparar
                    Row(
                      children: [
                        Expanded(
                          child: _DraftPickerDropdown(
                            label: 'Propuesta Izquierda',
                            selectedId: leftDraft.id,
                            drafts: drafts,
                            palette: palette,
                            onChanged: (val) =>
                                setState(() => _leftDraftId = val),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton.outlined(
                          tooltip: 'Intercambiar lados',
                          onPressed: () {
                            setState(() {
                              final tmp = _leftDraftId;
                              _leftDraftId = _rightDraftId;
                              _rightDraftId = tmp;
                            });
                          },
                          icon: const Icon(Icons.swap_horiz_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DraftPickerDropdown(
                            label: 'Propuesta Derecha',
                            selectedId: rightDraft.id,
                            drafts: drafts,
                            palette: palette,
                            onChanged: (val) =>
                                setState(() => _rightDraftId = val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Resumen comparativo rapido
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.bgSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Comparativa rapida',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textMain,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _ComparisonMetricRow(
                            label: 'Horas muertas',
                            leftValue:
                                '${leftMetrics.gapHours.toStringAsFixed(leftMetrics.gapHours % 1 == 0 ? 0 : 1)} hrs',
                            rightValue:
                                '${rightMetrics.gapHours.toStringAsFixed(rightMetrics.gapHours % 1 == 0 ? 0 : 1)} hrs',
                            leftHighlight: bothHaveClasses &&
                                leftMetrics.gapHours < rightMetrics.gapHours,
                            rightHighlight: bothHaveClasses &&
                                rightMetrics.gapHours < leftMetrics.gapHours,
                            palette: palette,
                          ),
                          _ComparisonMetricRow(
                            label: 'Entrada / Salida',
                            leftValue: _formatRange(leftRange),
                            rightValue: _formatRange(rightRange),
                            palette: palette,
                          ),
                          _ComparisonMetricRow(
                            label: 'Promedio profesores',
                            leftValue: leftMetrics.averageProfessorRating
                                .toStringAsFixed(1),
                            rightValue: rightMetrics.averageProfessorRating
                                .toStringAsFixed(1),
                            leftHighlight: leftMetrics.averageProfessorRating >
                                rightMetrics.averageProfessorRating,
                            rightHighlight: rightMetrics.averageProfessorRating >
                                leftMetrics.averageProfessorRating,
                            palette: palette,
                          ),
                          _ComparisonMetricRow(
                            label: 'Carga y creditos',
                            leftValue:
                                '${leftMetrics.selectedSubjectsCount} mat · ${leftMetrics.totalCredits} cred · ${leftMetrics.totalHoursPerWeek}h',
                            rightValue:
                                '${rightMetrics.selectedSubjectsCount} mat · ${rightMetrics.totalCredits} cred · ${rightMetrics.totalHoursPerWeek}h',
                            palette: palette,
                          ),
                          _ComparisonMetricRow(
                            label: 'Estado empalmes',
                            leftValue: leftMetrics.hasCollisions
                                ? 'Con empalmes'
                                : 'Sin empalmes',
                            rightValue: rightMetrics.hasCollisions
                                ? 'Con empalmes'
                                : 'Sin empalmes',
                            leftHighlight: bothHaveClasses &&
                                !leftMetrics.hasCollisions &&
                                rightMetrics.hasCollisions,
                            rightHighlight: bothHaveClasses &&
                                !rightMetrics.hasCollisions &&
                                leftMetrics.hasCollisions,
                            leftIsDanger: leftMetrics.hasCollisions,
                            rightIsDanger: rightMetrics.hasCollisions,
                            palette: palette,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Diferencias de grupos por materia
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.bgSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Diferencias de grupos (${groupDiffs.length})',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textMain,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (groupDiffs.isEmpty)
                            Text(
                              'Ambos borradores tienen exactamente los mismos grupos seleccionados.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: palette.textMuted,
                              ),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: groupDiffs.map((diff) {
                                final color = parseHexColor(
                                  diff.subject.colorHex,
                                );
                                final leftLabel = diff.leftGroup != null
                                    ? 'Gpo ${diff.leftGroup!.groupCode}'
                                    : 'Sin grupo';
                                final rightLabel = diff.rightGroup != null
                                    ? 'Gpo ${diff.rightGroup!.groupCode}'
                                    : 'Sin grupo';
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.bgCard,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: palette.borderColor,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        '${diff.subject.name}: ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textMain,
                                        ),
                                      ),
                                      Text(
                                        '$leftLabel -> $rightLabel',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.accentPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(growable: false),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Dos vistas de horario frente a frente
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _ComparisonSchedulePane(
                              draft: leftDraft,
                              isActive:
                                  leftDraft.id == liveSnapshot.activeDraft?.id,
                              snapshot: liveSnapshot,
                              entries: leftEntries,
                              metrics: leftMetrics,
                              onActivate: () => _activateDraft(leftDraft),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ComparisonSchedulePane(
                              draft: rightDraft,
                              isActive:
                                  rightDraft.id == liveSnapshot.activeDraft?.id,
                              snapshot: liveSnapshot,
                              entries: rightEntries,
                              metrics: rightMetrics,
                              onActivate: () => _activateDraft(rightDraft),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _ComparisonSchedulePane(
                        draft: leftDraft,
                        isActive: leftDraft.id == liveSnapshot.activeDraft?.id,
                        snapshot: liveSnapshot,
                        entries: leftEntries,
                        metrics: leftMetrics,
                        onActivate: () => _activateDraft(leftDraft),
                      ),
                      const SizedBox(height: 12),
                      _ComparisonSchedulePane(
                        draft: rightDraft,
                        isActive:
                            rightDraft.id == liveSnapshot.activeDraft?.id,
                        snapshot: liveSnapshot,
                        entries: rightEntries,
                        metrics: rightMetrics,
                        onActivate: () => _activateDraft(rightDraft),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _activateDraft(DraftModel draft) async {
    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.switchDraft(draft.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSuccessNotification(context, 'Borrador "${draft.name}" activado.');
  }
}

class _DraftPickerDropdown extends StatelessWidget {
  const _DraftPickerDropdown({
    required this.label,
    required this.selectedId,
    required this.drafts,
    required this.palette,
    required this.onChanged,
  });

  final String label;
  final String selectedId;
  final List<DraftModel> drafts;
  final AppPalette palette;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, isDense: true),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: drafts.any((d) => d.id == selectedId)
              ? selectedId
              : drafts.first.id,
          isDense: true,
          isExpanded: true,
          dropdownColor: palette.bgCard,
          items: drafts
              .map(
                (d) => DropdownMenuItem<String>(
                  value: d.id,
                  child: Text(d.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(growable: false),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _ComparisonMetricRow extends StatelessWidget {
  const _ComparisonMetricRow({
    required this.label,
    required this.leftValue,
    required this.rightValue,
    required this.palette,
    this.leftHighlight = false,
    this.rightHighlight = false,
    this.leftIsDanger = false,
    this.rightIsDanger = false,
  });

  final String label;
  final String leftValue;
  final String rightValue;
  final AppPalette palette;
  final bool leftHighlight;
  final bool rightHighlight;
  final bool leftIsDanger;
  final bool rightIsDanger;

  Color _valueColor({required bool highlight, required bool isDanger}) {
    if (isDanger) return palette.danger;
    if (highlight) return palette.success;
    return palette.textMain;
  }

  @override
  Widget build(BuildContext context) {
    const tabular = [FontFeature.tabularFigures()];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              leftValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: leftHighlight || leftIsDanger
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: _valueColor(
                  highlight: leftHighlight,
                  isDanger: leftIsDanger,
                ),
                fontFeatures: tabular,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: palette.textMuted),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              rightValue,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: rightHighlight || rightIsDanger
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: _valueColor(
                  highlight: rightHighlight,
                  isDanger: rightIsDanger,
                ),
                fontFeatures: tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonSchedulePane extends StatelessWidget {
  const _ComparisonSchedulePane({
    required this.draft,
    required this.isActive,
    required this.snapshot,
    required this.entries,
    required this.metrics,
    required this.onActivate,
  });

  final DraftModel draft;
  final bool isActive;
  final ScheduleSnapshot snapshot;
  final List<SelectedGroupEntry> entries;
  final ScheduleMetrics metrics;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final startHour = snapshot.settings.startHour;
    final endHour = snapshot.settings.endHour < startHour
        ? startHour
        : snapshot.settings.endHour;
    final totalHours = (endHour - startHour) + 1;
    const hourHeight = 26.0;
    const timeWidth = 40.0;
    final bodyHeight = totalHours * hourHeight;
    final selectedPairs = entries
        .map((e) => (subject: e.subject, group: e.group))
        .toList(growable: false);

    return Container(
      decoration: BoxDecoration(
        color: palette.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? palette.accentPrimary : palette.borderColor,
          width: isActive ? 1.6 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: palette.timetableHeaderBg,
              border: Border(
                bottom: BorderSide(color: palette.timetableHeaderBorder),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    draft.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.timetableHeaderText,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accentLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Activo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.accentPrimary,
                      ),
                    ),
                  )
                else
                  FilledButton.tonal(
                    onPressed: onActivate,
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                    ),
                    child: const Text('Activar', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final dayWidth =
                  ((constraints.maxWidth - timeWidth) / activeDays.length)
                      .clamp(48.0, 240.0);
              return Column(
                children: [
                  SizedBox(
                    height: 26,
                    child: Row(
                      children: [
                        SizedBox(
                          width: timeWidth,
                          child: Center(
                            child: Text(
                              'Hr',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textMuted,
                              ),
                            ),
                          ),
                        ),
                        for (final day in activeDays)
                          Container(
                            width: dayWidth,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(color: palette.borderColor),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textMain,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: palette.borderColor),
                  SizedBox(
                    height: bodyHeight,
                    child: Stack(
                      children: [
                        for (var h = 0; h < totalHours; h++)
                          Positioned(
                            top: h * hourHeight,
                            left: 0,
                            right: 0,
                            height: hourHeight,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: palette.borderColor.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: SizedBox(
                                  width: timeWidth,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text(
                                      (startHour + h).toString().padLeft(2, '0'),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: palette.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        for (var dIdx = 0; dIdx < activeDays.length; dIdx++)
                          Positioned(
                            top: 0,
                            left: timeWidth + dIdx * dayWidth,
                            width: dayWidth,
                            height: bodyHeight,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: palette.borderColor),
                                ),
                              ),
                              child: Stack(
                                children: _buildDayBlocks(
                                  day: activeDays[dIdx],
                                  dayWidth: dayWidth,
                                  startHour: startHour,
                                  endHour: endHour,
                                  hourHeight: hourHeight,
                                  selectedPairs: selectedPairs,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDayBlocks({
    required String day,
    required double dayWidth,
    required int startHour,
    required int endHour,
    required double hourHeight,
    required List<({SubjectModel subject, SubjectGroupModel group})>
        selectedPairs,
  }) {
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedPairs,
      collidingGroupIds: metrics.collidingGroupIds,
    );

    final widgets = <Widget>[];
    for (final placed in placedSlots) {
      final bounds = TimetableLayoutEngine.computeBlockBounds(
        placed: placed,
        columnWidth: dayWidth,
        startHour: startHour,
        endHour: endHour,
        hourHeight: hourHeight,
        horizontalInset: 1.0,
        verticalGap: 1.0,
        minBlockHeight: 12.0,
        minVisibleHeight: 4.0,
        minBlockWidth: 10.0,
      );
      if (bounds == null) continue;

      widgets.add(
        Positioned(
          top: bounds.top,
          left: bounds.left,
          width: bounds.width,
          height: bounds.height,
          child: ScheduleSlotBlockCard(
            title: placed.subject.name,
            timeAndGroup:
                '${TimeUtils.formatMinutesToTime(placed.slot.startMinutes)} | ${placed.group.groupCode}',
            classroom: '',
            baseColor: parseHexColor(placed.subject.colorHex),
            gridStyle: 'default',
            visibleHeight: bounds.height,
            hasCollision: placed.hasCollision,
          ),
        ),
      );
    }
    return widgets;
  }
}
