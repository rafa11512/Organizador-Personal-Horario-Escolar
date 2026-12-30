import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_notifications.dart';

/// Ejecuta acciones destructivas guardando una instantanea previa para deshacer.
class ScheduleUndoHelper {
  ScheduleUndoHelper._();

  static bool _isRestoring = false;

  /// Captura el estado previo antes de ejecutar [action] y muestra una
  /// notificacion flotante con boton "Deshacer" si hubo cambios.
  static Future<void> runDestructiveWithUndo({
    required BuildContext context,
    required WidgetRef ref,
    required String undoLabel,
    required String successMessage,
    required Future<bool> Function(ScheduleRepository repo) action,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final repo = await ref.read(scheduleRepositoryProvider.future);
    final before = await repo.loadSnapshot();
    final didMutate = await action(repo);
    if (!didMutate || !context.mounted) return;

    container.read(undoHistoryProvider.notifier).push(undoLabel, before);
    showUndoNotification(
      context,
      message: successMessage,
      onUndo: () => restoreLastUndoWithContainer(
        container: container,
        messenger: messenger,
      ),
    );
  }

  /// Restaura la ultima instantanea guardada usando [context] y [ref].
  static Future<bool> restoreLastUndo(BuildContext context, WidgetRef ref) {
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.maybeOf(context);
    return restoreLastUndoWithContainer(
      container: container,
      messenger: messenger,
    );
  }

  /// Restaura la ultima instantanea guardada aun si la pantalla origen cambio.
  static Future<bool> restoreLastUndoWithContainer({
    required ProviderContainer container,
    required ScaffoldMessengerState? messenger,
  }) async {
    if (_isRestoring) return false;
    final entry = container.read(undoHistoryProvider.notifier).popLast();
    if (entry == null) return false;

    _isRestoring = true;
    try {
      final repo = await container.read(scheduleRepositoryProvider.future);
      await repo.replaceAllData(entry.previousSnapshot);
      container.read(scheduleZoomOverrideProvider.notifier).setPending(null);

      final ctx = messenger?.context;
      if (ctx != null && ctx.mounted) {
        showSuccessNotification(ctx, 'Deshecho: ${entry.description}.');
      }
      return true;
    } finally {
      _isRestoring = false;
    }
  }
}
