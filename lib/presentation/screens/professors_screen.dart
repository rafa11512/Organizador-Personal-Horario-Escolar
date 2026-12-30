import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';

/// Vista dedicada para consultar y calificar a los profesores registrados.
class ProfessorsScreen extends ConsumerStatefulWidget {
  const ProfessorsScreen({super.key, required this.snapshot});

  final ScheduleSnapshot snapshot;

  @override
  ConsumerState<ProfessorsScreen> createState() => _ProfessorsScreenState();
}

class _ProfessorsScreenState extends ConsumerState<ProfessorsScreen> {
  String _query = '';
  final FocusNode _searchFocusNode = FocusNode(
    debugLabel: 'ProfessorsSearchFocus',
  );

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(searchShortcutTriggerProvider, (prev, next) {
      if (prev != next && mounted) {
        _searchFocusNode.requestFocus();
      }
    });
    final palette = AppPalette.of(context);
    final viewMode = ref.watch(professorsViewModeProvider);
    final entries = <({SubjectModel subject, SubjectGroupModel group})>[];

    final normalizedQuery = _query.trim().toLowerCase();
    for (final subject in widget.snapshot.subjects) {
      for (final group in subject.groups) {
        if (normalizedQuery.isEmpty ||
            group.professor.toLowerCase().contains(normalizedQuery) ||
            subject.name.toLowerCase().contains(normalizedQuery) ||
            subject.code.toLowerCase().contains(normalizedQuery) ||
            group.tags.any((t) => t.toLowerCase().contains(normalizedQuery))) {
          entries.add((subject: subject, group: group));
        }
      }
    }

    entries.sort((a, b) {
      final ratingCmp = b.group.professorRating.compareTo(
        a.group.professorRating,
      );
      if (ratingCmp != 0) return ratingCmp;
      final profCmp = a.group.professor.toLowerCase().compareTo(
        b.group.professor.toLowerCase(),
      );
      if (profCmp != 0) return profCmp;
      return a.subject.name.toLowerCase().compareTo(
        b.subject.name.toLowerCase(),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: BoxDecoration(
            color: palette.bgPrimary,
            border: Border(bottom: BorderSide(color: palette.borderColor)),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ranking de Profesores',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: palette.textMain,
                    ),
                  ),
                  Text(
                    'Evalua docentes con estrellas, dificultad y comentarios para elegir mejor.',
                    style: TextStyle(fontSize: 13, color: palette.textMuted),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextField(
                      focusNode: _searchFocusNode,
                      decoration: const InputDecoration(
                        hintText: 'Buscar profesor, materia o etiqueta...',
                        prefixIcon: Icon(Icons.search, size: 19),
                        isDense: true,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  _ProfessorsViewModeMenu(
                    currentMode: viewMode,
                    onSelected: (mode) => ref
                        .read(professorsViewModeProvider.notifier)
                        .select(mode),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: entries.isEmpty
                ? Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.snapshot.subjects.isEmpty
                            ? 'Aun no hay profesores registrados. Agrega materias y grupos primero.'
                            : 'No se encontraron profesores que coincidan con tu busqueda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.textMuted),
                      ),
                    ),
                  )
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: viewMode == ProfessorsViewMode.list
                        ? Column(
                            key: const ValueKey('prof_view_list'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final entry in entries) ...[
                                _ProfessorListTile(
                                  subject: entry.subject,
                                  group: entry.group,
                                  onEdit: () =>
                                      _openEvaluationDialog(entry.group),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ],
                          )
                        : LayoutBuilder(
                            key: ValueKey('prof_view_${viewMode.name}'),
                            builder: (context, constraints) {
                              final crossAxisCount = _columnsForMode(
                                viewMode,
                                constraints.maxWidth,
                              );
                              const spacing = 12.0;
                              final cardWidth = crossAxisCount == 1
                                  ? constraints.maxWidth
                                  : (constraints.maxWidth -
                                            (spacing * (crossAxisCount - 1))) /
                                        crossAxisCount;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: entries
                                    .map(
                                      (entry) => SizedBox(
                                        width: cardWidth,
                                        child: _ProfessorCard(
                                          subject: entry.subject,
                                          group: entry.group,
                                          viewMode: viewMode,
                                          onEdit: () => _openEvaluationDialog(
                                            entry.group,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                              );
                            },
                          ),
                  ),
          ),
        ),
      ],
    );
  }

  int _columnsForMode(ProfessorsViewMode mode, double maxWidth) {
    switch (mode) {
      case ProfessorsViewMode.list:
        return 1;
      case ProfessorsViewMode.gridLarge:
        return maxWidth >= 880 ? 2 : 1;
      case ProfessorsViewMode.gridMedium:
        if (maxWidth >= 920) return 3;
        return maxWidth >= 600 ? 2 : 1;
      case ProfessorsViewMode.gridSmall:
        if (maxWidth >= 1040) return 4;
        if (maxWidth >= 740) return 3;
        return maxWidth >= 480 ? 2 : 1;
    }
  }

  Future<void> _openEvaluationDialog(SubjectGroupModel group) async {
    final result = await showDialog<_ProfessorEvalResult>(
      context: context,
      builder: (_) => _ProfessorEvaluationDialog(group: group),
    );
    if (result == null || !mounted) return;

    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.updateGroupEvaluation(
      groupId: group.id,
      rating: result.rating,
      difficulty: result.difficulty,
      tags: result.tags,
      review: result.review,
    );
  }
}

class _ProfessorEvalResult {
  const _ProfessorEvalResult({
    required this.rating,
    required this.difficulty,
    required this.tags,
    required this.review,
  });

