import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/domain/services/timetable_layout_engine.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/screens/manage_subjects_screen.dart';
import 'package:horario_escolar/presentation/widgets/draft_comparison_dialog.dart';
import 'package:horario_escolar/presentation/widgets/materias_grupos_panel.dart';
import 'package:horario_escolar/presentation/widgets/resumen_carga_card.dart';
import 'package:horario_escolar/presentation/widgets/schedule_export_actions.dart';
import 'package:horario_escolar/presentation/widgets/schedule_slot_block_card.dart';
import 'package:horario_escolar/presentation/widgets/schedule_undo_helper.dart';

/// Normaliza y persiste el zoom del horario en SQLite con actualizacion optimista.
Future<void> persistScheduleZoom(
  BuildContext context,
  WidgetRef ref,
  double nextZoom,
) async {
  final normalized =
      (nextZoom.clamp(
                AppConstants.minScheduleZoom,
                AppConstants.maxScheduleZoom,
              ) *
              10)
          .round() /
      10.0;
  ref.read(scheduleZoomOverrideProvider.notifier).setPending(normalized);
  final repo = await ref.read(scheduleRepositoryProvider.future);
  await repo.updateSettings(scheduleZoom: normalized);
  if (!context.mounted) return;
  if (ref.read(scheduleZoomOverrideProvider) == normalized) {
    ref.read(scheduleZoomOverrideProvider.notifier).setPending(null);
  }
}

