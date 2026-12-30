import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/color_palette_picker.dart';
import 'package:horario_escolar/presentation/widgets/schedule_export_actions.dart';
import 'package:horario_escolar/presentation/widgets/schedule_undo_helper.dart';

/// Abre el dialogo de creacion o edicion de grupo y guarda cambios en SQLite.
Future<bool> showGroupEditorDialog(
  BuildContext context,
  WidgetRef ref, {
  required String subjectId,
  SubjectGroupModel? existing,
}) async {
  final result = await showDialog<_GroupFormResult>(
    context: context,
    builder: (_) => _GroupFormDialog(existing: existing),
  );
  if (result == null || !context.mounted) return false;

  final repo = await ref.read(scheduleRepositoryProvider.future);
  await repo.upsertGroup(
    id: existing?.id,
    subjectId: subjectId,
    groupCode: result.groupCode,
    classroom: result.classroom,
    professor: result.professor,
    professorRating: result.professorRating,
    professorDifficulty: result.professorDifficulty,
    tags: result.tags,
    review: existing?.review ?? '',
    schedule: result.schedule,
  );
  return true;
}

/// Pantalla CRUD para administrar materias, grupos y sus bloques horarios.
class ManageSubjectsScreen extends ConsumerStatefulWidget {
  const ManageSubjectsScreen({super.key, required this.snapshot});

  final ScheduleSnapshot snapshot;

  @override
  ConsumerState<ManageSubjectsScreen> createState() =>
      _ManageSubjectsScreenState();
}