  final double rating;
  final String difficulty;
  final List<String> tags;
  final String review;
}

class _ProfessorEvaluationDialog extends StatefulWidget {
  const _ProfessorEvaluationDialog({required this.group});

  final SubjectGroupModel group;

  @override
  State<_ProfessorEvaluationDialog> createState() =>
      _ProfessorEvaluationDialogState();
}

class _ProfessorEvaluationDialogState
    extends State<_ProfessorEvaluationDialog> {
  static const _difficulties = ['Baja', 'Media', 'Alta', 'Sin definir'];

  late double _rating;
  late String _difficulty;
  late final TextEditingController _tagsController;
  late final TextEditingController _reviewController;

  @override
  void initState() {
    super.initState();
    _rating = widget.group.professorRating;
    final rawDiff = widget.group.professorDifficulty;
    _difficulty = _difficulties.contains(rawDiff)
        ? rawDiff
        : (rawDiff.isEmpty ? 'Sin definir' : 'Media');
    _tagsController = TextEditingController(text: widget.group.tags.join(', '));
    _reviewController = TextEditingController(text: widget.group.review);
  }

  @override
  void dispose() {
    _tagsController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: Text(
        widget.group.professor.isEmpty
            ? 'Evaluar Grupo ${widget.group.groupCode}'
            : widget.group.professor,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calificacion (1 a 5 estrellas)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star estrellas',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _rating = star.toDouble()),
                    icon: Icon(
                      _rating >= star
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _rating >= star
                          ? palette.warning
                          : palette.textDim,
                      size: 26,
                    ),
                  ),
                if (_rating > 0)
                  TextButton(
                    onPressed: () => setState(() => _rating = 0),
                    child: const Text('Limpiar'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _difficulty,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Dificultad'),
              items: _difficulties
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(d, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (val) {
                if (val != null) setState(() => _difficulty = val);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Etiquetas (separadas por coma)',
                hintText: 'Ej. Claro, Exigente, Proyectos',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Resena o notas personales',
                hintText: 'Comentarios sobre forma de evaluar o clase...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final tags = _tagsController.text
                .split(',')
                .map((t) => t.trim())
                .where((t) => t.isNotEmpty)
                .toList(growable: false);
            Navigator.of(context).pop(
              _ProfessorEvalResult(
                rating: _rating,
                difficulty: _difficulty == 'Sin definir' ? '' : _difficulty,
                tags: tags,
                review: _reviewController.text.trim(),
              ),
            );
          },
          child: const Text('Guardar evaluacion'),
        ),
      ],
    );
  }
}

const Color _kFiveStarBorderColor = Color(0xFFF59E0B);

class _ProfessorsViewModeMenu extends StatelessWidget {
  const _ProfessorsViewModeMenu({
    required this.currentMode,
    required this.onSelected,
  });

