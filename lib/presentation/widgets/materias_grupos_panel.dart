import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';

/// Menu lateral o inferior en forma de arbol para activar/desactivar grupos
/// dentro del borrador activo.
class MateriasGruposPanel extends ConsumerStatefulWidget {
  const MateriasGruposPanel({
    super.key,
    required this.snapshot,
    this.onClose,
    this.isBottomSheet = false,
    this.liveMetrics,
  });

  final ScheduleSnapshot snapshot;
  final VoidCallback? onClose;
  final bool isBottomSheet;
  final ScheduleMetrics? liveMetrics;

  @override
  ConsumerState<MateriasGruposPanel> createState() =>
      _MateriasGruposPanelState();
}

class _MateriasGruposPanelState extends ConsumerState<MateriasGruposPanel> {
  final Set<String> _collapsedSubjectIds = <String>{};
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode(debugLabel: 'PanelSearchFocus');
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleGroup(String groupId) async {
    if (ref.read(hoveredPreviewGroupIdProvider) == groupId) {
      ref.read(hoveredPreviewGroupIdProvider.notifier).setGroupId(null);
    }
    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.toggleGroupInActiveDraft(groupId);
  }

  void _setHoverPreview(String? groupId) {
    if (widget.isBottomSheet) return;
    ref.read(hoveredPreviewGroupIdProvider.notifier).setGroupId(groupId);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isBottomSheet) {
      ref.listen<int>(searchShortcutTriggerProvider, (prev, next) {
        if (prev != next &&
            mounted &&
            ref.read(currentSectionProvider) == AppSection.schedule) {
          _searchFocusNode.requestFocus();
        }
      });
    }
    final palette = AppPalette.of(context);
    final selectedSet = widget.snapshot.selectedGroupIds.toSet();
    final q = _query.trim().toLowerCase();
    final filteredSubjects = widget.snapshot.subjects
        .where((s) {
          if (q.isEmpty) return true;
          return s.name.toLowerCase().contains(q) ||
              s.code.toLowerCase().contains(q) ||
              s.groups.any((g) => g.professor.toLowerCase().contains(q));
        })
        .toList(growable: false);

