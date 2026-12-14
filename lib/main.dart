import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';

void main() {
  runApp(const ProviderScope(child: HorarioEscolarApp()));
}

/// Raiz de la aplicacion Organizador de Horario Escolar v2.0.
class HorarioEscolarApp extends StatelessWidget {
  const HorarioEscolarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horario Escolar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const _PhaseOneBootstrapScreen(),
    );
  }
}

class _PhaseOneBootstrapScreen extends ConsumerWidget {
  const _PhaseOneBootstrapScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(scheduleSnapshotProvider);
    final metricsAsync = ref.watch(scheduleMetricsProvider);
    final locationAsync = ref.watch(databaseLocationProvider);
    final storageNotice = ref.watch(databaseStorageNoticeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Organizador de Horario Escolar v2.0')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: snapshotAsync.when(
            loading: () => const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Inicializando base de datos local...'),
              ],
            ),
            error: (err, _) => Text(
              'Error al cargar la base de datos: $err',
              textAlign: TextAlign.center,
            ),
            data: (snapshot) {
              final metrics = metricsAsync.asData?.value;
              final location = locationAsync.asData?.value;
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.storage_rounded, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      snapshot.settings.term,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Materias registradas: ${snapshot.subjects.length}',
                            ),
                            Text(
                              'Borrador activo: ${snapshot.activeDraft?.name ?? "-"}',
                            ),
                            if (metrics != null) ...[
                              Text(
                                'Grupos seleccionados: ${metrics.selectedGroupsCount}',
                              ),
                              Text('Creditos totales: ${metrics.totalCredits}'),
                            ],
                            if (location != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Modo BD: ${location.mode.name}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (storageNotice != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(storageNotice),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
