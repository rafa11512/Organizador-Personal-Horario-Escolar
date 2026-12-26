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
import 'package:horario_escolar/presentation/widgets/materias_grupos_panel.dart';
import 'package:horario_escolar/presentation/widgets/resumen_carga_card.dart';
import 'package:horario_escolar/presentation/widgets/schedule_export_actions.dart';
import 'package:horario_escolar/presentation/widgets/schedule_slot_block_card.dart';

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
    final activeDays = snapshot.settings.activeDays.isEmpty
        ? AppConstants.defaultActiveDays
        : snapshot.settings.activeDays;
    final selectedDayRaw = ref.watch(selectedMobileDayProvider);
    final selectedDay =
        activeDays.contains(selectedDayRaw) ? selectedDayRaw : activeDays.first;

    final selectedEntries = ScheduleCalculator.getSelectedGroups(snapshot)
        .map((e) => (subject: e.subject, group: e.group))
        .toList(growable: false);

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
                ? _SingleDayTimelineView(
                    day: selectedDay,
                    snapshot: snapshot,
                    selectedEntries: selectedEntries,
                    collidingGroupIds: metrics.collidingGroupIds,
                    onTapSlot: (placed) =>
                        _showSlotDetailDialog(context, ref, placed),
                  )
                : _WeeklyTimetableGrid(
                    snapshot: snapshot,
                    selectedEntries: selectedEntries,
                    collidingGroupIds: metrics.collidingGroupIds,
                    zoom: zoom,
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
                SizedBox(
                  height: 280,
                  child: scheduleSurface,
                ),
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
              return MateriasGruposPanel(
                snapshot: latest,
                isBottomSheet: true,
                onClose: () => Navigator.of(sheetCtx).pop(),
              );
            },
          ),
        );
      },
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
          TextButton.icon(
            onPressed: () async {
              final repoFuture = ref.read(scheduleRepositoryProvider.future);
              Navigator.of(dialogCtx).pop();
              final repo = await repoFuture;
              await repo.toggleGroupInActiveDraft(placed.group.id);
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
                  final repo =
                      await ref.read(scheduleRepositoryProvider.future);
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
                if (snapshot.drafts.length > 1)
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
                        tooltip: 'Alejar',
                        visualDensity: VisualDensity.compact,
                        onPressed: zoom <= AppConstants.minScheduleZoom
                            ? null
                            : () => _persistZoom(context, ref, zoom - 0.1),
                        icon: const Icon(Icons.zoom_out, size: 18),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        borderRadius: BorderRadius.circular(6),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _persistZoom(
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
                        tooltip: 'Acercar',
                        visualDensity: VisualDensity.compact,
                        onPressed: zoom >= AppConstants.maxScheduleZoom
                            ? null
                            : () => _persistZoom(context, ref, zoom + 0.1),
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
              OutlinedButton.icon(
                onPressed: () => ScheduleExportActions.exportSchedulePng(
                  context,
                  ref,
                  snapshot: snapshot,
                  metrics: metrics,
                ),
                icon: const Icon(Icons.image_outlined, size: 18),
                label: const Text('PNG'),
              ),
              OutlinedButton.icon(
                onPressed: () => ScheduleExportActions.exportSchedulePdf(
                  context,
                  ref,
                  snapshot: snapshot,
                  metrics: metrics,
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _persistZoom(
    BuildContext context,
    WidgetRef ref,
    double nextZoom,
  ) async {
    final normalized = (nextZoom.clamp(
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
    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.deleteDraft(draft.id);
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
    required this.onTapSlot,
  });

  final String day;
  final ScheduleSnapshot snapshot;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;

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

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: placedSlots.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final placed = placedSlots[index];
        final baseColor = parseHexColor(placed.subject.colorHex);
        final startStr =
            TimeUtils.formatMinutesToTime(placed.slot.startMinutes);
        final endStr = TimeUtils.formatMinutesToTime(placed.slot.endMinutes);

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onTapSlot(placed),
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
                  Icon(
                    Icons.warning_amber_rounded,
                    color: palette.danger,
                    size: 22,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WeeklyTimetableGrid extends StatelessWidget {
  const _WeeklyTimetableGrid({
    required this.snapshot,
    required this.selectedEntries,
    required this.collidingGroupIds,
    required this.zoom,
    required this.onTapSlot,
  });

  final ScheduleSnapshot snapshot;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final double zoom;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;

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
    final gridStyle = snapshot.settings.gridStyle;

    final totalHours = (endHour - startHour) + 1;
    // Calibracion: el 100% mostrado reproduce el 90% visual anterior.
    final calibratedZoom = zoom * AppConstants.scheduleZoomVisualBaseline;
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
        final dayWidth =
            computedDayWidth > minDayWidth ? computedDayWidth : minDayWidth;
        final totalGridWidth = timeColWidth + dayWidth * activeDays.length;
        final bodyHeight = totalHours * hourHeight;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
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
                        Container(
                          width: dayWidth,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: palette.timetableHeaderBorder,
                              ),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              day,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.timetableHeaderText,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Cuerpo desplazable verticalmente
                Expanded(
                  child: SingleChildScrollView(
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
                          // Lineas horizontales de hora y etiquetas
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
                                      color: gridStyle == 'dots'
                                          ? palette.borderColor
                                              .withValues(alpha: 0.16)
                                          : palette.borderColor,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Columnas de dias con sus bloques posicionados
                          for (var dIdx = 0; dIdx < activeDays.length; dIdx++)
                            Positioned(
                              top: 0,
                              left: timeColWidth + dIdx * dayWidth,
                              width: dayWidth,
                              height: bodyHeight,
                              child: _DayColumnOverlay(
                                day: activeDays[dIdx],
                                width: dayWidth,
                                startHour: startHour,
                                endHour: endHour,
                                hourHeight: hourHeight,
                                gridStyle: gridStyle,
                                selectedEntries: selectedEntries,
                                collidingGroupIds: collidingGroupIds,
                                onTapSlot: onTapSlot,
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
        );
      },
    );
  }
}

class _DayColumnOverlay extends StatelessWidget {
  const _DayColumnOverlay({
    required this.day,
    required this.width,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.gridStyle,
    required this.selectedEntries,
    required this.collidingGroupIds,
    required this.onTapSlot,
  });

  final String day;
  final double width;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final String gridStyle;
  final List<({SubjectModel subject, SubjectGroupModel group})> selectedEntries;
  final Set<String> collidingGroupIds;
  final ValueChanged<PlacedScheduleSlot> onTapSlot;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final placedSlots = TimetableLayoutEngine.layoutDaySlots(
      day: day,
      selectedGroups: selectedEntries,
      collidingGroupIds: collidingGroupIds,
    );

    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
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
            for (final placed in placedSlots)
              _buildPositionedBlock(placed),
          ],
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
              Navigator.of(context).pop((
                name: trimmed,
                copyCurrent: _copyCurrent,
              ));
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
            Navigator.of(context).pop((
              name: _controller.text.trim(),
              copyCurrent: _copyCurrent,
            ));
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
        return drafts.map((d) {
          final isActive = d.id == activeDraft?.id;
          final count = d.selectedGroupIds.length;
          return PopupMenuItem<String>(
            value: d.id,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? palette.accentLight : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isActive
                    ? Border.all(
                        color: palette.accentPrimary.withValues(alpha: 0.35),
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
                    color: isActive ? palette.accentPrimary : palette.textDim,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isActive ? FontWeight.w700 : FontWeight.w500,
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
        }).toList(growable: false);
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
            Icon(
              Icons.layers_outlined,
              size: 16,
              color: palette.accentPrimary,
            ),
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
