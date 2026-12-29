import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/screens/about_screen.dart';
import 'package:horario_escolar/presentation/widgets/backup_actions.dart';
import 'package:horario_escolar/presentation/widgets/schedule_slot_block_card.dart';

/// Abre la ventana flotante de configuracion sobre la vista actual.
Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const SettingsDialog(),
  );
}

/// Ventana modal flotante de configuracion visual, rango de horas, dias y respaldos.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final snapshotAsync = ref.watch(scheduleSnapshotProvider);
    final screenSize = MediaQuery.sizeOf(context);
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final usableHeight = (screenSize.height - viewInsetsBottom).clamp(
      220.0,
      screenSize.height,
    );
    final isCompact = screenSize.width < 640;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 40,
        vertical: 24,
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      title: Row(
        children: [
          Icon(Icons.tune_rounded, color: palette.accentPrimary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Configuracion',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: palette.settingsSurfaceText,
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
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: (usableHeight - 220).clamp(110.0, 620.0),
        ),
        child: SizedBox(
          width: 640,
          child: snapshotAsync.when(
            loading: () => const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error al cargar configuracion: $err'),
            ),
            data: (snapshot) => _SettingsBody(
              snapshot: snapshot,
              showHeader: false,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}

/// Pantalla de configuracion visual, rango de horas, dias y respaldos.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.snapshot});

  final ScheduleSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return _SettingsBody(
      snapshot: snapshot,
      showHeader: true,
      padding: const EdgeInsets.all(16),
    );
  }
}

class _SettingsBody extends ConsumerStatefulWidget {
  const _SettingsBody({
    required this.snapshot,
    required this.showHeader,
    required this.padding,
  });

  final ScheduleSnapshot snapshot;
  final bool showHeader;
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends ConsumerState<_SettingsBody> {
  late TextEditingController _termCtrl;
  String? _noticeMessage;
  bool _noticeIsError = false;

  void _showNotice(String message, {bool isError = false}) {
    setState(() {
      _noticeMessage = message;
      _noticeIsError = isError;
    });
  }

  Future<void> _applyTerm(String raw) async {
    final nextTerm = raw.trim();
    if (nextTerm.isEmpty) {
      _showNotice(
        'El nombre del periodo no puede quedar vacio.',
        isError: true,
      );
      return;
    }
    final repo = await ref.read(scheduleRepositoryProvider.future);
    await repo.updateSettings(term: nextTerm);
    if (!mounted) return;
    _showNotice('Periodo actualizado.');
  }

  @override
  void initState() {
    super.initState();
    _termCtrl = TextEditingController(text: widget.snapshot.settings.term);
  }

  @override
  void didUpdateWidget(covariant _SettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.settings.term != widget.snapshot.settings.term &&
        _termCtrl.text != widget.snapshot.settings.term) {
      _termCtrl.text = widget.snapshot.settings.term;
    }
  }

  @override
  void dispose() {
    _termCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final settings = widget.snapshot.settings;
    final locationAsync = ref.watch(databaseLocationProvider);

    return SingleChildScrollView(
      padding: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showHeader) ...[
            Text(
              'Configuracion',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: palette.settingsSurfaceText,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            'Personaliza las preferencias visuales y funcionales de tu organizador.',
            style: TextStyle(fontSize: 13, color: palette.textMuted),
          ),
          if (_noticeMessage != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _noticeIsError
                    ? palette.dangerLight
                    : palette.accentLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _noticeIsError
                      ? palette.dangerBorder
                      : palette.accentPrimary,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _noticeIsError
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline,
                    size: 18,
                    color: _noticeIsError
                        ? palette.danger
                        : palette.accentPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _noticeMessage!,
                      style: TextStyle(fontSize: 12.5, color: palette.textMain),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ocultar aviso',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _noticeMessage = null),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          _SettingsSectionCard(
            title: 'Periodo / Semestre',
            icon: Icons.school_outlined,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _termCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del periodo',
                      isDense: true,
                    ),
                    onSubmitted: _applyTerm,
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => _applyTerm(_termCtrl.text),
                  child: const Text('Aplicar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Dias Visibles',
            icon: Icons.calendar_view_week_outlined,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.allDays
                  .map((day) {
                    final isSelected = settings.activeDays.contains(day);
                    return FilterChip(
                      label: Text(day),
                      selected: isSelected,
                      onSelected: (checked) async {
                        final updated = Set<String>.from(settings.activeDays);
                        if (checked) {
                          updated.add(day);
                        } else {
                          if (updated.length <= 1) {
                            _showNotice(
                              'Debe quedar al menos un dia visible.',
                              isError: true,
                            );
                            return;
                          }
                          updated.remove(day);
                        }
                        final ordered = AppConstants.allDays
                            .where(updated.contains)
                            .toList(growable: false);
                        final repo = await ref.read(
                          scheduleRepositoryProvider.future,
                        );
                        await repo.updateSettings(activeDays: ordered);
                        if (mounted && _noticeMessage != null) {
                          setState(() => _noticeMessage = null);
                        }
                      },
                    );
                  })
                  .toList(growable: false),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Rango de Horas',
            icon: Icons.schedule_outlined,
            child: Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _HourDropdown(
                  label: 'Hora de Inicio',
                  value: settings.startHour,
                  palette: palette,
                  onChanged: (start) async {
                    if (start > settings.endHour) {
                      _showNotice(
                        'La hora de inicio debe ser menor o igual a la de fin.',
                        isError: true,
                      );
                      return;
                    }
                    final repo = await ref.read(
                      scheduleRepositoryProvider.future,
                    );
                    await repo.updateSettings(startHour: start);
                    if (mounted && _noticeMessage != null) {
                      setState(() => _noticeMessage = null);
                    }
                  },
                ),
                _HourDropdown(
                  label: 'Hora de Fin',
                  value: settings.endHour,
                  palette: palette,
                  onChanged: (end) async {
                    if (end < settings.startHour) {
                      _showNotice(
                        'La hora de fin debe ser mayor o igual a la de inicio.',
                        isError: true,
                      );
                      return;
                    }
                    final repo = await ref.read(
                      scheduleRepositoryProvider.future,
                    );
                    await repo.updateSettings(endHour: end);
                    if (mounted && _noticeMessage != null) {
                      setState(() => _noticeMessage = null);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Tema Visual Completo',
            icon: Icons.palette_outlined,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kThemeOptions
                  .map((option) {
                    final selected = settings.theme == option.id;
                    return Material(
                      type: MaterialType.transparency,
                      borderRadius: BorderRadius.circular(10),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          final repo = await ref.read(
                            scheduleRepositoryProvider.future,
                          );
                          await repo.updateSettings(theme: option.id);
                        },
                        child: Container(
                          width: 112,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: palette.bgCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? palette.accentPrimary
                                  : palette.borderColor,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: option.previewColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: palette.borderLight,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                option.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: palette.textMain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Tamano de Letra',
            icon: Icons.format_size_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ajusta la tipografia de la vista principal (menu, horario y materias) usando valores numericos. El tamano actual normal es ${AppConstants.defaultFontSize}.',
                  style: TextStyle(fontSize: 12, color: palette.textMuted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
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
                            tooltip: 'Reducir letra',
                            visualDensity: VisualDensity.compact,
                            onPressed:
                                settings.fontSize <= AppConstants.minFontSize
                                ? null
                                : () async {
                                    final repo = await ref.read(
                                      scheduleRepositoryProvider.future,
                                    );
                                    await repo.updateSettings(
                                      fontSize: settings.fontSize - 1,
                                    );
                                  },
                            icon: const Icon(Icons.remove_rounded, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              settings.fontSize == AppConstants.defaultFontSize
                                  ? '${settings.fontSize} (Normal)'
                                  : '${settings.fontSize}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.textMain,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Aumentar letra',
                            visualDensity: VisualDensity.compact,
                            onPressed:
                                settings.fontSize >= AppConstants.maxFontSize
                                ? null
                                : () async {
                                    final repo = await ref.read(
                                      scheduleRepositoryProvider.future,
                                    );
                                    await repo.updateSettings(
                                      fontSize: settings.fontSize + 1,
                                    );
                                  },
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                    ),
                    for (final sizeOption in AppConstants.fontSizeOptions)
                      ChoiceChip(
                        label: Text(
                          sizeOption == AppConstants.defaultFontSize
                              ? '$sizeOption (Normal)'
                              : '$sizeOption',
                        ),
                        selected: settings.fontSize == sizeOption,
                        onSelected: (_) async {
                          final repo = await ref.read(
                            scheduleRepositoryProvider.future,
                          );
                          await repo.updateSettings(fontSize: sizeOption);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Estilo de Cuadricula de Horarios',
            icon: Icons.grid_view_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (gridCtx, gridConstraints) {
                    final twoCols = gridConstraints.maxWidth >= 420;
                    final itemWidth = twoCols
                        ? (gridConstraints.maxWidth - 10) / 2
                        : gridConstraints.maxWidth;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: kGridStyleOptions
                          .map((option) {
                            final selected = settings.gridStyle == option.id;
                            return Material(
                              type: MaterialType.transparency,
                              borderRadius: BorderRadius.circular(10),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () async {
                                  final repo = await ref.read(
                                    scheduleRepositoryProvider.future,
                                  );
                                  await repo.updateSettings(
                                    gridStyle: option.id,
                                  );
                                },
                                child: Container(
                                  width: itemWidth,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: palette.bgCard,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selected
                                          ? palette.accentPrimary
                                          : palette.borderColor,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.name,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textMain,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        option.description,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          })
                          .toList(growable: false),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Vista previa de ejemplo',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 280,
                        height: 106,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: palette.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.borderColor),
                        ),
                        child: Stack(
                          children: [
                            if (settings.gridStyle == 'dots')
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: DotGridPainter(
                                    dotColor: palette.borderLight.withValues(
                                      alpha: 0.7,
                                    ),
                                    spacing: 14,
                                    dotRadius: 1.3,
                                  ),
                                ),
                              )
                            else
                              Positioned.fill(
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: palette.borderColor
                                                  .withValues(alpha: 0.65),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: SizedBox()),
                                  ],
                                ),
                              ),
                            Center(
                              child: SizedBox(
                                width: 224,
                                height: 76,
                                child: ScheduleSlotBlockCard(
                                  title: 'Estructuras de Datos',
                                  timeAndGroup: '09:00-11:00 | Gpo A',
                                  classroom: 'Lab Computo 2',
                                  baseColor: const Color(0xFF7C3AED),
                                  gridStyle: settings.gridStyle,
                                  visibleHeight: 76,
                                  animateStyle: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Guia de Uso',
            icon: Icons.help_outline_rounded,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Como usar la aplicacion',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textMain,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Recorrido visual rapido por el horario, atajos, widget y respaldos.',
                      style: TextStyle(fontSize: 12, color: palette.textMuted),
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    if (!widget.showHeader) {
                      Navigator.of(context).pop();
                    }
                    ref
                        .read(onboardingReplayRequestedProvider.notifier)
                        .setOpen(true);
                  },
                  icon: const Icon(Icons.slideshow_rounded, size: 18),
                  label: const Text('Ver guia de uso'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSectionCard(
            title: 'Base de Datos Local y Copias de Seguridad',
            icon: Icons.storage_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                locationAsync.when(
                  loading: () => const Text('Verificando ubicacion de BD...'),
                  error: (err, _) => Text('Error de ubicacion: $err'),
                  data: (loc) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modo activo: ${_describeStorageMode(loc.mode)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.textMain,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        loc.filePath,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textMuted,
                        ),
                      ),
                      if (loc.usedFallback && loc.noticeMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          loc.noticeMessage!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: palette.warning,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => BackupActions.exportBackup(context, ref),
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Guardar Copia (.json)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => BackupActions.importBackup(context, ref),
                      icon: const Icon(Icons.upload_file_outlined, size: 18),
                      label: const Text('Cargar Copia (.json)'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => BackupActions.resetToSeed(context, ref),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Restablecer ejemplo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => BackupActions.clearAll(context, ref),
                      icon: Icon(
                        Icons.delete_sweep_outlined,
                        size: 18,
                        color: palette.danger,
                      ),
                      label: Text(
                        'Limpiar todo',
                        style: TextStyle(color: palette.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _SettingsSectionCard(
            title: 'Acerca de',
            icon: Icons.info_outline_rounded,
            child: AboutInlineContent(),
          ),
        ],
      ),
    );
  }

  String _describeStorageMode(DatabaseStorageMode mode) {
    switch (mode) {
      case DatabaseStorageMode.portableExecutableDir:
        return 'Portable junto al ejecutable';
      case DatabaseStorageMode.appSupportFallback:
        return 'Carpeta de usuario (AppData respaldo)';
      case DatabaseStorageMode.mobilePrivate:
        return 'Almacenamiento privado de la aplicacion';
    }
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.settingsSurfaceBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.settingsSurfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: palette.accentPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: palette.settingsSurfaceText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _HourDropdown extends StatelessWidget {
  const _HourDropdown({
    required this.label,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  final String label;
  final int value;
  final AppPalette palette;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, isDense: true),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: value.clamp(0, 23),
            isDense: true,
            isExpanded: true,
            dropdownColor: palette.bgCard,
            items: List.generate(
              24,
              (h) => DropdownMenuItem<int>(
                value: h,
                child: Text('${h.toString().padLeft(2, '0')}:00'),
              ),
            ),
            onChanged: (selected) {
              if (selected != null) onChanged(selected);
            },
          ),
        ),
      ),
    );
  }
}
