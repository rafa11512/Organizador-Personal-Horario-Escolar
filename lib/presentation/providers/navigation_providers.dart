import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/backup/backup_io_service.dart';
import 'package:horario_escolar/data/export/export_delivery_service.dart';

/// Secciones principales de la aplicacion.
enum AppSection {
  schedule,
  professors,
  manage,
  settings,
  about,
}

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

class _ScheduleZoomNotifier extends Notifier<double> {
  @override
  double build() => 1.0;

  void zoomIn() => state = (state + 0.1).clamp(0.6, 1.8);

  void zoomOut() => state = (state - 0.1).clamp(0.6, 1.8);

  void reset() => state = 1.0;
}

/// Nivel de zoom del visualizador de horario.
final scheduleZoomProvider = NotifierProvider<_ScheduleZoomNotifier, double>(
  _ScheduleZoomNotifier.new,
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

/// Proveedor del servicio nativo de lectura/exportacion de respaldos JSON.
final backupIoServiceProvider = Provider<BackupIoService>((ref) {
  return const BackupIoService();
});

/// Proveedor del servicio de entrega de exportaciones PNG y PDF.
final exportDeliveryServiceProvider = Provider<ExportDeliveryService>((ref) {
  return const ExportDeliveryService();
});
