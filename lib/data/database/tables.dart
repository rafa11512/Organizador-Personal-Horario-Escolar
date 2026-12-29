import 'dart:convert';

import 'package:drift/drift.dart';

/// Convierte listas de cadenas a JSON plano para almacenarlas en columnas SQLite.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(fromDb);
      if (decoded is! List) return const [];
      return decoded.map((e) => e.toString()).toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  @override
  String toSql(List<String> value) {
    return jsonEncode(value);
  }
}

/// Configuracion global de la aplicacion (fila unica con id = 1).
class AppSettingsTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get term => text()();
  TextColumn get theme => text()();
  TextColumn get gridStyle => text()();
  IntColumn get startHour => integer()();
  IntColumn get endHour => integer()();
  TextColumn get activeDays => text().map(const StringListConverter())();
  TextColumn get activeDraftId => text().nullable()();
  RealColumn get scheduleZoom => real().withDefault(const Constant(1.0))();
  IntColumn get fontSize => integer().withDefault(const Constant(14))();
  BoolColumn get hasSeenOnboarding =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Catalogo de materias registradas.
class Subjects extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get colorHex => text()();
  IntColumn get credits => integer()();
  IntColumn get hoursPerWeek => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Grupos disponibles dentro de cada materia.
class SubjectGroups extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId =>
      text().references(Subjects, #id, onDelete: KeyAction.cascade)();
  TextColumn get groupCode => text()();
  TextColumn get classroom => text()();
  TextColumn get professor => text()();
  RealColumn get professorRating => real().withDefault(const Constant(0.0))();
  TextColumn get professorDifficulty =>
      text().withDefault(const Constant(''))();
  TextColumn get tags => text().map(const StringListConverter())();
  TextColumn get review => text().withDefault(const Constant(''))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Bloques horarios de un grupo almacenados como minutos desde medianoche.
class ScheduleSlots extends Table {
  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(SubjectGroups, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Borradores de horario creados por el usuario.
class Drafts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Relacion muchos-a-muchos entre borradores y grupos seleccionados.
class DraftSelections extends Table {
  TextColumn get draftId =>
      text().references(Drafts, #id, onDelete: KeyAction.cascade)();
  TextColumn get groupId =>
      text().references(SubjectGroups, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {draftId, groupId};
}
