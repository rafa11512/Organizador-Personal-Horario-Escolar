import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_notifications.dart';

/// Acciones reutilizables para importar, exportar y restablecer respaldos JSON.
class BackupActions {
  BackupActions._();

  static Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final repo = await ref.read(scheduleRepositoryProvider.future);
      final backupIo = ref.read(backupIoServiceProvider);
      final jsonStr = await repo.exportBackupJson();
      final outcome = await backupIo.exportJsonContent(jsonStr);
      if (!context.mounted) return;
      if (outcome.completed) {
        showSuccessNotification(context, outcome.message);
      }
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo exportar la copia: $err')),
      );
    }
  }

  static Future<void> importBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final backupIo = ref.read(backupIoServiceProvider);
      final rawJson = await backupIo.pickJsonContent();
      if (rawJson == null || !context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: const Text('Cargar Copia de Seguridad'),
          content: const Text(
            'Al importar este archivo se reemplazaran tus materias, grupos y borradores actuales por los del respaldo. Deseas continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Importar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final repo = await ref.read(scheduleRepositoryProvider.future);
      await repo.importBackupJson(rawJson);
      ref.read(scheduleZoomOverrideProvider.notifier).setPending(null);
      if (!context.mounted) return;
      showSuccessNotification(context, 'Copia importada correctamente.');
    } on BackupFormatException catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(err.message)));
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Error al leer la copia: $err')),
      );
    }
  }

  static Future<void> resetToSeed(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Restablecer Datos de Ejemplo'),
        content: const Text(
          'Esta accion eliminara tus materias y borradores actuales y cargara nuevamente los datos de ejemplo iniciales. Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final repo = await ref.read(scheduleRepositoryProvider.future);
      final seedJson = await ref.read(initialSeedJsonProvider.future);
      if (seedJson == null || seedJson.trim().isEmpty) {
        if (!context.mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('No se encontro la plantilla inicial.'),
          ),
        );
        return;
      }
      await repo.resetToSeed(seedJson);
      ref.read(scheduleZoomOverrideProvider.notifier).setPending(null);
      if (!context.mounted) return;
      showSuccessNotification(context, 'Datos restablecidos al ejemplo inicial.');
    } catch (err) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo restablecer: $err')),
      );
    }
  }
}
