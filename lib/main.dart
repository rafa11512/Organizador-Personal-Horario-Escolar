import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/data/platform/android_widget_service.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/app_shell.dart';
import 'package:horario_escolar/presentation/widgets/onboarding_guide_overlay.dart';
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
  bool _guideDismissedThisSession = false;
  ScheduleSnapshot? _lastWidgetSnapshot;

  void _dismissIntro() {
    if (!mounted || !_showIntro) return;
    setState(() => _showIntro = false);
  }

  Future<void> _completeGuide(ScheduleSnapshot? snapshot) async {
    if (!mounted) return;
    setState(() => _guideDismissedThisSession = true);
    ref.read(onboardingReplayRequestedProvider.notifier).setOpen(false);
    if (snapshot != null && !snapshot.settings.hasSeenOnboarding) {
      final repo = await ref.read(scheduleRepositoryProvider.future);
      await repo.updateSettings(hasSeenOnboarding: true);
    }
  }

  void _syncAndroidWidgetIfChanged(ScheduleSnapshot? snapshot) {
    if (snapshot == null || identical(snapshot, _lastWidgetSnapshot)) return;
    _lastWidgetSnapshot = snapshot;
    final metrics = ScheduleCalculator.calculateMetrics(snapshot);
    AndroidWidgetService.syncIfAndroid(snapshot, metrics);
  }

  @override
  Widget build(BuildContext context) {
    final snapshotAsync = ref.watch(scheduleSnapshotProvider);
    final metricsAsync = ref.watch(scheduleMetricsProvider);
    final replayGuide = ref.watch(onboardingReplayRequestedProvider);

    ref.listen<AsyncValue<ScheduleSnapshot>>(
      scheduleSnapshotProvider,
      (_, next) => _syncAndroidWidgetIfChanged(next.asData?.value),
    );

    final snapshotData = snapshotAsync.asData?.value;
    _syncAndroidWidgetIfChanged(snapshotData);
    final activeThemeId =
        snapshotData?.settings.theme ?? AppConstants.defaultTheme;
    final needsFirstRunGuide =
        snapshotData != null &&
        !snapshotData.settings.hasSeenOnboarding &&
        !_guideDismissedThisSession;
    final showGuide = !_showIntro && (replayGuide || needsFirstRunGuide);
    final overlayBlocksShell = _showIntro || showGuide;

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
        return AppShell(
          snapshot: snapshot,
          metrics: metrics,
          isIntroActive: overlayBlocksShell,
        );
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
            excluding: overlayBlocksShell,
            child: ExcludeSemantics(
              excluding: overlayBlocksShell,
              child: AbsorbPointer(
                absorbing: overlayBlocksShell,
                child: mainContent,
              ),
            ),
          ),
          if (showGuide)
            Positioned.fill(
              child: OnboardingGuideOverlay(
                onCompleted: () => _completeGuide(snapshotData),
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
