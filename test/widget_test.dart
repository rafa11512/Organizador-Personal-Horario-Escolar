import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/data/database/app_database.dart';
import 'package:horario_escolar/data/database/database_path_resolver.dart';
import 'package:horario_escolar/data/repositories/schedule_repository.dart';
import 'package:horario_escolar/main.dart';
import 'package:horario_escolar/presentation/providers/schedule_providers.dart';

void main() {
  testWidgets('Carga datos desde SQLite en memoria mediante Riverpod', (
    WidgetTester tester,
  ) async {
    final seedJson = File('assets/initial_data.json').readAsStringSync();
    final db = AppDatabase.inMemory();
    final repo = ScheduleRepository(db);
    await tester.runAsync(() => repo.ensureInitialized(seedJson: seedJson));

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
        ],
        child: const HorarioEscolarApp(),
      ),
    );

    // Permitir que Riverpod resuelva el FutureProvider y reciba el primer evento del stream.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }

    expect(find.text('Semestre de Ejemplo'), findsOneWidget);
    expect(find.text('Materias registradas: 1'), findsOneWidget);
    expect(find.text('Borrador activo: Opción A'), findsOneWidget);
    expect(find.text('Grupos seleccionados: 1'), findsOneWidget);
    expect(find.text('Creditos totales: 5'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(db.close);
  });
}
