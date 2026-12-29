import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/backup/backup_io_service.dart';
import 'package:horario_escolar/data/export/export_delivery_service.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

/// Secciones principales de la aplicacion.
enum AppSection { schedule, professors, manage, settings }

class _CurrentSectionNotifier extends Notifier<AppSection> {
  @override
  AppSection build() => AppSection.schedule;

  void select(AppSection section) {
    state = section;
  }
}

/// Seccion actualmente visible en la interfaz.
final currentSectionProvider =
    NotifierProvider<_CurrentSectionNotifier, AppSection>(
      _CurrentSectionNotifier.new,
    );

class _RightSidebarOpenNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  void setOpen(bool value) => state = value;
}

/// Estado de visibilidad del panel lateral de Materias y Grupos en escritorio.
final rightSidebarOpenProvider =
    NotifierProvider<_RightSidebarOpenNotifier, bool>(
      _RightSidebarOpenNotifier.new,
    );

class _LeftSidebarExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  void setExpanded(bool value) => state = value;
}

/// Estado desplegado/plegado de la barra lateral izquierda en escritorio.
final leftSidebarExpandedProvider =
    NotifierProvider<_LeftSidebarExpandedNotifier, bool>(
      _LeftSidebarExpandedNotifier.new,
    );

class _SummaryPopoverOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void setOpen(bool value) => state = value;
}

/// Estado de la tarjeta flotante de Resumen de Carga cuando el menu izquierdo
/// esta plegado en modo solo iconos.
final summaryPopoverOpenProvider =
    NotifierProvider<_SummaryPopoverOpenNotifier, bool>(
      _SummaryPopoverOpenNotifier.new,
    );

class _ScheduleZoomOverrideNotifier extends Notifier<double?> {
  @override
  double? build() => null;

  void setPending(double? value) => state = value;
}

/// Estado optimista temporal del zoom mientras se confirma la escritura en SQLite.
final scheduleZoomOverrideProvider =
    NotifierProvider<_ScheduleZoomOverrideNotifier, double?>(
      _ScheduleZoomOverrideNotifier.new,
    );

class _MobileDayViewModeNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setDayMode(bool value) => state = value;
}

/// En pantallas moviles estrechas alterna entre vista por dia y cuadricula semanal.
final mobileDayViewModeProvider =
    NotifierProvider<_MobileDayViewModeNotifier, bool>(
      _MobileDayViewModeNotifier.new,
    );

class _SelectedMobileDayNotifier extends Notifier<String> {
  @override
  String build() => AppConstants.allDays.first;

  void select(String day) => state = day;
}

/// Dia seleccionado en la vista diaria movil.
final selectedMobileDayProvider =
    NotifierProvider<_SelectedMobileDayNotifier, String>(
      _SelectedMobileDayNotifier.new,
    );

/// Estilos de visualizacion disponibles en Ranking de Profesores.
enum ProfessorsViewMode { list, gridLarge, gridMedium, gridSmall }

class _ProfessorsViewModeNotifier extends Notifier<ProfessorsViewMode> {
  @override
  ProfessorsViewMode build() => ProfessorsViewMode.gridMedium;

  void select(ProfessorsViewMode mode) => state = mode;
}

/// Modo de visualizacion activo para la pantalla de Ranking de Profesores.
final professorsViewModeProvider =
    NotifierProvider<_ProfessorsViewModeNotifier, ProfessorsViewMode>(
      _ProfessorsViewModeNotifier.new,
    );

class _StorageNoticeDismissedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

/// Permite ocultar temporalmente el banner informativo de ruta de respaldo.
final storageNoticeDismissedProvider =
    NotifierProvider<_StorageNoticeDismissedNotifier, bool>(
      _StorageNoticeDismissedNotifier.new,
    );

class _HighlightGapHoursNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setHighlighted(bool value) => state = value;
}

/// Activa o desactiva el resaltado de huecos libres (horas muertas) en el horario.
final highlightGapHoursProvider =
    NotifierProvider<_HighlightGapHoursNotifier, bool>(
      _HighlightGapHoursNotifier.new,
    );

/// Proveedor del servicio nativo de lectura/exportacion de respaldos JSON.
final backupIoServiceProvider = Provider<BackupIoService>((ref) {
  return const BackupIoService();
});

/// Proveedor del servicio de entrega de exportaciones PNG y PDF.
final exportDeliveryServiceProvider = Provider<ExportDeliveryService>((ref) {
  return const ExportDeliveryService();
});

/// Instantanea guardada para revertir una eliminacion o reinicio reciente.
class UndoHistoryEntry {
  const UndoHistoryEntry({
    required this.description,
    required this.previousSnapshot,
  });

  final String description;
  final ScheduleSnapshot previousSnapshot;
}

class _UndoHistoryNotifier extends Notifier<List<UndoHistoryEntry>> {
  static const int _maxEntries = 15;

  @override
  List<UndoHistoryEntry> build() => const [];

  void push(String description, ScheduleSnapshot previousSnapshot) {
    final next = <UndoHistoryEntry>[
      ...state,
      UndoHistoryEntry(
        description: description,
        previousSnapshot: previousSnapshot,
      ),
    ];
    if (next.length > _maxEntries) {
      next.removeAt(0);
    }
    state = List.unmodifiable(next);
  }

  UndoHistoryEntry? popLast() {
    if (state.isEmpty) return null;
    final last = state.last;
    state = List.unmodifiable(state.sublist(0, state.length - 1));
    return last;
  }

  void clear() => state = const [];
}

/// Pila de historial para deshacer borrados, importaciones o restablecimientos.
final undoHistoryProvider =
    NotifierProvider<_UndoHistoryNotifier, List<UndoHistoryEntry>>(
      _UndoHistoryNotifier.new,
    );

class _HoveredPreviewGroupIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setGroupId(String? groupId) => state = groupId;
}

/// ID del grupo previsualizado en la cuadricula al pasar el mouse en escritorio.
final hoveredPreviewGroupIdProvider =
    NotifierProvider<_HoveredPreviewGroupIdNotifier, String?>(
      _HoveredPreviewGroupIdNotifier.new,
    );

class _SearchShortcutTriggerNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state = state + 1;
}

/// Contador incremental para enfocar el buscador activo con `Ctrl+F`.
final searchShortcutTriggerProvider =
    NotifierProvider<_SearchShortcutTriggerNotifier, int>(
      _SearchShortcutTriggerNotifier.new,
    );

class _OnboardingReplayRequestedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;
}

/// Controla la apertura manual de la guia interactiva desde Configuracion.
final onboardingReplayRequestedProvider =
    NotifierProvider<_OnboardingReplayRequestedNotifier, bool>(
      _OnboardingReplayRequestedNotifier.new,
    );
