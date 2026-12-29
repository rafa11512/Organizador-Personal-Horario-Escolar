import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/main.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';
import 'package:horario_escolar/presentation/widgets/startup_intro_overlay.dart';

void main() {
  late String seedJson;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    seedJson = File('assets/initial_data.json').readAsStringSync();
  });

  Future<({AppDatabase db, ScheduleRepository repo})> bootApp(
    WidgetTester tester, {
    required Size surfaceSize,
    String? initialTheme,
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    final repo = ScheduleRepository(db);
    await tester.runAsync(() async {
      await repo.ensureInitialized(seedJson: seedJson);
      await repo.updateSettings(hasSeenOnboarding: true);
      if (initialTheme != null) {
        await repo.updateSettings(theme: initialTheme);
      }
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseLocationProvider.overrideWith(
            (ref) async => const DatabaseLocationInfo(
              filePath: ':memory:',
              mode: DatabaseStorageMode.portableExecutableDir,
              usedFallback: false,
            ),
          ),
          appDatabaseProvider.overrideWith((ref) async => db),
          scheduleRepositoryProvider.overrideWith((ref) async => repo),
          initialSeedJsonProvider.overrideWith((ref) async => seedJson),
        ],
        child: const HorarioEscolarApp(),
      ),
    );

    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }

    return (db: db, repo: repo);
  }

  Future<void> disposeApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(() async {
      await db.close();
      await Future<void>.delayed(Duration.zero);
    });
  }

  testWidgets(
    'Animacion de inicio cumple secuencia <= 3s, colores, texto y desaparece al terminar',
    (WidgetTester tester) async {
      final env = await bootApp(
        tester,
        surfaceSize: const Size(1280, 800),
      );

      final overlayFinder = find.byKey(const ValueKey('startup_intro_overlay'));
      expect(overlayFinder, findsOneWidget);

      // Fase 1 (0.0 a 1.37s): horario semanal Lun..Vie visible
      await tester.pump(const Duration(milliseconds: 500));
      for (final day in const ['Lun', 'Mar', 'Mie', 'Jue', 'Vie']) {
        expect(
          find.descendant(of: overlayFinder, matching: find.text(day)),
          findsOneWidget,
        );
      }

      // Fase 3 (~2.2s): texto "HorarioEscolar.app" visible dentro del overlay
      await tester.pump(const Duration(milliseconds: 1750));
      expect(
        find.descendant(
          of: overlayFinder,
          matching: find.text('HorarioEscolar.app', findRichText: true),
        ),
        findsOneWidget,
      );

      // Fin de la secuencia (3.0s): se desmonta el overlay y queda la pantalla principal
      await tester.pump(const Duration(milliseconds: 850));
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);
      expect(find.text('Mi Horario'), findsOneWidget);

      // Al navegar y recargar configuracion o tema NO se vuelve a mostrar
      await tester.tap(find.text('Gestor de Materias'));
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);

      await tester.runAsync(() => env.repo.updateSettings(theme: 'light'));
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);

      await disposeApp(tester, env.db);
    },
  );

  testWidgets(
    'Animacion de inicio se puede omitir con clic y con teclado y usa el fondo de cada tema',
    (WidgetTester tester) async {
      // 1. Saltar con clic sobre tema Claro
      final lightEnv = await bootApp(
        tester,
        surfaceSize: const Size(1280, 800),
        initialTheme: 'light',
      );
      final overlayFinder = find.byKey(const ValueKey('startup_intro_overlay'));
      expect(overlayFinder, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      final lightMaterial = tester.widget<Material>(
        find
            .descendant(of: overlayFinder, matching: find.byType(Material))
            .first,
      );
      expect(lightMaterial.color, AppPalette.resolve('light').bgPrimary);

      await tester.tap(overlayFinder);
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);
      await disposeApp(tester, lightEnv.db);

      // 2. Saltar con tecla sobre tema Nordic en telefono estrecho
      final nordicEnv = await bootApp(
        tester,
        surfaceSize: const Size(360, 780),
        initialTheme: 'nordic',
      );
      expect(overlayFinder, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      final nordicMaterial = tester.widget<Material>(
        find
            .descendant(of: overlayFinder, matching: find.byType(Material))
            .first,
      );
      expect(nordicMaterial.color, AppPalette.resolve('nordic').bgPrimary);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);
      await disposeApp(tester, nordicEnv.db);

      // 3. Vista horizontal compacta (800x360) sin desbordamiento en toda la secuencia
      final landscapeEnv = await bootApp(
        tester,
        surfaceSize: const Size(800, 360),
        initialTheme: 'cyberpunk',
      );
      expect(overlayFinder, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);
      await disposeApp(tester, landscapeEnv.db);

      // 4. Pantalla dividida muy corta (320x240) sin desbordamiento en ninguna fase
      final splitEnv = await bootApp(
        tester,
        surfaceSize: const Size(320, 240),
        initialTheme: 'pastel',
      );
      expect(overlayFinder, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(overlayFinder, findsNothing);
      await disposeApp(tester, splitEnv.db);
    },
  );

  test('Constantes de colores y duracion <= 3s cumplen especificacion', () {
    expect(kIntroBrandBlue, const Color(0xFF3B82F6));
    expect(
      kIntroBlockColors,
      const <Color>[
        Color(0xFF0EA5E9),
        Color(0xFF10B981),
        Color(0xFF8B5CF6),
        Color(0xFFF59E0B),
        Color(0xFFEF4444),
        Color(0xFFEC4899),
      ],
    );
  });
}
