import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/data/storage/browser_storage_info.dart';
import 'package:horario_escolar/data/storage/web_key_value_store.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';

/// Proveedor del almacen clave-valor respaldado por `window.localStorage`.
final webKeyValueStoreProvider = Provider<WebKeyValueStore>((ref) {
  return createPlatformKeyValueStore();
});

/// Resuelve el estado del almacenamiento local en el navegador.
final databaseLocationProvider = FutureProvider<DatabaseLocationInfo>((
  ref,
) async {
  return ref.watch(webKeyValueStoreProvider).describeStorage();
});

/// Carga la cadena del JSON semilla inicial desde los assets de la app.
final initialSeedJsonProvider = FutureProvider<String?>((ref) async {
  try {
    return await rootBundle.loadString(AppConstants.initialSeedAssetPath);
  } catch (_) {
    return null;
  }
});

/// Repositorio principal inicializado con datos guardados en navegador o seed.
final scheduleRepositoryProvider = FutureProvider<ScheduleRepository>((
  ref,
) async {
  final store = ref.watch(webKeyValueStoreProvider);
  final seedJson = await ref.watch(initialSeedJsonProvider.future);
  final repo = ScheduleRepository(store);
  await repo.ensureInitialized(seedJson: seedJson);
  ref.onDispose(repo.dispose);
  return repo;
});

/// Stream reactivo del estado completo del horario almacenado en navegador.
final scheduleSnapshotProvider = StreamProvider<ScheduleSnapshot>((ref) async* {
  final repo = await ref.watch(scheduleRepositoryProvider.future);
  yield* repo.watchSnapshot();
});

/// Metricas calculadas en tiempo real sobre el borrador activo.
final scheduleMetricsProvider = Provider<AsyncValue<ScheduleMetrics>>((ref) {
  final snapshotAsync = ref.watch(scheduleSnapshotProvider);
  return snapshotAsync.whenData(ScheduleCalculator.calculateMetrics);
});

/// Aviso informativo si el navegador restringio `localStorage`.
final databaseStorageNoticeProvider = Provider<String?>((ref) {
  return ref.watch(databaseLocationProvider).maybeWhen(
        data: (info) => info.usedFallback ? info.noticeMessage : null,
        orElse: () => null,
      );
});