class _ManageSubjectsScreenState extends ConsumerState<ManageSubjectsScreen> {
  String _query = '';
  final FocusNode _searchFocusNode = FocusNode(debugLabel: 'ManageSearchFocus');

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
                    'Gestor de Materias',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: palette.textMain,
                    ),
                  ),
                  Text(
                    'Administra tus materias, grupos disponibles, horarios y aulas.',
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
                    width: 240,
                    child: TextField(
                      focusNode: _searchFocusNode,
                      decoration: const InputDecoration(
                        hintText: 'Filtrar materias...',
                        prefixIcon: Icon(Icons.search, size: 19),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ScheduleExportActions.exportCatalogReportPdf(
                          context,
                          ref,
                          snapshot: widget.snapshot,
                        ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Reporte PDF'),
                  ),
                  FilledButton.icon(
                    onPressed: () => _openSubjectDialog(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nueva Materia'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('manage_subjects_list'),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (filteredSubjects.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.snapshot.subjects.isEmpty
                            ? 'No hay materias registradas todavia. Usa "Nueva Materia" para empezar.'
                            : 'No hay materias que coincidan con tu busqueda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.textMuted),
                      ),
                    ),
                  )
                else
                  for (final subject in filteredSubjects) ...[
                    _SubjectManagerCard(
                      subject: subject,
                      selectedGroupIds: selectedSet,
                      onEditSubject: () =>
                          _openSubjectDialog(existing: subject),
                      onDeleteSubject: () => _confirmDeleteSubject(subject),
                      onAddGroup: () => _openGroupDialog(subjectId: subject.id),
                      onEditGroup: (group) => _openGroupDialog(
                        subjectId: subject.id,
                        existing: group,
                      ),
                      onDeleteGroup: (group) =>
                          _confirmDeleteGroup(subject, group),
                      onToggleGroup: (group) async {
                        final repo = await ref.read(
                          scheduleRepositoryProvider.future,
                        );
                        await repo.toggleGroupInActiveDraft(group.id);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openSubjectDialog({SubjectModel? existing}) async {
    final result = await showDialog<_SubjectFormResult>(
      context: context,
      builder: (_) => _SubjectFormDialog(existing: existing),
    );
    if (result == null || !mounted) return;

    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.upsertSubject(
      id: existing?.id,
      code: result.code,
      name: result.name,
      colorHex: result.colorHex,
      credits: result.credits,
      hoursPerWeek: result.hoursPerWeek,
    );
  }

  Future<void> _confirmDeleteSubject(SubjectModel subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Eliminar Materia'),
        content: Text(
          'Se eliminara "${subject.name}" junto con todos sus grupos y bloques horarios. Continuar?',
        ),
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
    if (confirmed != true || !mounted) return;
    await ScheduleUndoHelper.runDestructiveWithUndo(
      context: context,
      ref: ref,
      undoLabel: 'eliminacion de "${subject.name}"',
      successMessage: 'Materia "${subject.name}" eliminada.',
      action: (repo) async {
        await repo.deleteSubject(subject.id);
        return true;
      },
    );
  }

  Future<void> _openGroupDialog({
    required String subjectId,
    SubjectGroupModel? existing,
  }) async {
    await showGroupEditorDialog(
      context,
      ref,
      subjectId: subjectId,
      existing: existing,
    );
  }

  Future<void> _confirmDeleteGroup(
    SubjectModel subject,
    SubjectGroupModel group,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Eliminar Grupo'),
        content: Text(
          'Eliminar el Grupo ${group.groupCode} de "${subject.name}"?',
        ),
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
    if (confirmed != true || !mounted) return;
    await ScheduleUndoHelper.runDestructiveWithUndo(
      context: context,
      ref: ref,
      undoLabel: 'eliminacion del Grupo ${group.groupCode}',
      successMessage: 'Grupo ${group.groupCode} eliminado.',
      action: (repo) async {
        await repo.deleteGroup(group.id);
        return true;
      },
    );
  }
}

class _SubjectFormResult {
  const _SubjectFormResult({
    required this.name,
    required this.code,
    required this.credits,
    required this.hoursPerWeek,
    required this.colorHex,
  });

  final String name;
  final String code;
  final int credits;
  final int hoursPerWeek;
  final String colorHex;
}

class _SubjectFormDialog extends StatefulWidget {
  const _SubjectFormDialog({this.existing});

  final SubjectModel? existing;

  @override
  State<_SubjectFormDialog> createState() => _SubjectFormDialogState();
}

class _SubjectFormDialogState extends State<_SubjectFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _creditsCtrl;
  late final TextEditingController _hoursCtrl;
  late String _colorHex;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _codeCtrl = TextEditingController(text: widget.existing?.code ?? '');
    _creditsCtrl = TextEditingController(
      text: (widget.existing?.credits ?? 5).toString(),
    );
    _hoursCtrl = TextEditingController(
      text: (widget.existing?.hoursPerWeek ?? 4).toString(),
    );
    _colorHex = widget.existing?.colorHex ?? kSubjectColorPalette[8];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _creditsCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Nueva Materia' : 'Editar Materia'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la materia *',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Clave o codigo',
                  hintText: 'Ej. MAT-101',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _creditsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Creditos'),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 0) ? 'Invalido' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _hoursCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Horas / semana',
                      ),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 0) ? 'Invalido' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Color identificador',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ColorPalettePicker(
                selectedHex: _colorHex,
                onSelected: (hex) => setState(() => _colorHex = hex),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(
              _SubjectFormResult(
                name: _nameCtrl.text.trim(),
                code: _codeCtrl.text.trim(),
                credits: int.tryParse(_creditsCtrl.text.trim()) ?? 0,
                hoursPerWeek: int.tryParse(_hoursCtrl.text.trim()) ?? 0,
                colorHex: _colorHex,
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _GroupFormResult {
  const _GroupFormResult({
    required this.groupCode,
    required this.classroom,
    required this.professor,
    required this.professorRating,
    required this.professorDifficulty,
    required this.tags,
    required this.schedule,
  });

  final String groupCode;
  final String classroom;
  final String professor;
  final double professorRating;
  final String professorDifficulty;
  final List<String> tags;
  final List<ScheduleSlotModel> schedule;
}

class _GroupFormDialog extends StatefulWidget {
  const _GroupFormDialog({this.existing});

  final SubjectGroupModel? existing;

  @override
  State<_GroupFormDialog> createState() => _GroupFormDialogState();
}

class _GroupFormDialogState extends State<_GroupFormDialog> {
  static const _difficulties = ['Baja', 'Media', 'Alta', 'Sin definir'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _groupCodeCtrl;
  late final TextEditingController _classroomCtrl;
  late final TextEditingController _professorCtrl;
  late final TextEditingController _tagsCtrl;
  late double _rating;
  late String _difficulty;
  late List<_EditableSlot> _draftSlots;
  String? _slotError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _groupCodeCtrl = TextEditingController(text: existing?.groupCode ?? 'A');
    _classroomCtrl = TextEditingController(text: existing?.classroom ?? '');
    _professorCtrl = TextEditingController(text: existing?.professor ?? '');
    _tagsCtrl = TextEditingController(text: existing?.tags.join(', ') ?? '');
    _rating = existing?.professorRating ?? 0.0;
    final rawDiff = existing?.professorDifficulty ?? '';
    _difficulty = _difficulties.contains(rawDiff)
        ? rawDiff
        : (existing != null && rawDiff.isEmpty ? 'Sin definir' : 'Media');
    _draftSlots = existing != null && existing.schedule.isNotEmpty
        ? existing.schedule
              .map(
                (s) => _EditableSlot(
                  id: s.id,
                  day: AppConstants.allDays.contains(s.day)
                      ? s.day
                      : AppConstants.allDays.first,
                  startMinutes: s.startMinutes,
                  endMinutes: s.endMinutes,
                ),
              )
              .toList()
        : <_EditableSlot>[
            _EditableSlot(
              id: '',
              day: 'Lun',
              startMinutes: 480,
              endMinutes: 600,
            ),
          ];
  }

  @override
  void dispose() {
    _groupCodeCtrl.dispose();
    _classroomCtrl.dispose();
    _professorCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<int?> _pickMinutes(int currentMinutes) async {
    final initial = TimeOfDay(
      hour: (currentMinutes ~/ 60).clamp(0, 23),
      minute: currentMinutes % 60,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return null;
    return picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: Text(widget.existing == null ? 'Agregar Grupo' : 'Editar Grupo'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _groupCodeCtrl,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Grupo *',
                          hintText: 'A, B, 01...',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Requerido'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _classroomCtrl,
                        decoration: const InputDecoration(labelText: 'Aula'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _professorCtrl,
                  decoration: const InputDecoration(labelText: 'Profesor'),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (diffCtx, diffConstraints) {
                    final difficultyField = DropdownButtonFormField<String>(
                      initialValue: _difficulty,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Dificultad',
                      ),
                      items: _difficulties
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(d, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (v) {
                        if (v != null) setState(() => _difficulty = v);
                      },
                    );
                    final tagsField = TextFormField(
                      controller: _tagsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Etiquetas',
                        hintText: 'Teoria, Lab',
                      ),
                    );

                    if (diffConstraints.maxWidth < 320) {
                      return Column(
                        children: [
                          difficultyField,
                          const SizedBox(height: 10),
                          tagsField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: difficultyField),
                        const SizedBox(width: 10),
                        Expanded(child: tagsField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Estrellas:',
                      style: TextStyle(fontSize: 13, color: palette.textMuted),
                    ),
                    const SizedBox(width: 4),
                    for (var s = 1; s <= 5; s++)
                      IconButton(
                        tooltip: '$s estrellas',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setState(() => _rating = s.toDouble()),
                        icon: Icon(
                          _rating >= s
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: _rating >= s
                              ? palette.warning
                              : palette.textDim,
                          size: 22,
                        ),
                      ),
                    if (_rating > 0)
                      TextButton(
                        onPressed: () => setState(() => _rating = 0),
                        child: const Text('Limpiar'),
                      ),
                  ],
                ),
                const Divider(height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    const Text(
                      'Bloques de Horario',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _draftSlots.add(
                            _EditableSlot(
                              id: '',
                              day: 'Mie',
                              startMinutes: 480,
                              endMinutes: 600,
                            ),
                          );
                        });
                      },
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Agregar dia'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < _draftSlots.length; i++)
                  Padding(
                    key: ObjectKey(_draftSlots[i]),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LayoutBuilder(
                      builder: (slotCtx, slotConstraints) {
                        final isNarrow = slotConstraints.maxWidth < 400;
                        final dayDropdown = DropdownButtonFormField<String>(
                          initialValue: _draftSlots[i].day,
                          isDense: true,
                          isExpanded: true,
                          items: AppConstants.allDays
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(
                                    d,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (d) {
                            if (d != null) {
                              setState(() => _draftSlots[i].day = d);
                            }
                          },
                        );
                        final startBtn = OutlinedButton(
                          onPressed: () async {
                            final picked = await _pickMinutes(
                              _draftSlots[i].startMinutes,
                            );
                            if (!mounted || picked == null) return;
                            setState(() {
                              _draftSlots[i].startMinutes = picked;
                              _slotError = null;
                            });
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              TimeUtils.formatMinutesToTime(
                                _draftSlots[i].startMinutes,
                              ),
                            ),
                          ),
                        );
                        final endBtn = OutlinedButton(
                          onPressed: () async {
                            final picked = await _pickMinutes(
                              _draftSlots[i].endMinutes,
                            );
                            if (!mounted || picked == null) return;
                            setState(() {
                              _draftSlots[i].endMinutes = picked;
                              _slotError = null;
                            });
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              TimeUtils.formatMinutesToTime(
                                _draftSlots[i].endMinutes,
                              ),
                            ),
                          ),
                        );
                        final deleteBtn = _draftSlots.length > 1
                            ? IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  setState(() {
                                    _draftSlots.removeAt(i);
                                    _slotError = null;
                                  });
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: palette.danger,
                                ),
                              )
                            : const SizedBox.shrink();

                        if (isNarrow) {
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: palette.bgSecondary,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: palette.borderColor),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: dayDropdown),
                                    deleteBtn,
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(child: startBtn),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Text('-'),
                                    ),
                                    Expanded(child: endBtn),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }

                        return Row(
                          children: [
                            SizedBox(width: 112, child: dayDropdown),
                            const SizedBox(width: 6),
                            Expanded(child: startBtn),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Text('-'),
                            ),
                            Expanded(child: endBtn),
                            deleteBtn,
                          ],
                        );
                      },
                    ),
                  ),
                if (_slotError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _slotError!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            for (final slot in _draftSlots) {
              if (slot.startMinutes >= slot.endMinutes) {
                setState(() {
                  _slotError =
                      'En ${slot.day}, la hora de inicio debe ser menor a la de fin.';
                });
                return;
              }
            }
            for (var i = 0; i < _draftSlots.length; i++) {
              for (var j = i + 1; j < _draftSlots.length; j++) {
                final a = _draftSlots[i];
                final b = _draftSlots[j];
                if (a.day == b.day &&
                    TimeUtils.slotsOverlap(
                      a.startMinutes,
                      a.endMinutes,
                      b.startMinutes,
                      b.endMinutes,
                    )) {
                  setState(() {
                    _slotError =
                        'Dos bloques del mismo grupo se empalman en ${a.day}.';
                  });
                  return;
                }
              }
            }
            final tags = _tagsCtrl.text
                .split(',')
                .map((t) => t.trim())
                .where((t) => t.isNotEmpty)
                .toList(growable: false);
            final slots = _draftSlots
                .map(
                  (s) => ScheduleSlotModel(
                    id: s.id,
                    day: s.day,
                    startMinutes: s.startMinutes,
                    endMinutes: s.endMinutes,
                  ),
                )
                .toList(growable: false);
            Navigator.of(context).pop(
              _GroupFormResult(
                groupCode: _groupCodeCtrl.text.trim(),
                classroom: _classroomCtrl.text.trim(),
                professor: _professorCtrl.text.trim(),
                professorRating: _rating,
                professorDifficulty: _difficulty == 'Sin definir'
                    ? ''
                    : _difficulty,
                tags: tags,
                schedule: slots,
              ),
            );
          },
          child: const Text('Guardar grupo'),
        ),
      ],
    );
  }
}