/// Pantalla principal del visualizador semanal de horario y gestor de borradores.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({
    super.key,
    required this.snapshot,
    required this.metrics,
    required this.isWideDesktop,
  });

  final ScheduleSnapshot snapshot;
  final ScheduleMetrics metrics;
  final bool isWideDesktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final pendingZoom = ref.watch(scheduleZoomOverrideProvider);
    final zoom = pendingZoom ?? snapshot.settings.scheduleZoom;
    final mobileDayMode = ref.watch(mobileDayViewModeProvider);
    final highlightGapHours = ref.watch(highlightGapHoursProvider);
    final hoveredGroupId = isWideDesktop
        ? ref.watch(hoveredPreviewGroupIdProvider)
        : null;
    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final selectedDayRaw = ref.watch(selectedMobileDayProvider);
    final selectedDay = activeDays.contains(selectedDayRaw)
        ? selectedDayRaw
        : activeDays.first;

    final selectedEntries = ScheduleCalculator.getSelectedGroups(
      snapshot,
    ).map((e) => (subject: e.subject, group: e.group)).toList(growable: false);
    final hoveredPreviewEntry = _resolveHoveredPreviewEntry(
      snapshot: snapshot,
      hoveredGroupId: hoveredGroupId,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactScreen = constraints.maxWidth < 680;
        final useScrollableLayout = constraints.maxHeight < 460;

        final headerControls = <Widget>[
          _ScheduleToolbar(
            snapshot: snapshot,
            metrics: metrics,
            isWideDesktop: isWideDesktop,
            isCompactScreen: isCompactScreen,
            zoom: zoom,
            mobileDayMode: mobileDayMode,
            onOpenGroupsSheet: () => _openGroupsSheet(context),
          ),
          if (!isWideDesktop)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: ResumenCargaCard(metrics: metrics, compact: true),
            ),
          if (isCompactScreen && mobileDayMode)
            _MobileDayPickerBar(
              activeDays: activeDays,
              selectedDay: selectedDay,
              onSelect: (day) =>
                  ref.read(selectedMobileDayProvider.notifier).select(day),
            ),
        ];

        final scheduleSurface = Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            decoration: BoxDecoration(
              color: palette.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: isCompactScreen && mobileDayMode
                ? _MobileDayPager(
                    activeDays: activeDays,
                    selectedDay: selectedDay,
                    onDayChanged: (day) => ref
                        .read(selectedMobileDayProvider.notifier)
                        .select(day),
                    dayBuilder: (day) => _SingleDayTimelineView(
                      day: day,
                      snapshot: snapshot,
                      selectedEntries: selectedEntries,
                      collidingGroupIds: metrics.collidingGroupIds,
                      highlightGaps: highlightGapHours,
                      onTapSlot: (placed) =>
                          _showSlotDetailDialog(context, ref, placed),
                      onLongPressSlot: (placed) =>
                          _showMobileSlotQuickActionsSheet(
                            context,
                            ref,
                            placed,
                          ),
                    ),
                  )
                : _WeeklyTimetableGrid(
                    snapshot: snapshot,
                    selectedEntries: selectedEntries,
                    collidingGroupIds: metrics.collidingGroupIds,
                    zoom: zoom,
                    highlightGaps: highlightGapHours,
                    hoveredPreviewEntry: hoveredPreviewEntry,
                    onZoomCommitted: (nextZoom) =>
                        persistScheduleZoom(context, ref, nextZoom),
                    onTapSlot: (placed) =>
                        _showSlotDetailDialog(context, ref, placed),
                  ),
          ),
        );

        if (useScrollableLayout) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ...headerControls,
                SizedBox(height: 280, child: scheduleSurface),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...headerControls,
            Expanded(child: scheduleSurface),
          ],
        );
      },
    );
  }

  Future<void> _openGroupsSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) {
        return SizedBox(
          height: MediaQuery.of(sheetCtx).size.height * 0.78,
          child: Consumer(
            builder: (ctx, ref, _) {
              final latest =
                  ref.watch(scheduleSnapshotProvider).asData?.value ?? snapshot;
              final latestMetrics =
                  ref.watch(scheduleMetricsProvider).asData?.value ?? metrics;
              return MateriasGruposPanel(
                snapshot: latest,
                isBottomSheet: true,
                liveMetrics: latestMetrics,
                onClose: () => Navigator.of(sheetCtx).pop(),
              );
            },
          ),
        );
      },
    );
  }

  ({SubjectModel subject, SubjectGroupModel group})?
  _resolveHoveredPreviewEntry({
    required ScheduleSnapshot snapshot,
    required String? hoveredGroupId,
  }) {
    if (hoveredGroupId == null ||
        snapshot.selectedGroupIds.contains(hoveredGroupId)) {
      return null;
    }
    for (final subject in snapshot.subjects) {
      for (final group in subject.groups) {
        if (group.id == hoveredGroupId) {
          return (subject: subject, group: group);
        }
      }
    }
    return null;
  }

  Future<void> _removeGroupWithUndo(
    BuildContext context,
    WidgetRef ref,
    PlacedScheduleSlot placed,
  ) {
    return ScheduleUndoHelper.runDestructiveWithUndo(
      context: context,
      ref: ref,
      undoLabel:
          'quitar ${placed.subject.name} (Gpo ${placed.group.groupCode})',
      successMessage:
          'Grupo ${placed.group.groupCode} de ${placed.subject.name} quitado del horario.',
      action: (repo) async {
        await repo.toggleGroupInActiveDraft(placed.group.id);
        return true;
      },
    );
  }

  Future<void> _showMobileSlotQuickActionsSheet(
    BuildContext context,
    WidgetRef ref,
    PlacedScheduleSlot placed,
  ) {
    final palette = AppPalette.of(context);
    final subjectColor = parseHexColor(placed.subject.colorHex);
    final startStr = TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
    final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);

    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: subjectColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          placed.subject.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.textMain,
                          ),
                        ),
                        Text(
                          'Grupo ${placed.group.groupCode} | ${placed.slot.day} $startStr-$endStr',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: palette.borderColor),
              ListTile(
                leading: Icon(
                  Icons.swap_horiz_rounded,
                  color: palette.accentPrimary,
                ),
                title: const Text('Cambiar de grupo'),
                subtitle: Text(
                  '${placed.subject.groups.length} grupos disponibles en esta materia',
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _showQuickGroupSwitcherSheet(
                    context,
                    ref,
                    placed.subject,
                    placed.group,
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.edit_outlined, color: palette.textMain),
                title: const Text('Editar grupo'),
                subtitle: const Text('Modificar horario, aula o docente'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  showGroupEditorDialog(
                    context,
                    ref,
                    subjectId: placed.subject.id,
                    existing: placed.group,
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.visibility_off_outlined,
                  color: palette.danger,
                ),
                title: Text(
                  'Quitar del horario',
                  style: TextStyle(color: palette.danger),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _removeGroupWithUndo(context, ref, placed);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showQuickGroupSwitcherSheet(
    BuildContext context,
    WidgetRef ref,
    SubjectModel subject,
    SubjectGroupModel currentGroup,
  ) {
    final palette = AppPalette.of(context);
    final selectedOtherEntries = ScheduleCalculator.getSelectedGroups(
      snapshot,
    ).where((e) => e.group.id != currentGroup.id).toList(growable: false);

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.65,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Cambiar grupo - ${subject.name}',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textMain,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Selecciona otro grupo para reemplazar al Grupo ${currentGroup.groupCode}.',
                  style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: subject.groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final candidate = subject.groups[idx];
                      final isCurrent = candidate.id == currentGroup.id;
                      final wouldCollide =
                          !isCurrent &&
                          candidate.schedule.any((cSlot) {
                            return selectedOtherEntries.any((entry) {
                              return entry.group.schedule.any(
                                (oSlot) =>
                                    oSlot.day == cSlot.day &&
                                    TimeUtils.slotsOverlap(
                                      cSlot.startMinutes,
                                      cSlot.endMinutes,
                                      oSlot.startMinutes,
                                      oSlot.endMinutes,
                                    ),
                              );
                            });
                          });
                      final scheduleText = candidate.schedule.isEmpty
                          ? 'Sin horario'
                          : candidate.schedule
                                .map(
                                  (s) =>
                                      '${s.day} ${TimeUtils.formatMinutesToTime(s.startMinutes)}-${TimeUtils.formatMinutesToTime(s.endMinutes)}',
                                )
                                .join(' | ');

                      return Material(
                        color: isCurrent
                            ? palette.accentLight
                            : palette.bgSecondary,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: isCurrent
                              ? null
                              : () async {
                                  final draftId = snapshot.activeDraft?.id;
                                  Navigator.of(sheetCtx).pop();
                                  if (draftId == null) return;
                                  final nextIds = <String>[
                                    for (final id in snapshot.selectedGroupIds)
                                      if (id != currentGroup.id) id,
                                    candidate.id,
                                  ];
                                  final repo = await ref.read(
                                    scheduleRepositoryProvider.future,
                                  );
                                  await repo.setSelectedGroupsForDraft(
                                    draftId: draftId,
                                    groupIds: nextIds,
                                  );
                                },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isCurrent
                                    ? palette.accentPrimary
                                    : (wouldCollide
                                          ? palette.dangerBorder
                                          : palette.borderColor),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Grupo ${candidate.groupCode}'
                                        '${candidate.professor.isNotEmpty ? " - ${candidate.professor}" : ""}',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textMain,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        scheduleText,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (isCurrent)
                                  Text(
                                    'Actual',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.accentPrimary,
                                    ),
                                  )
                                else if (wouldCollide)
                                  Text(
                                    'Empalme',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.danger,
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: palette.textMuted,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    child: const Text('Cerrar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showSlotDetailDialog(
    BuildContext context,
    WidgetRef ref,
    PlacedScheduleSlot placed,
  ) {
    final palette = AppPalette.of(context);
    final subjectColor = parseHexColor(placed.subject.colorHex);
    final startStr = TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
    final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);

    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: subjectColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                placed.subject.name,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailLine(
              label: 'Clave / Grupo',
              value:
                  '${placed.subject.code.isEmpty ? "-" : placed.subject.code} - Grupo ${placed.group.groupCode}',
            ),
            _DetailLine(
              label: 'Horario',
              value: '${placed.slot.day} $startStr - $endStr',
            ),
            _DetailLine(
              label: 'Aula',
              value: placed.group.classroom.isEmpty
                  ? 'Sin aula asignada'
                  : placed.group.classroom,
            ),
            _DetailLine(
              label: 'Profesor',
              value: placed.group.professor.isEmpty
                  ? 'Sin asignar'
                  : placed.group.professor,
            ),
            _DetailLine(
              label: 'Calificacion',
              value: placed.group.professorRating > 0
                  ? '${placed.group.professorRating.toStringAsFixed(1)} / 5.0'
                  : 'Sin calificar',
            ),
            if (placed.hasCollision) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.dangerLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.dangerBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: palette.danger,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Este grupo presenta empalme con otra materia seleccionada.',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (placed.subject.groups.length > 1)
            TextButton.icon(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                _showQuickGroupSwitcherSheet(
                  context,
                  ref,
                  placed.subject,
                  placed.group,
                );
              },
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('Cambiar grupo'),
            ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              showGroupEditorDialog(
                context,
                ref,
                subjectId: placed.subject.id,
                existing: placed.group,
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Editar'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _removeGroupWithUndo(context, ref, placed);
            },
            icon: const Icon(Icons.visibility_off_outlined, size: 18),
            label: const Text('Quitar del horario'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text.rich(
        TextSpan(
          style: TextStyle(fontSize: 13.5, color: palette.textMain),
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: palette.textMuted,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _ScheduleToolbar extends ConsumerWidget {
  const _ScheduleToolbar({
    required this.snapshot,
    required this.metrics,
    required this.isWideDesktop,
    required this.isCompactScreen,
    required this.zoom,
    required this.mobileDayMode,
    required this.onOpenGroupsSheet,
  });

  final ScheduleSnapshot snapshot;
  final ScheduleMetrics metrics;
  final bool isWideDesktop;
  final bool isCompactScreen;
  final double zoom;
  final bool mobileDayMode;
  final VoidCallback onOpenGroupsSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final activeDraft = snapshot.activeDraft;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mi Horario',
                    style: TextStyle(
                      fontSize: isCompactScreen ? 18 : 21,
                      fontWeight: FontWeight.w700,
                      color: palette.textMain,
                    ),
                  ),
                  Text(
                    snapshot.settings.term,
                    style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              // Selector estructurado de borradores
              _DraftSelectorMenu(
                drafts: snapshot.drafts,
                activeDraft: activeDraft,
                onSelected: (draftId) async {
                  final repo = await ref.read(
                    scheduleRepositoryProvider.future,
                  );
                  await repo.switchDraft(draftId);
                },
              ),
              IconButton.outlined(
                tooltip: 'Nuevo borrador',
                visualDensity: VisualDensity.compact,
                onPressed: () => _createDraftDialog(context, ref),
                icon: const Icon(Icons.add, size: 18),
              ),
              if (activeDraft != null) ...[
                IconButton.outlined(
                  tooltip: 'Renombrar borrador',
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      _renameDraftDialog(context, ref, activeDraft),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                ),
                if (snapshot.drafts.length > 1) ...[
                  IconButton.outlined(
                    tooltip: 'Eliminar borrador',
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        _deleteDraftDialog(context, ref, activeDraft),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 17,
                      color: palette.danger,
                    ),
                  ),
                  if (!isCompactScreen)
                    OutlinedButton.icon(
                      onPressed: () => showDraftComparisonDialog(
                        context,
                        snapshot: snapshot,
                      ),
                      icon: const Icon(Icons.compare_arrows_rounded, size: 17),
                      label: const Text('Comparar'),
                    ),
                ],
              ],
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isCompactScreen)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Dia'),
                      icon: Icon(Icons.view_day_outlined, size: 16),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Semana'),
                      icon: Icon(Icons.calendar_view_week_outlined, size: 16),
                    ),
                  ],
                  selected: {mobileDayMode},
                  onSelectionChanged: (selection) {
                    ref
                        .read(mobileDayViewModeProvider.notifier)
                        .setDayMode(selection.first);
                  },
                ),
              if (!isCompactScreen || !mobileDayMode)
                Container(
                  decoration: BoxDecoration(
                    color: palette.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Alejar (Ctrl+-)',
                        visualDensity: VisualDensity.compact,
                        onPressed: zoom <= AppConstants.minScheduleZoom
                            ? null
                            : () =>
                                  persistScheduleZoom(context, ref, zoom - 0.1),
                        icon: const Icon(Icons.zoom_out, size: 18),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        borderRadius: BorderRadius.circular(6),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => persistScheduleZoom(
                            context,
                            ref,
                            AppConstants.defaultScheduleZoom,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            child: Text(
                              '${(zoom * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.textMain,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Acercar (Ctrl++)',
                        visualDensity: VisualDensity.compact,
                        onPressed: zoom >= AppConstants.maxScheduleZoom
                            ? null
                            : () =>
                                  persistScheduleZoom(context, ref, zoom + 0.1),
                        icon: const Icon(Icons.zoom_in, size: 18),
                      ),
                    ],
                  ),
                ),
              if (isWideDesktop)
                FilledButton.tonalIcon(
                  onPressed: () =>
                      ref.read(rightSidebarOpenProvider.notifier).toggle(),
                  icon: const Icon(Icons.account_tree_outlined, size: 18),
                  label: const Text('Materias y Grupos'),
                )
              else
                FilledButton.tonalIcon(
                  onPressed: onOpenGroupsSheet,
                  icon: const Icon(Icons.checklist_rtl, size: 18),
                  label: const Text('Grupos'),
                ),
              PopupMenuButton<String>(
                tooltip: 'Exportar horario',
                position: PopupMenuPosition.under,
                offset: const Offset(0, 6),
                constraints: const BoxConstraints(minWidth: 210, maxWidth: 320),
                color: palette.bgCard,
                surfaceTintColor: Colors.transparent,
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: palette.borderColor),
                ),
                onSelected: (format) {
                  if (format == 'png') {
                    ScheduleExportActions.exportSchedulePng(
                      context,
                      ref,
                      snapshot: snapshot,
                      metrics: metrics,
                    );
                  } else if (format == 'pdf') {
                    ScheduleExportActions.exportSchedulePdf(
                      context,
                      ref,
                      snapshot: snapshot,
                      metrics: metrics,
                    );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                    value: 'png',
                    child: Row(
                      children: [
                        Icon(Icons.image_outlined, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Imagen PNG (HD)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'pdf',
                    child: Row(
                      children: [
                        Icon(Icons.picture_as_pdf_outlined, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Documento PDF',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: palette.bgCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: palette.borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.ios_share_rounded,
                        size: 16,
                        color: palette.accentPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Exportar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.textMain,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: palette.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _createDraftDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<({String name, bool copyCurrent})>(
      context: context,
      builder: (_) => const _CreateDraftDialog(),
    );
    if (result == null || result.name.isEmpty || !context.mounted) return;

    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.createDraft(
      name: result.name,
      copyCurrentSelection: result.copyCurrent,
    );
  }

  Future<void> _renameDraftDialog(
    BuildContext context,
    WidgetRef ref,
    DraftModel draft,
  ) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDraftDialog(initialName: draft.name),
    );
    if (newName == null || newName.isEmpty || !context.mounted) return;

    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.renameDraft(draftId: draft.id, newName: newName);
  }

  Future<void> _deleteDraftDialog(
    BuildContext context,
    WidgetRef ref,
    DraftModel draft,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Eliminar Borrador'),
        content: Text('Deseas eliminar el borrador "${draft.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ScheduleUndoHelper.runDestructiveWithUndo(
      context: context,
      ref: ref,
      undoLabel: 'eliminacion del borrador "${draft.name}"',
      successMessage: 'Borrador "${draft.name}" eliminado.',
      action: (repo) => repo.deleteDraft(draft.id),
    );
  }
}

class _MobileDayPickerBar extends StatelessWidget {
  const _MobileDayPickerBar({
    required this.activeDays,
    required this.selectedDay,
    required this.onSelect,
  });

  final List<String> activeDays;
  final String selectedDay;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: activeDays.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = activeDays[index];
          return ChoiceChip(
            label: Text(day),
            selected: day == selectedDay,
            onSelected: (_) => onSelect(day),
          );
        },
      ),
    );
  }
}

class _SingleDayTimelineView extends StatelessWidget {
  const _SingleDayTimelineView({
    required this.day,
    required this.snapshot,
    required this.selectedEntries,
    required this.collidingGroupIds,
    required this.highlightGaps,
    required this.onTapSlot,
    this.onLongPressSlot,
  });

  final String day;
  final ScheduleSnapshot snapshot;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final bool highlightGaps;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;
  final ValueChanged<PlacedScheduleSlot>? onLongPressSlot;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedEntries,
      collidingGroupIds: collidingGroupIds,
    );

    if (placedSlots.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Sin clases programadas para $day en este borrador.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.textMuted),
          ),
        ),
      );
    }

    final gapIntervals = highlightGaps
        ? _computeDayGapIntervals(
            day: day,
            selectedEntries: selectedEntries,
            rangeStartMinutes: 0,
            rangeEndMinutes: 24 * 60,
          )
        : const <({int startMin, int endMin})>[];

    final sortedSlots = List<PlacedScheduleSlot>.from(placedSlots)
      ..sort((a, b) => a.slot.startMinutes.compareTo(b.slot.startMinutes));

    final items = <Object>[];
    var nextGapIdx = 0;
    for (final slot in sortedSlots) {
      while (nextGapIdx < gapIntervals.length &&
          gapIntervals[nextGapIdx].endMin <= slot.slot.startMinutes) {
        items.add(gapIntervals[nextGapIdx]);
        nextGapIdx++;
      }
      items.add(slot);
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is ({int startMin, int endMin})) {
          final startStr = TimeUtils.formatMinutesToTime(item.startMin);
          final endStr = TimeUtils.formatMinutesToTime(item.endMin);
          final dur = _formatGapDuration(item.endMin - item.startMin);
          return Container(
            key: ValueKey('mobile_gap_${day}_${item.startMin}'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: palette.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: palette.warning.withValues(alpha: 0.72),
                width: 1.3,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 16,
                  color: palette.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hora muerta: $startStr - $endStr ($dur)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textMain,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final placed = item as PlacedScheduleSlot;
        final baseColor = parseHexColor(placed.subject.colorHex);
        final startStr = TimeUtils.formatMinutesToTime(
          placed.slot.startMinutes,
        );
        final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onTapSlot(placed),
          onLongPress: onLongPressSlot != null
              ? () => onLongPressSlot!(placed)
              : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.subjectCardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: placed.hasCollision ? palette.danger : baseColor,
                width: placed.hasCollision ? 2 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 54,
                  decoration: BoxDecoration(
                    color: baseColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        placed.subject.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.textMain,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$startStr - $endStr | Grupo ${placed.group.groupCode}'
                        '${placed.group.classroom.isNotEmpty ? " | ${placed.group.classroom}" : ""}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.textMuted,
                        ),
                      ),
                      if (placed.group.professor.isNotEmpty)
                        Text(
                          placed.group.professor,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textDim,
                          ),
                        ),
                    ],
                  ),
                ),
                if (placed.hasCollision)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: palette.danger,
                      size: 22,
                    ),
                  ),
                if (onLongPressSlot != null)
                  IconButton(
                    tooltip: 'Acciones rapidas (o manten pulsado)',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onLongPressSlot!(placed),
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: palette.textMuted,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MobileDayPager extends StatefulWidget {
  const _MobileDayPager({
    required this.activeDays,
    required this.selectedDay,
    required this.onDayChanged,
    required this.dayBuilder,
  });

  final List<String> activeDays;
  final String selectedDay;
  final ValueChanged<String> onDayChanged;
  final Widget Function(String day) dayBuilder;

  @override
  State<_MobileDayPager> createState() => _MobileDayPagerState();
}

class _MobileDayPagerState extends State<_MobileDayPager> {
  late PageController _pageController;
  bool _programmaticScroll = false;
  int _animationToken = 0;

  int _indexForDay(String day) {
    final idx = widget.activeDays.indexOf(day);
    return idx >= 0 ? idx : 0;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _indexForDay(widget.selectedDay),
    );
  }

  @override
  void didUpdateWidget(covariant _MobileDayPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeDays.isEmpty || !_pageController.hasClients) return;

    final targetIdx = _indexForDay(widget.selectedDay);
    if (!listEquals(oldWidget.activeDays, widget.activeDays)) {
      _animationToken++;
      _programmaticScroll = false;
      _pageController.jumpToPage(targetIdx);
      return;
    }

    final currentPage = _pageController.page?.round();
    if (currentPage != targetIdx) {
      final token = ++_animationToken;
      _programmaticScroll = true;
      _pageController
          .animateToPage(
            targetIdx,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            if (mounted && token == _animationToken) {
              _programmaticScroll = false;
            }
          });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.activeDays.isEmpty) {
      return const SizedBox.shrink();
    }

    return PageView.builder(
      key: const ValueKey('mobile_day_pager'),
      controller: _pageController,
      itemCount: widget.activeDays.length,
      onPageChanged: (index) {
        if (_programmaticScroll) return;
        if (index >= 0 && index < widget.activeDays.length) {
          widget.onDayChanged(widget.activeDays[index]);
        }
      },
      itemBuilder: (context, index) =>
          widget.dayBuilder(widget.activeDays[index]),
    );
  }
}

