import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:path_provider/path_provider.dart';

/// Resuelve la ubicacion del archivo SQLite segun plataforma y permisos.
final databaseLocationProvider = FutureProvider<DatabaseLocationInfo>((
  ref,
) async {
  return DatabasePathResolver.resolve();
});

/// Instancia unica de [AppDatabase] cerrada automaticamente al liberar el scope.
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final location = await ref.watch(databaseLocationProvider.future);
  String? tempPath;
  try {
    tempPath = (await getTemporaryDirectory()).path;
  } catch (_) {
    tempPath = null;
  }
  final db = AppDatabase.fromFile(
    location.file,
    tempDirectoryPath: tempPath,
  );
  ref.onDispose(db.close);
  return db;
});

/// Carga la cadena del JSON semilla inicial desde los assets de la app.
final initialSeedJsonProvider = FutureProvider<String?>((ref) async {
  try {
    return await rootBundle.loadString(AppConstants.initialSeedAssetPath);
  } catch (_) {
    return null;
  }
});

/// Repositorio principal inicializado con seed en primer arranque.
final scheduleRepositoryProvider = FutureProvider<ScheduleRepository>((
  ref,
) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final seedJson = await ref.watch(initialSeedJsonProvider.future);
  final repo = ScheduleRepository(db);
  await repo.ensureInitialized(seedJson: seedJson);
  return repo;
});

/// Stream reactivo del estado completo del horario almacenado en SQLite.
final scheduleSnapshotProvider = StreamProvider<ScheduleSnapshot>((ref) async* {
  final repo = await ref.watch(scheduleRepositoryProvider.future);
  yield* repo.watchSnapshot();
});

/// Metricas calculadas en tiempo real sobre el borrador activo.
final scheduleMetricsProvider = Provider<AsyncValue<ScheduleMetrics>>((ref) {
  final snapshotAsync = ref.watch(scheduleSnapshotProvider);
  return snapshotAsync.whenData(ScheduleCalculator.calculateMetrics);
});

/// Aviso informativo si en Windows se uso la carpeta AppData como respaldo.
final databaseStorageNoticeProvider = Provider<String?>((ref) {
  return ref.watch(databaseLocationProvider).maybeWhen(
        data: (info) => info.usedFallback ? info.noticeMessage : null,
        orElse: () => null,
      );
});
