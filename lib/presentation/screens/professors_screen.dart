import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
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

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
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

    entries.sort(
      (a, b) => b.group.professorRating.compareTo(a.group.professorRating),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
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
            SizedBox(
              width: 280,
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar profesor, materia o etiqueta...',
                  prefixIcon: Icon(Icons.search, size: 19),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          Card(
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
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 920
                  ? 3
                  : (constraints.maxWidth >= 600 ? 2 : 1);

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: entries.map((entry) {
                  final cardWidth = crossAxisCount == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - (12 * (crossAxisCount - 1))) /
                          crossAxisCount;

                  return SizedBox(
                    width: cardWidth,
                    child: _ProfessorCard(
                      subject: entry.subject,
                      group: entry.group,
                      onEdit: () => _openEvaluationDialog(entry.group),
                    ),
                  );
                }).toList(growable: false),
              );
            },
          ),
      ],
    );
  }

  Future<void> _openEvaluationDialog(SubjectGroupModel group) async {
    final result = await showDialog<_ProfessorEvalResult>(
      context: context,
      builder: (_) => _ProfessorEvaluationDialog(group: group),
    );
    if (result == null) return;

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
    _difficulty = _difficulties.contains(rawDiff) ? rawDiff : 'Media';
    _tagsController = TextEditingController(
      text: widget.group.tags.join(', '),
    );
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
                      color:
                          _rating >= star ? palette.warning : palette.textDim,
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

class _ProfessorCard extends StatelessWidget {
  const _ProfessorCard({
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.subjectCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.subjectCardBorder),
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
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            group.professor.isEmpty ? 'Profesor sin asignar' : group.professor,
            style: TextStyle(
              fontSize: 15.5,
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(
                      group.professorRating >= i
                          ? Icons.star_rounded
                          : (group.professorRating >= i - 0.5
                              ? Icons.star_half_rounded
                              : Icons.star_outline_rounded),
                      size: 18,
                      color: group.professorRating >= i - 0.5
                          ? palette.warning
                          : palette.textDim,
                    ),
                  const SizedBox(width: 6),
                  Text(
                    group.professorRating > 0
                        ? group.professorRating.toStringAsFixed(1)
                        : 'Sin calificar',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textMain,
                    ),
                  ),
                ],
              ),
              if (group.professorDifficulty.isNotEmpty)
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
          if (group.tags.isNotEmpty) ...[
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
          if (group.review.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              group.review,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: palette.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.rate_review_outlined, size: 16),
              label: const Text('Calificar / Editar'),
            ),
          ),
        ],
      ),
    );
  }
}
