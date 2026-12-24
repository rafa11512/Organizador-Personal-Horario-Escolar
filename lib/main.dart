import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_shell.dart';

void main() {
  runApp(const ProviderScope(child: HorarioEscolarApp()));
}

/// Raiz de la aplicacion Organizador de Horario Escolar v2.0.
class HorarioEscolarApp extends ConsumerWidget {
  const HorarioEscolarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(scheduleSnapshotProvider);
    final metricsAsync = ref.watch(scheduleMetricsProvider);

    final activeThemeId =
        snapshotAsync.asData?.value.settings.theme ?? AppConstants.defaultTheme;

    return MaterialApp(
      title: 'Horario Escolar',
      debugShowCheckedModeBanner: false,
      theme: buildAppThemeData(activeThemeId),
      themeAnimationDuration: const Duration(milliseconds: 200),
      themeAnimationCurve: Curves.easeOutCubic,
      home: snapshotAsync.when(
        loading: () => const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Inicializando base de datos local...'),
              ],
            ),
          ),
        ),
        error: (err, _) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Error al cargar la base de datos: $err',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        data: (snapshot) {
          final metrics = metricsAsync.asData?.value;
          if (metrics == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return AppShell(snapshot: snapshot, metrics: metrics);
        },
      ),
    );
  }
}