    return Container(
      clipBehavior: widget.isBottomSheet ? Clip.none : Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.isBottomSheet ? palette.bgCard : palette.sidebarBg,
        borderRadius: widget.isBottomSheet
            ? null
            : const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
        border: widget.isBottomSheet
            ? null
            : Border(
                top: BorderSide(color: palette.sidebarBorder),
                left: BorderSide(color: palette.sidebarBorder),
                bottom: BorderSide(color: palette.sidebarBorder),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: palette.sidebarBorder)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_tree_outlined,
                  size: 18,
                  color: palette.accentPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Materias y Grupos',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: widget.isBottomSheet
                          ? palette.textMain
                          : palette.sidebarText,
                    ),
                  ),
                ),
                if (widget.onClose != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    tooltip: 'Cerrar panel',
                    onPressed: widget.onClose,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          if (widget.liveMetrics != null)
            _SheetLiveMetricsBar(metrics: widget.liveMetrics!),
          if (widget.snapshot.subjects.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Buscar materia o profesor...',
                  prefixIcon: const Icon(Icons.search, size: 17),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpiar busqueda',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            _searchCtrl.clear();
                            _setHoverPreview(null);
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 16),
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                onChanged: (val) {
                  _setHoverPreview(null);
                  setState(() => _query = val);
                },
              ),
            ),
          Expanded(
            child: filteredSubjects.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        widget.snapshot.subjects.isEmpty
                            ? 'Aun no hay materias registradas. Agrega una en el Gestor de Materias.'
                            : 'No hay materias que coincidan con tu busqueda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.textMuted),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: filteredSubjects.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final subject = filteredSubjects[index];
                      final isCollapsed = _collapsedSubjectIds.contains(
                        subject.id,
                      );
                      final subjectColor = parseHexColor(subject.colorHex);
                      final activeCount = subject.groups
                          .where((g) => selectedSet.contains(g.id))
                          .length;

                      return Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: palette.subjectCardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: palette.subjectCardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  _setHoverPreview(null);
                                  setState(() {
                                    if (isCollapsed) {
                                      _collapsedSubjectIds.remove(subject.id);
                                    } else {
                                      _collapsedSubjectIds.add(subject.id);
                                    }
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 9,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: subjectColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              subject.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: palette.textMain,
                                              ),
                                            ),
                                            if (subject.code.isNotEmpty)
                                              Text(
                                                '${subject.code} - $activeCount/${subject.groups.length} act.',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: palette.textMuted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      AnimatedRotation(
                                        turns: isCollapsed ? 0.5 : 0.0,
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        child: Icon(
                                          Icons.keyboard_arrow_up,
                                          size: 18,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: (!isCollapsed && subject.groups.isNotEmpty)
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Divider(
                                          height: 1,
                                          color: palette.subjectCardBorder,
                                        ),
                                        for (final group in subject.groups)
                                          _GroupSwitchTile(
                                            group: group,
                                            isSelected: selectedSet.contains(
                                              group.id,
                                            ),
                                            accentColor: subjectColor,
                                            onChanged: (_) =>
                                                _toggleGroup(group.id),
                                            onHoverChanged: widget.isBottomSheet
                                                ? null
                                                : (hovering) {
                                                    if (hovering &&
                                                        !selectedSet.contains(
                                                          group.id,
                                                        )) {
                                                      _setHoverPreview(
                                                        group.id,
                                                      );
                                                    } else if (!hovering &&
                                                        ref.read(
                                                              hoveredPreviewGroupIdProvider,
                                                            ) ==
                                                            group.id) {
                                                      _setHoverPreview(null);
                                                    }
                                                  },
                                          ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _GroupSwitchTile extends StatelessWidget {
  const _GroupSwitchTile({
    required this.group,
    required this.isSelected,
    required this.accentColor,
    required this.onChanged,
    this.onHoverChanged,
  });

  final SubjectGroupModel group;
  final bool isSelected;
  final Color accentColor;
  final ValueChanged<bool> onChanged;
  final ValueChanged<bool>? onHoverChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final summary = group.schedule.isEmpty
        ? 'Sin horario'
        : group.schedule
              .map(
                (s) =>
                    '${s.day} ${TimeUtils.formatMinutesToTime(s.startMinutes)}-${TimeUtils.formatMinutesToTime(s.endMinutes)}',
              )
              .join(', ');

    final tile = InkWell(
      onTap: () => onChanged(!isSelected),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              activeColor: accentColor,
              checkColor: contrastForegroundFor(accentColor),
              onChanged: (val) => onChanged(val ?? false),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grupo ${group.groupCode}${group.professor.isNotEmpty ? " - ${group.professor}" : ""}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: palette.textMain,
                    ),
                  ),
                  Text(
                    summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (onHoverChanged == null) return tile;

    return MouseRegion(
      onEnter: (_) => onHoverChanged!(true),
      onExit: (_) => onHoverChanged!(false),
      child: tile,
    );
  }
}

class _SheetLiveMetricsBar extends StatelessWidget {
  const _SheetLiveMetricsBar({required this.metrics});

  final ScheduleMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const tabular = [FontFeature.tabularFigures()];

    return Container(
      key: const ValueKey('groups_sheet_live_metrics'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.bgSecondary,
        border: Border(bottom: BorderSide(color: palette.borderColor)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${metrics.selectedSubjectsCount} mat.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.textMain,
                  fontFeatures: tabular,
                ),
              ),
              Text(
                '${metrics.totalHoursPerWeek} hrs',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.textMuted,
                  fontFeatures: tabular,
                ),
              ),
              Text(
                '${metrics.totalCredits} cred.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accentPrimary,
                  fontFeatures: tabular,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: metrics.hasCollisions
                  ? palette.dangerLight
                  : palette.success.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: metrics.hasCollisions
                    ? palette.dangerBorder
                    : palette.success.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  metrics.hasCollisions
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  size: 13,
                  color: metrics.hasCollisions
                      ? palette.danger
                      : palette.success,
                ),
                const SizedBox(width: 4),
                Text(
                  metrics.hasCollisions ? 'Con empalmes' : 'Sin empalmes',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: metrics.hasCollisions
                        ? palette.danger
                        : palette.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