  final ProfessorsViewMode currentMode;
  final ValueChanged<ProfessorsViewMode> onSelected;

  static const _options =
      <
        ({
          ProfessorsViewMode mode,
          String label,
          String shortLabel,
          String subtitle,
          IconData icon,
        })
      >[
        (
          mode: ProfessorsViewMode.list,
          label: 'Lista',
          shortLabel: 'Lista',
          subtitle: 'Filas estructuradas con detalle ordenado',
          icon: Icons.view_list_rounded,
        ),
        (
          mode: ProfessorsViewMode.gridLarge,
          label: 'Cuadricula grande',
          shortLabel: 'Grande',
          subtitle: 'Tarjetas amplias con resena completa',
          icon: Icons.grid_view_rounded,
        ),
        (
          mode: ProfessorsViewMode.gridMedium,
          label: 'Cuadricula mediana',
          shortLabel: 'Mediana',
          subtitle: 'Distribucion balanceada por columnas',
          icon: Icons.view_module_rounded,
        ),
        (
          mode: ProfessorsViewMode.gridSmall,
          label: 'Cuadricula chica',
          shortLabel: 'Chica',
          subtitle: 'Vista compacta para ver mas profesores',
          icon: Icons.apps_rounded,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final activeOption = _options.firstWhere(
      (o) => o.mode == currentMode,
      orElse: () => _options[2],
    );

    return PopupMenuButton<ProfessorsViewMode>(
      tooltip: 'Estilo de visualizacion',
      initialValue: currentMode,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: palette.bgCard,
      elevation: 10,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.borderLight),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => _options
          .map(
            (opt) => PopupMenuItem<ProfessorsViewMode>(
              value: opt.mode,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              child: Container(
                width: 248,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: opt.mode == currentMode
                      ? palette.accentLight
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: opt.mode == currentMode
                        ? palette.accentPrimary.withValues(alpha: 0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      opt.icon,
                      size: 18,
                      color: opt.mode == currentMode
                          ? palette.accentPrimary
                          : palette.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: opt.mode == currentMode
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: opt.mode == currentMode
                                  ? palette.accentPrimary
                                  : palette.textMain,
                            ),
                          ),
                          Text(
                            opt.subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (opt.mode == currentMode)
                      Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: palette.accentPrimary,
                      ),
                  ],
                ),
              ),
            ),
          )
          .toList(growable: false),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: palette.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(activeOption.icon, size: 17, color: palette.accentPrimary),
            const SizedBox(width: 7),
            Text(
              'Vista: ${activeOption.shortLabel}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textMain,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: palette.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfessorListTile extends StatelessWidget {
  const _ProfessorListTile({
    required this.subject,
    required this.group,
    required this.onEdit,
  });

  final SubjectModel subject;
  final SubjectGroupModel group;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final subjectColor = parseHexColor(subject.colorHex);
    final isFiveStars = group.professorRating >= 5.0;
    final cardBg = isFiveStars
        ? Color.alphaBlend(
            _kFiveStarBorderColor.withValues(
              alpha: palette.isDark ? 0.09 : 0.07,
            ),
            palette.subjectCardBg,
          )
        : palette.subjectCardBg;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFiveStars
              ? _kFiveStarBorderColor
              : palette.subjectCardBorder,
          width: isFiveStars ? 2.0 : 1.0,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWideRow = constraints.maxWidth >= 660;

          final infoSection = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: subjectColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          group.professor.isEmpty
                              ? 'Profesor sin asignar'
                              : group.professor,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: palette.textMain,
                          ),
                        ),
                        if (isFiveStars)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _kFiveStarBorderColor.withValues(
                                alpha: 0.18,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _kFiveStarBorderColor.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                            child: const Text(
                              'Destacado 5.0',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: _kFiveStarBorderColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${subject.name} (Grupo ${group.groupCode})'
                      '${group.classroom.isNotEmpty ? " - ${group.classroom}" : ""}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textMuted,
                      ),
                    ),
                    if (group.review.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        group.review,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                    if (group.tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: group.tags
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.accentLight,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: palette.accentPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );

          final controlsSection = Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.end,
            children: [
              _StarRatingRow(
                rating: group.professorRating,
                palette: palette,
                starSize: 18,
              ),
              if (group.professorDifficulty.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.bgSecondary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: palette.borderColor),
                  ),
                  child: Text(
                    'Dificultad: ${group.professorDifficulty}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textMuted,
                    ),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.rate_review_outlined, size: 16),
                label: const Text('Calificar / Editar'),
              ),
            ],
          );

          if (isWideRow) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: infoSection),
                const SizedBox(width: 16),
                controlsSection,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              infoSection,
              const SizedBox(height: 10),
              Divider(height: 1, color: palette.subjectCardBorder),
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: controlsSection),
            ],
          );
        },
      ),
    );
  }
}

