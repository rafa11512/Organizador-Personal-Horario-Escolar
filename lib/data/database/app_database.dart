import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:horario_escolar/data/database/tables.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

part 'app_database.g.dart';

/// Base de datos SQLite principal gestionada con Drift.
@DriftDatabase(
  tables: [
    AppSettingsTable,
    Subjects,
    SubjectGroups,
    ScheduleSlots,
    Drafts,
    DraftSelections,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Abre la base de datos en un archivo local usando un isolate en segundo plano.
  factory AppDatabase.fromFile(File dbFile, {String? tempDirectoryPath}) {
    return AppDatabase(
      LazyDatabase(() async {
        if (tempDirectoryPath != null && tempDirectoryPath.isNotEmpty) {
          sql.sqlite3.tempDirectory = tempDirectoryPath;
        }
        return NativeDatabase.createInBackground(
          dbFile,
          isolateSetup: () {
            if (tempDirectoryPath != null && tempDirectoryPath.isNotEmpty) {
              sql.sqlite3.tempDirectory = tempDirectoryPath;
            }
          },
          setup: (db) {
            db.execute('PRAGMA foreign_keys = ON;');
          },
        );
      }),
    );
  }

  /// Abre una base de datos en memoria para pruebas unitarias aisladas.
  factory AppDatabase.inMemory() {
    return AppDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(appSettingsTable, appSettingsTable.scheduleZoom);
          await m.addColumn(appSettingsTable, appSettingsTable.fontSize);
        }
        if (from < 3) {
          await m.addColumn(
            appSettingsTable,
            appSettingsTable.hasSeenOnboarding,
          );
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON;');
      },
    );
  }
}
