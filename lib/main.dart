import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_shell.dart';
import 'package:horario_escolar/presentation/widgets/startup_intro_overlay.dart';

void main() {
  runApp(const ProviderScope(child: HorarioEscolarApp()));
}

/// Raiz de la aplicacion Organizador de Horario Escolar v2.0.
class HorarioEscolarApp extends ConsumerStatefulWidget {
  const HorarioEscolarApp({super.key});

  @override
  ConsumerState<HorarioEscolarApp> createState() => _HorarioEscolarAppState();
}

class _HorarioEscolarAppState extends ConsumerState<HorarioEscolarApp> {
  bool _showIntro = true;

  void _dismissIntro() {
    if (!mounted || !_showIntro) return;
    setState(() => _showIntro = false);
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(scheduleSnapshotProvider);
    final metricsAsync = ref.watch(scheduleMetricsProvider);

    final activeThemeId =
        snapshotAsync.asData?.value.settings.theme ?? AppConstants.defaultTheme;

    final mainContent = snapshotAsync.when(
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
    );

    return MaterialApp(
      title: 'Horario Escolar',
      debugShowCheckedModeBanner: false,
      theme: buildAppThemeData(activeThemeId),
      themeAnimationDuration: const Duration(milliseconds: 200),
      themeAnimationCurve: Curves.easeOutCubic,
      home: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: _showIntro,
            child: ExcludeSemantics(
              excluding: _showIntro,
              child: AbsorbPointer(
                absorbing: _showIntro,
                child: mainContent,
              ),
            ),
          ),
          if (_showIntro)
            Positioned.fill(
              child: StartupIntroOverlay(onFinished: _dismissIntro),
            ),
        ],
      ),
    );
  }
}