class _WeeklyTimetableGrid extends StatefulWidget {
  const _WeeklyTimetableGrid({
    required this.snapshot,
    required this.selectedEntries,
    required this.collidingGroupIds,
    required this.zoom,
    required this.highlightGaps,
    required this.onTapSlot,
    this.hoveredPreviewEntry,
    this.onZoomCommitted,
  });

  final ScheduleSnapshot snapshot;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final double zoom;
  final bool highlightGaps;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;
  final ({SubjectModel subject, SubjectGroupModel group})? hoveredPreviewEntry;
  final ValueChanged<double>? onZoomCommitted;

  @override
  State<_WeeklyTimetableGrid> createState() => _WeeklyTimetableGridState();
}

class _WeeklyTimetableGridState extends State<_WeeklyTimetableGrid> {
  String? _hoveredDay;
  final Map<int, Offset> _activePointers = <int, Offset>{};
  double? _pinchStartDistance;
  double? _pinchStartZoom;
  double? _pinchZoom;

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers[event.pointer] = event.position;
    if (_activePointers.length == 2) {
      final pts = _activePointers.values.toList(growable: false);
      final dist = (pts[0] - pts[1]).distance;
      if (dist > 10) {
        setState(() {
          _pinchStartDistance = dist;
          _pinchStartZoom = _pinchZoom ?? widget.zoom;
        });
      }
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activePointers.containsKey(event.pointer)) return;
    _activePointers[event.pointer] = event.position;
    if (_activePointers.length < 2) return;