class _StarRatingRow extends StatelessWidget {
  const _StarRatingRow({
    required this.rating,
    required this.palette,
    this.starSize = 18,
  });

  final double rating;
  final AppPalette palette;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : (rating >= i - 0.5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded),
            size: starSize,
            color: rating >= i - 0.5 ? palette.warning : palette.textDim,
          ),
        const SizedBox(width: 6),
        Text(
          rating > 0 ? rating.toStringAsFixed(1) : 'Sin calificar',
          style: TextStyle(
            fontSize: starSize <= 15 ? 11.5 : 12.5,
            fontWeight: FontWeight.w700,
            color: palette.textMain,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ProfessorCard extends StatelessWidget {
  const _ProfessorCard({
    required this.subject,
    required this.group,
    required this.viewMode,
    required this.onEdit,
  });

  final SubjectModel subject;
  final SubjectGroupModel group;
  final ProfessorsViewMode viewMode;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final subjectColor = parseHexColor(subject.colorHex);
    final isFiveStars = group.professorRating >= 5.0;
    final isSmall = viewMode == ProfessorsViewMode.gridSmall;
    final isLarge = viewMode == ProfessorsViewMode.gridLarge;

    final cardBg = isFiveStars
        ? Color.alphaBlend(
            _kFiveStarBorderColor.withValues(
              alpha: palette.isDark ? 0.09 : 0.07,
            ),
            palette.subjectCardBg,
          )
        : palette.subjectCardBg;

    return Container(
      padding: EdgeInsets.all(isSmall ? 11 : (isLarge ? 16 : 14)),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFiveStars
              ? _kFiveStarBorderColor
              : palette.subjectCardBorder,
          width: isFiveStars ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                child: Text(
                  '${subject.name} (Grupo ${group.groupCode})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isSmall ? 11 : 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                ),
              ),
              if (isFiveStars && !isSmall) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _kFiveStarBorderColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '5.0',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: _kFiveStarBorderColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: isSmall ? 6 : 8),
          Text(
            group.professor.isEmpty ? 'Profesor sin asignar' : group.professor,
            maxLines: isSmall ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isSmall ? 14 : (isLarge ? 16.5 : 15.5),
              fontWeight: FontWeight.w700,
              color: palette.textMain,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _StarRatingRow(
                rating: group.professorRating,
                palette: palette,
                starSize: isSmall ? 15 : 18,
              ),
              if (!isSmall && group.professorDifficulty.isNotEmpty)
                Chip(
                  label: Text(
                    'Dificultad: ${group.professorDifficulty}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          if (!isSmall && group.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: group.tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accentLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.accentPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (!isSmall && group.review.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              group.review,
              maxLines: isLarge ? 4 : 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isLarge ? 13 : 12.5,
                color: palette.textMuted,
              ),
            ),
          ],
          SizedBox(height: isSmall ? 8 : 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              style: isSmall
                  ? OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    )
                  : null,
              icon: const Icon(Icons.rate_review_outlined, size: 15),
              label: Text(isSmall ? 'Editar' : 'Calificar / Editar'),
            ),
          ),
        ],
      ),
    );
  }
}