class _EditableSlot {
  _EditableSlot({
    required this.id,
    required this.day,
    required this.startMinutes,
    required this.endMinutes,
  });

  final String id;
  String day;
  int startMinutes;
  int endMinutes;
}

class _SubjectManagerCard extends StatelessWidget {
  const _SubjectManagerCard({
    required this.subject,
    required this.selectedGroupIds,
    required this.onEditSubject,
    required this.onDeleteSubject,
    required this.onAddGroup,
    required this.onEditGroup,
    required this.onDeleteGroup,
    required this.onToggleGroup,
  });

  final SubjectModel subject;
  final Set<String> selectedGroupIds;
  final VoidCallback onEditSubject;
  final VoidCallback onDeleteSubject;
  final VoidCallback onAddGroup;
  final ValueChanged<SubjectGroupModel> onEditGroup;
  final ValueChanged<SubjectGroupModel> onDeleteGroup;
  final ValueChanged<SubjectGroupModel> onToggleGroup;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final subjectColor = parseHexColor(subject.colorHex);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Positioned(
            key: ValueKey('subject_color_bar_${subject.id}'),
            left: 0,
            top: 0,
            bottom: 0,
            width: 24,
            child: ColoredBox(color: subjectColor),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.subjectCardBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: palette.subjectCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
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
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  subject.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textMain,
                                  ),
                                ),
                                Text(
                                  '${subject.code.isEmpty ? "Sin clave" : subject.code} | '
                                  '${subject.credits} creditos | ${subject.hoursPerWeek} hrs/sem',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: onAddGroup,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Grupo'),
                          ),
                          IconButton(
                            tooltip: 'Editar materia',
                            onPressed: onEditSubject,
                            icon: const Icon(Icons.edit_outlined, size: 19),
                          ),
                          IconButton(
                            tooltip: 'Eliminar materia',
                            onPressed: onDeleteSubject,
                            icon: Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: palette.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (subject.groups.isEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Sin grupos registrados aun.',
                      style: TextStyle(fontSize: 12.5, color: palette.textDim),
                    ),
                  ] else ...[
                    const SizedBox(height: 10),
                    Divider(height: 1, color: palette.subjectCardBorder),
                    const SizedBox(height: 10),
                    for (final group in subject.groups)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.bgCard,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: palette.borderColor),
                        ),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Grupo ${group.groupCode}'
                                  '${group.professor.isNotEmpty ? " - ${group.professor}" : ""}'
                                  '${group.classroom.isNotEmpty ? " (${group.classroom})" : ""}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textMain,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  group.schedule.isEmpty
                                      ? 'Sin horario asignado'
                                      : group.schedule
                                            .map(
                                              (s) =>
                                                  '${s.day} ${TimeUtils.formatMinutesToTime(s.startMinutes)}-${TimeUtils.formatMinutesToTime(s.endMinutes)}',
                                            )
                                            .join('  |  '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Switch(
                                  value: selectedGroupIds.contains(group.id),
                                  activeThumbColor: subjectColor,
                                  onChanged: (_) => onToggleGroup(group),
                                ),
                                IconButton(
                                  tooltip: 'Editar grupo',
                                  onPressed: () => onEditGroup(group),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar grupo',
                                  onPressed: () => onDeleteGroup(group),
                                  icon: Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: palette.danger,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