    final pts = _activePointers.values.toList(growable: false);
    final dist = (pts[0] - pts[1]).distance;
    if (_pinchStartDistance == null || _pinchStartZoom == null) {
      if (dist > 10) {
        setState(() {
          _pinchStartDistance = dist;
          _pinchStartZoom = _pinchZoom ?? widget.zoom;
        });
      }
      return;
    }
    if (_pinchStartDistance! > 10) {
      final ratio = dist / _pinchStartDistance!;
      final nextZoom = (_pinchStartZoom! * ratio).clamp(
        AppConstants.minScheduleZoom,
        AppConstants.maxScheduleZoom,
      );
      if ((nextZoom - (_pinchZoom ?? widget.zoom)).abs() >= 0.01) {
        setState(() => _pinchZoom = nextZoom);
      }
    }
  }

  void _handlePointerUpOrCancel(int pointerId) {
    _activePointers.remove(pointerId);
    if (_activePointers.length < 2 && _pinchStartDistance != null) {
      final committed = _pinchZoom;
      setState(() {
        _pinchStartDistance = null;
        _pinchStartZoom = null;
        _pinchZoom = null;
      });
      if (committed != null) {
        widget.onZoomCommitted?.call(committed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final effectiveZoom = _pinchZoom ?? widget.zoom;
    final isPinching = _activePointers.length >= 2;
    final activeDays = widget.snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : widget.snapshot.settings.activeDays;
    final startHour = widget.snapshot.settings.startHour;
    final endHour = widget.snapshot.settings.endHour < startHour
        ? startHour
        : widget.snapshot.settings.endHour;
    final gridStyle = widget.snapshot.settings.gridStyle;
    final weekdayIdx = DateTime.now().weekday - 1;
    final todayDay =
        (weekdayIdx >= 0 && weekdayIdx < AppConstants.allDays.length)
        ? AppConstants.allDays[weekdayIdx]
        : null;

    final totalHours = (endHour - startHour) + 1;
    // Calibracion: el 100% mostrado reproduce el 90% visual anterior.
    final calibratedZoom =
        effectiveZoom * AppConstants.scheduleZoomVisualBaseline;
    final hourHeight = 64.0 * calibratedZoom;
    final timeColWidth = 64.0 * calibratedZoom.clamp(0.76, 1.2);
    const headerHeight = 42.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 60) {
          return const SizedBox.shrink();
        }
        final minDayWidth = 115.0 * calibratedZoom;
        final availableForDays = constraints.maxWidth - timeColWidth;
        final computedDayWidth = activeDays.isEmpty
            ? minDayWidth
            : (availableForDays / activeDays.length);
        final dayWidth = computedDayWidth > minDayWidth
            ? computedDayWidth
            : minDayWidth;
        final totalGridWidth = timeColWidth + dayWidth * activeDays.length;
        final bodyHeight = totalHours * hourHeight;

        return Listener(
          onPointerDown: _handlePointerDown,
          onPointerMove: _handlePointerMove,
          onPointerUp: (e) => _handlePointerUpOrCancel(e.pointer),
          onPointerCancel: (e) => _handlePointerUpOrCancel(e.pointer),
          child: Stack(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: isPinching
                    ? const NeverScrollableScrollPhysics()
                    : null,
                child: SizedBox(
                  width: totalGridWidth,
                  height: constraints.maxHeight,
                  child: Column(
                    children: [
                      // Cabecera fija de dias
                      Container(
                        height: headerHeight,
                        decoration: BoxDecoration(
                          color: palette.timetableHeaderBg,
                          border: Border(
                            bottom: BorderSide(
                              color: palette.timetableHeaderBorder,
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: timeColWidth,
                              child: Center(
                                child: Text(
                                  'Hora',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: palette.timetableHeaderText,
                                  ),
                                ),
                              ),
                            ),
                            for (final day in activeDays)
                              Builder(
                                builder: (_) {
                                  final isToday = day == todayDay;
                                  final isHovered = day == _hoveredDay;
                                  return Container(
                                    width: dayWidth,
                                    decoration: BoxDecoration(
                                      color: isHovered
                                          ? palette.accentPrimary.withValues(
                                              alpha: 0.12,
                                            )
                                          : (isToday
                                                ? palette.accentPrimary
                                                      .withValues(alpha: 0.07)
                                                : null),
                                      border: Border(
                                        left: BorderSide(
                                          color: palette.timetableHeaderBorder,
                                        ),
                                        bottom: (isToday || isHovered)
                                            ? BorderSide(
                                                color: palette.accentPrimary,
                                                width: isToday ? 2.0 : 1.5,
                                              )
                                            : BorderSide.none,
                                      ),
                                    ),
                                    child: Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            day,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: (isToday || isHovered)
                                                  ? palette.accentPrimary
                                                  : palette.timetableHeaderText,
                                            ),
                                          ),
                                          if (isToday && dayWidth >= 78) ...[
                                            const SizedBox(width: 5),
                                            Container(
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                color: palette.accentPrimary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      // Cuerpo desplazable verticalmente
                      Expanded(
                        child: SingleChildScrollView(
                          physics: isPinching
                              ? const NeverScrollableScrollPhysics()
                              : null,
                          child: SizedBox(
                            height: bodyHeight,
                            child: Stack(
                              children: [
                                if (gridStyle == 'dots')
                                  Positioned.fill(
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        painter: DotGridPainter(
                                          dotColor: palette.borderLight
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Lineas horizontales de hora, guias de media hora y etiquetas
                                for (var h = 0; h < totalHours; h++) ...[
                                  Positioned(
                                    top: h * hourHeight,
                                    left: 0,
                                    right: 0,
                                    height: hourHeight,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: gridStyle == 'dots'
                                                ? palette.borderColor
                                                      .withValues(alpha: 0.16)
                                                : palette.borderColor,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: timeColWidth,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                                left: 2,
                                                right: 2,
                                              ),
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '${(startHour + h).toString().padLeft(2, '0')}:00',
                                                  maxLines: 1,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: palette.textMuted,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (hourHeight >= 38)
                                    Positioned(
                                      top: (h * hourHeight) + (hourHeight / 2),
                                      left: timeColWidth,
                                      right: 0,
                                      height: 1,
                                      child: IgnorePointer(
                                        child: ColoredBox(
                                          color: palette.borderColor.withValues(
                                            alpha: gridStyle == 'dots'
                                                ? 0.10
                                                : 0.34,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                                // Columnas de dias con hover, hoy, huecos libres y bloques
                                for (
                                  var dIdx = 0;
                                  dIdx < activeDays.length;
                                  dIdx++
                                )
                                  Positioned(
                                    top: 0,
                                    left: timeColWidth + dIdx * dayWidth,
                                    width: dayWidth,
                                    height: bodyHeight,
                                    child: MouseRegion(
                                      onEnter: (_) => setState(
                                        () => _hoveredDay = activeDays[dIdx],
                                      ),
                                      onExit: (_) {
                                        if (_hoveredDay == activeDays[dIdx]) {
                                          setState(() => _hoveredDay = null);
                                        }
                                      },
                                      child: _DayColumnOverlay(
                                        day: activeDays[dIdx],
                                        width: dayWidth,
                                        startHour: startHour,
                                        endHour: endHour,
                                        hourHeight: hourHeight,
                                        gridStyle: gridStyle,
                                        isToday: activeDays[dIdx] == todayDay,
                                        isHovered:
                                            activeDays[dIdx] == _hoveredDay,
                                        highlightGaps: widget.highlightGaps,
                                        selectedEntries: widget.selectedEntries,
                                        collidingGroupIds:
                                            widget.collidingGroupIds,
                                        hoveredPreviewEntry:
                                            widget.hoveredPreviewEntry,
                                        onTapSlot: widget.onTapSlot,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_pinchZoom != null)
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: palette.bgCard.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.accentPrimary),
                      ),
                      child: Text(
                        '${(effectiveZoom * 100).round()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.accentPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

List<({int startMin, int endMin})> _computeDayGapIntervals({
  required String day,
  required List<({SubjectModel subject, SubjectGroupModel group})>
  selectedEntries,
  required int rangeStartMinutes,
  required int rangeEndMinutes,
}) {
  final rawIntervals = <({int startMin, int endMin})>[];

  for (final entry in selectedEntries) {
    for (final slot in entry.group.schedule) {
      if (slot.day != day) continue;
      final s = slot.startMinutes.clamp(rangeStartMinutes, rangeEndMinutes);
      final e = slot.endMinutes.clamp(rangeStartMinutes, rangeEndMinutes);
      if (e > s) {
        rawIntervals.add((startMin: s, endMin: e));
      }
    }
  }
  if (rawIntervals.length < 2) return const [];

  rawIntervals.sort((a, b) => a.startMin.compareTo(b.startMin));
  final merged = <({int startMin, int endMin})>[rawIntervals.first];
  for (var i = 1; i < rawIntervals.length; i++) {
    final curr = rawIntervals[i];
    final last = merged.last;
    if (curr.startMin <= last.endMin) {
      if (curr.endMin > last.endMin) {
        merged[merged.length - 1] = (
          startMin: last.startMin,
          endMin: curr.endMin,
        );
      }
    } else {
      merged.add(curr);
    }
  }

  final gaps = <({int startMin, int endMin})>[];
  for (var i = 1; i < merged.length; i++) {
    final prevEnd = merged[i - 1].endMin;
    final nextStart = merged[i].startMin;
    if (nextStart > prevEnd) {
      gaps.add((startMin: prevEnd, endMin: nextStart));
    }
  }
  return gaps;
}

String _formatGapDuration(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours > 0 && mins > 0) return '${hours}h ${mins}m libre';
  if (hours > 0) return '${hours}h libre';
  return '${mins}m libre';
}

class _DayColumnOverlay extends StatelessWidget {
  const _DayColumnOverlay({
    required this.day,
    required this.width,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.gridStyle,
    required this.isToday,
    required this.isHovered,
    required this.highlightGaps,
    required this.selectedEntries,
    required this.collidingGroupIds,
    required this.onTapSlot,
    this.hoveredPreviewEntry,
  });

  final String day;
  final double width;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final String gridStyle;
  final bool isToday;
  final bool isHovered;
  final bool highlightGaps;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;
  final ({SubjectModel subject, SubjectGroupModel group})? hoveredPreviewEntry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedEntries,
      collidingGroupIds: collidingGroupIds,
    );
    final gapIntervals = highlightGaps
        ? _computeDayGapIntervals(
            day: day,
            selectedEntries: selectedEntries,
            rangeStartMinutes: startHour * 60,
            rangeEndMinutes: (endHour + 1) * 60,
          )
        : const <({int startMin, int endMin})>[];

    final Color? columnWash = isHovered
        ? palette.accentPrimary.withValues(alpha: palette.isDark ? 0.05 : 0.035)
        : (isToday
              ? palette.accentPrimary.withValues(
                  alpha: palette.isDark ? 0.025 : 0.02,
                )
              : null);

    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: columnWash,
          border: Border(
            left: BorderSide(
              color: gridStyle == 'dots'
                  ? palette.borderColor.withValues(alpha: 0.20)
                  : palette.borderColor,
            ),
          ),
        ),
        child: Stack(
          children: [
            for (final gap in gapIntervals) _buildGapHighlight(gap, palette),
            for (final placed in placedSlots) _buildPositionedBlock(placed),
            if (hoveredPreviewEntry != null)
              ..._buildGhostPreviewBlocks(hoveredPreviewEntry!, palette),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGhostPreviewBlocks(
    ({SubjectModel subject, SubjectGroupModel group}) previewEntry,
    AppPalette palette,
  ) {
    final ghostColor = parseHexColor(previewEntry.subject.colorHex);
    final blocks = <Widget>[];
    for (final slot in previewEntry.group.schedule) {
      if (slot.day != day || slot.endMinutes <= slot.startMinutes) continue;
      final collidesWithActive = selectedEntries.any(
        (active) => active.group.schedule.any(
          (aSlot) =>
              aSlot.day == day &&
              TimeUtils.slotsOverlap(
                slot.startMinutes,
                slot.endMinutes,
                aSlot.startMinutes,
                aSlot.endMinutes,
              ),
        ),
      );

      final fakePlaced = PlacedScheduleSlot(
        subject: previewEntry.subject,
        group: previewEntry.group,
        slot: slot,
        columnIndex: 0,
        totalColumns: 1,
        hasCollision: collidesWithActive,
      );
      final bounds = TimetableLayoutEngine.computeBlockBounds(
        placed: fakePlaced,
        columnWidth: width,
        startHour: startHour,
        endHour: endHour,
        hourHeight: hourHeight,
        minBlockWidth: 20.0,
      );
      if (bounds == null) continue;

      final borderColor = collidesWithActive ? palette.danger : ghostColor;
      final startStr = TimeUtils.formatMinutesToTime(slot.startMinutes);
      final endStr = TimeUtils.formatMinutesToTime(slot.endMinutes);

      blocks.add(
        Positioned(
          top: bounds.top,
          left: bounds.left,
          width: bounds.width,
          height: bounds.height,
          child: IgnorePointer(
            child: CustomPaint(
              key: ValueKey(
                'ghost_preview_${previewEntry.group.id}_${slot.id}',
              ),
              painter: _DashedBorderPainter(color: borderColor, radius: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: borderColor.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${collidesWithActive ? "Empalme" : "Vista previa"}: ${previewEntry.subject.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.textMain,
                      ),
                    ),
                    if (bounds.height >= 34)
                      Text(
                        '$startStr-$endStr | Gpo ${previewEntry.group.groupCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: collidesWithActive
                              ? palette.danger
                              : palette.textMain,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return blocks;
  }

  Widget _buildGapHighlight(
    ({int startMin, int endMin}) gap,
    AppPalette palette,
  ) {
    final top = ((gap.startMin / 60.0) - startHour) * hourHeight;
    final height = ((gap.endMin - gap.startMin) / 60.0) * hourHeight;
    final durationMinutes = gap.endMin - gap.startMin;

    return Positioned(
      top: top,
      left: 3,
      right: 3,
      height: height,
      child: IgnorePointer(
        child: Container(
          key: ValueKey('weekly_gap_${day}_${gap.startMin}'),
          decoration: BoxDecoration(
            color: palette.warning.withValues(
              alpha: palette.isDark ? 0.16 : 0.18,
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: palette.warning.withValues(alpha: 0.72),
              width: 1.4,
            ),
          ),
          child: (height >= 30 && width >= 72)
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.bgCard.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _formatGapDuration(durationMinutes),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: palette.warning,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPositionedBlock(PlacedScheduleSlot placed) {
    final bounds = TimetableLayoutEngine.computeBlockBounds(
      placed: placed,
      columnWidth: width,
      startHour: startHour,
      endHour: endHour,
      hourHeight: hourHeight,
      minBlockWidth: 20.0,
    );
    if (bounds == null) return const SizedBox.shrink();

    final baseColor = parseHexColor(placed.subject.colorHex);
    final startStr = TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
    final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);
    final visibleHeight = bounds.height;

    return Positioned(
      top: bounds.top,
      left: bounds.left,
      width: bounds.width,
      height: visibleHeight,
      child: ScheduleSlotBlockCard(
        title: placed.subject.name,
        timeAndGroup: '$startStr-$endStr | Gpo ${placed.group.groupCode}',
        classroom: placed.group.classroom,
        baseColor: baseColor,
        gridStyle: gridStyle,
        visibleHeight: visibleHeight,
        hasCollision: placed.hasCollision,
        onTap: () => onTapSlot(placed),
      ),
    );
  }
}

class _CreateDraftDialog extends StatefulWidget {
  const _CreateDraftDialog();

  @override
  State<_CreateDraftDialog> createState() => _CreateDraftDialogState();
}

class _CreateDraftDialogState extends State<_CreateDraftDialog> {
  final _controller = TextEditingController();
  var _copyCurrent = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Borrador'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nombre del borrador',
              hintText: 'Ej. Opcion B o Turno Matutino',
            ),
            onSubmitted: (_) {
              final trimmed = _controller.text.trim();
              if (trimmed.isEmpty) return;
              Navigator.of(
                context,
              ).pop((name: trimmed, copyCurrent: _copyCurrent));
            },
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _copyCurrent,
            contentPadding: EdgeInsets.zero,
            title: const Text('Copiar seleccion del borrador actual'),
            onChanged: (v) => setState(() => _copyCurrent = v ?? true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(
              context,
            ).pop((name: _controller.text.trim(), copyCurrent: _copyCurrent));
          },
          child: const Text('Crear'),
        ),
      ],
    );
  }
}

class _RenameDraftDialog extends StatefulWidget {
  const _RenameDraftDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameDraftDialog> createState() => _RenameDraftDialogState();
}

class _RenameDraftDialogState extends State<_RenameDraftDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Renombrar Borrador'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nuevo nombre'),
        onSubmitted: (_) {
          final trimmed = _controller.text.trim();
          if (trimmed.isEmpty) return;
          Navigator.of(context).pop(trimmed);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _DraftSelectorMenu extends StatelessWidget {
  const _DraftSelectorMenu({
    required this.drafts,
    required this.activeDraft,
    required this.onSelected,
  });

  final List<DraftModel> drafts;
  final DraftModel? activeDraft;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final label = activeDraft?.name ?? 'Sin borrador';

    return PopupMenuButton<String>(
      tooltip: 'Cambiar propuesta de horario',
      enabled: drafts.isNotEmpty,
      onSelected: onSelected,
      color: palette.bgCard,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      offset: const Offset(0, 44),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.borderColor),
      ),
      constraints: const BoxConstraints(minWidth: 250, maxWidth: 320),
      itemBuilder: (menuCtx) {
        return drafts
            .map((d) {
              final isActive = d.id == activeDraft?.id;
              final count = d.selectedGroupIds.length;
              return PopupMenuItem<String>(
                value: d.id,
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? palette.accentLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isActive
                        ? Border.all(
                            color: palette.accentPrimary.withValues(
                              alpha: 0.35,
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isActive
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: isActive
                            ? palette.accentPrimary
                            : palette.textDim,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isActive
                                ? palette.accentPrimary
                                : palette.textMain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.bgSecondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$count ${count == 1 ? "gpo" : "gpos"}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            })
            .toList(growable: false);
      },
      child: Container(
        width: 225,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.borderColor),
        ),
        child: Row(
          children: [
            Icon(Icons.layers_outlined, size: 16, color: palette.accentPrimary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.textMain,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 19,
              color: palette.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashLength = 6.0;
    const gapLength = 4.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
