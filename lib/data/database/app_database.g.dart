// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
    'term',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridStyleMeta = const VerificationMeta(
    'gridStyle',
  );
  @override
  late final GeneratedColumn<String> gridStyle = GeneratedColumn<String>(
    'grid_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startHourMeta = const VerificationMeta(
    'startHour',
  );
  @override
  late final GeneratedColumn<int> startHour = GeneratedColumn<int>(
    'start_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endHourMeta = const VerificationMeta(
    'endHour',
  );
  @override
  late final GeneratedColumn<int> endHour = GeneratedColumn<int>(
    'end_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> activeDays =
      GeneratedColumn<String>(
        'active_days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>(
        $AppSettingsTableTable.$converteractiveDays,
      );
  static const VerificationMeta _activeDraftIdMeta = const VerificationMeta(
    'activeDraftId',
  );
  @override
  late final GeneratedColumn<String> activeDraftId = GeneratedColumn<String>(
    'active_draft_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduleZoomMeta = const VerificationMeta(
    'scheduleZoom',
  );
  @override
  late final GeneratedColumn<double> scheduleZoom = GeneratedColumn<double>(
    'schedule_zoom',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _fontSizeMeta = const VerificationMeta(
    'fontSize',
  );
  @override
  late final GeneratedColumn<int> fontSize = GeneratedColumn<int>(
    'font_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(14),
  );
  static const VerificationMeta _hasSeenOnboardingMeta = const VerificationMeta(
    'hasSeenOnboarding',
  );
  @override
  late final GeneratedColumn<bool> hasSeenOnboarding = GeneratedColumn<bool>(
    'has_seen_onboarding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_seen_onboarding" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    term,
    theme,
    gridStyle,
    startHour,
    endHour,
    activeDays,
    activeDraftId,
    scheduleZoom,
    fontSize,
    hasSeenOnboarding,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('term')) {
      context.handle(
        _termMeta,
        term.isAcceptableOrUnknown(data['term']!, _termMeta),
      );
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeMeta);
    }
    if (data.containsKey('grid_style')) {
      context.handle(
        _gridStyleMeta,
        gridStyle.isAcceptableOrUnknown(data['grid_style']!, _gridStyleMeta),
      );
    } else if (isInserting) {
      context.missing(_gridStyleMeta);
    }
    if (data.containsKey('start_hour')) {
      context.handle(
        _startHourMeta,
        startHour.isAcceptableOrUnknown(data['start_hour']!, _startHourMeta),
      );
    } else if (isInserting) {
      context.missing(_startHourMeta);
    }
    if (data.containsKey('end_hour')) {
      context.handle(
        _endHourMeta,
        endHour.isAcceptableOrUnknown(data['end_hour']!, _endHourMeta),
      );
    } else if (isInserting) {
      context.missing(_endHourMeta);
    }
    if (data.containsKey('active_draft_id')) {
      context.handle(
        _activeDraftIdMeta,
        activeDraftId.isAcceptableOrUnknown(
          data['active_draft_id']!,
          _activeDraftIdMeta,
        ),
      );
    }
    if (data.containsKey('schedule_zoom')) {
      context.handle(
        _scheduleZoomMeta,
        scheduleZoom.isAcceptableOrUnknown(
          data['schedule_zoom']!,
          _scheduleZoomMeta,
        ),
      );
    }
    if (data.containsKey('font_size')) {
      context.handle(
        _fontSizeMeta,
        fontSize.isAcceptableOrUnknown(data['font_size']!, _fontSizeMeta),
      );
    }
    if (data.containsKey('has_seen_onboarding')) {
      context.handle(
        _hasSeenOnboardingMeta,
        hasSeenOnboarding.isAcceptableOrUnknown(
          data['has_seen_onboarding']!,
          _hasSeenOnboardingMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      term: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term'],
      )!,
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      gridStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grid_style'],
      )!,
      startHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_hour'],
      )!,
      endHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_hour'],
      )!,
      activeDays: $AppSettingsTableTable.$converteractiveDays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}active_days'],
        )!,
      ),
      activeDraftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_draft_id'],
      ),
      scheduleZoom: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}schedule_zoom'],
      )!,
      fontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}font_size'],
      )!,
      hasSeenOnboarding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_seen_onboarding'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteractiveDays =
      const StringListConverter();
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final int id;
  final String term;
  final String theme;
  final String gridStyle;
  final int startHour;
  final int endHour;
  final List<String> activeDays;
  final String? activeDraftId;
  final double scheduleZoom;
  final int fontSize;
  final bool hasSeenOnboarding;
  const AppSettingsTableData({
    required this.id,
    required this.term,
    required this.theme,
    required this.gridStyle,
    required this.startHour,
    required this.endHour,
    required this.activeDays,
    this.activeDraftId,
    required this.scheduleZoom,
    required this.fontSize,
    required this.hasSeenOnboarding,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['term'] = Variable<String>(term);
    map['theme'] = Variable<String>(theme);
    map['grid_style'] = Variable<String>(gridStyle);
    map['start_hour'] = Variable<int>(startHour);
    map['end_hour'] = Variable<int>(endHour);
    {
      map['active_days'] = Variable<String>(
        $AppSettingsTableTable.$converteractiveDays.toSql(activeDays),
      );
    }
    if (!nullToAbsent || activeDraftId != null) {
      map['active_draft_id'] = Variable<String>(activeDraftId);
    }
    map['schedule_zoom'] = Variable<double>(scheduleZoom);
    map['font_size'] = Variable<int>(fontSize);
    map['has_seen_onboarding'] = Variable<bool>(hasSeenOnboarding);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      term: Value(term),
      theme: Value(theme),
      gridStyle: Value(gridStyle),
      startHour: Value(startHour),
      endHour: Value(endHour),
      activeDays: Value(activeDays),
      activeDraftId: activeDraftId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeDraftId),
      scheduleZoom: Value(scheduleZoom),
      fontSize: Value(fontSize),
      hasSeenOnboarding: Value(hasSeenOnboarding),
    );
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      term: serializer.fromJson<String>(json['term']),
      theme: serializer.fromJson<String>(json['theme']),
      gridStyle: serializer.fromJson<String>(json['gridStyle']),
      startHour: serializer.fromJson<int>(json['startHour']),
      endHour: serializer.fromJson<int>(json['endHour']),
      activeDays: serializer.fromJson<List<String>>(json['activeDays']),
      activeDraftId: serializer.fromJson<String?>(json['activeDraftId']),
      scheduleZoom: serializer.fromJson<double>(json['scheduleZoom']),
      fontSize: serializer.fromJson<int>(json['fontSize']),
      hasSeenOnboarding: serializer.fromJson<bool>(json['hasSeenOnboarding']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'term': serializer.toJson<String>(term),
      'theme': serializer.toJson<String>(theme),
      'gridStyle': serializer.toJson<String>(gridStyle),
      'startHour': serializer.toJson<int>(startHour),
      'endHour': serializer.toJson<int>(endHour),
      'activeDays': serializer.toJson<List<String>>(activeDays),
      'activeDraftId': serializer.toJson<String?>(activeDraftId),
      'scheduleZoom': serializer.toJson<double>(scheduleZoom),
      'fontSize': serializer.toJson<int>(fontSize),
      'hasSeenOnboarding': serializer.toJson<bool>(hasSeenOnboarding),
    };
  }

  AppSettingsTableData copyWith({
    int? id,
    String? term,
    String? theme,
    String? gridStyle,
    int? startHour,
    int? endHour,
    List<String>? activeDays,
    Value<String?> activeDraftId = const Value.absent(),
    double? scheduleZoom,
    int? fontSize,
    bool? hasSeenOnboarding,
  }) => AppSettingsTableData(
    id: id ?? this.id,
    term: term ?? this.term,
    theme: theme ?? this.theme,
    gridStyle: gridStyle ?? this.gridStyle,
    startHour: startHour ?? this.startHour,
    endHour: endHour ?? this.endHour,
    activeDays: activeDays ?? this.activeDays,
    activeDraftId: activeDraftId.present
        ? activeDraftId.value
        : this.activeDraftId,
    scheduleZoom: scheduleZoom ?? this.scheduleZoom,
    fontSize: fontSize ?? this.fontSize,
    hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
  );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      term: data.term.present ? data.term.value : this.term,
      theme: data.theme.present ? data.theme.value : this.theme,
      gridStyle: data.gridStyle.present ? data.gridStyle.value : this.gridStyle,
      startHour: data.startHour.present ? data.startHour.value : this.startHour,
      endHour: data.endHour.present ? data.endHour.value : this.endHour,
      activeDays: data.activeDays.present
          ? data.activeDays.value
          : this.activeDays,
      activeDraftId: data.activeDraftId.present
          ? data.activeDraftId.value
          : this.activeDraftId,
      scheduleZoom: data.scheduleZoom.present
          ? data.scheduleZoom.value
          : this.scheduleZoom,
      fontSize: data.fontSize.present ? data.fontSize.value : this.fontSize,
      hasSeenOnboarding: data.hasSeenOnboarding.present
          ? data.hasSeenOnboarding.value
          : this.hasSeenOnboarding,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('theme: $theme, ')
          ..write('gridStyle: $gridStyle, ')
          ..write('startHour: $startHour, ')
          ..write('endHour: $endHour, ')
          ..write('activeDays: $activeDays, ')
          ..write('activeDraftId: $activeDraftId, ')
          ..write('scheduleZoom: $scheduleZoom, ')
          ..write('fontSize: $fontSize, ')
          ..write('hasSeenOnboarding: $hasSeenOnboarding')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    term,
    theme,
    gridStyle,
    startHour,
    endHour,
    activeDays,
    activeDraftId,
    scheduleZoom,
    fontSize,
    hasSeenOnboarding,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.term == this.term &&
          other.theme == this.theme &&
          other.gridStyle == this.gridStyle &&
          other.startHour == this.startHour &&
          other.endHour == this.endHour &&
          other.activeDays == this.activeDays &&
          other.activeDraftId == this.activeDraftId &&
          other.scheduleZoom == this.scheduleZoom &&
          other.fontSize == this.fontSize &&
          other.hasSeenOnboarding == this.hasSeenOnboarding);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<String> term;
  final Value<String> theme;
  final Value<String> gridStyle;
  final Value<int> startHour;
  final Value<int> endHour;
  final Value<List<String>> activeDays;
  final Value<String?> activeDraftId;
  final Value<double> scheduleZoom;
  final Value<int> fontSize;
  final Value<bool> hasSeenOnboarding;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.term = const Value.absent(),
    this.theme = const Value.absent(),
    this.gridStyle = const Value.absent(),
    this.startHour = const Value.absent(),
    this.endHour = const Value.absent(),
    this.activeDays = const Value.absent(),
    this.activeDraftId = const Value.absent(),
    this.scheduleZoom = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.hasSeenOnboarding = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required String term,
    required String theme,
    required String gridStyle,
    required int startHour,
    required int endHour,
    required List<String> activeDays,
    this.activeDraftId = const Value.absent(),
    this.scheduleZoom = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.hasSeenOnboarding = const Value.absent(),
  }) : term = Value(term),
       theme = Value(theme),
       gridStyle = Value(gridStyle),
       startHour = Value(startHour),
       endHour = Value(endHour),
       activeDays = Value(activeDays);
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<String>? term,
    Expression<String>? theme,
    Expression<String>? gridStyle,
    Expression<int>? startHour,
    Expression<int>? endHour,
    Expression<String>? activeDays,
    Expression<String>? activeDraftId,
    Expression<double>? scheduleZoom,
    Expression<int>? fontSize,
    Expression<bool>? hasSeenOnboarding,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (term != null) 'term': term,
      if (theme != null) 'theme': theme,
      if (gridStyle != null) 'grid_style': gridStyle,
      if (startHour != null) 'start_hour': startHour,
      if (endHour != null) 'end_hour': endHour,
      if (activeDays != null) 'active_days': activeDays,
      if (activeDraftId != null) 'active_draft_id': activeDraftId,
      if (scheduleZoom != null) 'schedule_zoom': scheduleZoom,
      if (fontSize != null) 'font_size': fontSize,
      if (hasSeenOnboarding != null) 'has_seen_onboarding': hasSeenOnboarding,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? term,
    Value<String>? theme,
    Value<String>? gridStyle,
    Value<int>? startHour,
    Value<int>? endHour,
    Value<List<String>>? activeDays,
    Value<String?>? activeDraftId,
    Value<double>? scheduleZoom,
    Value<int>? fontSize,
    Value<bool>? hasSeenOnboarding,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      term: term ?? this.term,
      theme: theme ?? this.theme,
      gridStyle: gridStyle ?? this.gridStyle,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      activeDays: activeDays ?? this.activeDays,
      activeDraftId: activeDraftId ?? this.activeDraftId,
      scheduleZoom: scheduleZoom ?? this.scheduleZoom,
      fontSize: fontSize ?? this.fontSize,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (gridStyle.present) {
      map['grid_style'] = Variable<String>(gridStyle.value);
    }
    if (startHour.present) {
      map['start_hour'] = Variable<int>(startHour.value);
    }
    if (endHour.present) {
      map['end_hour'] = Variable<int>(endHour.value);
    }
    if (activeDays.present) {
      map['active_days'] = Variable<String>(
        $AppSettingsTableTable.$converteractiveDays.toSql(activeDays.value),
      );
    }
    if (activeDraftId.present) {
      map['active_draft_id'] = Variable<String>(activeDraftId.value);
    }
    if (scheduleZoom.present) {
      map['schedule_zoom'] = Variable<double>(scheduleZoom.value);
    }
    if (fontSize.present) {
      map['font_size'] = Variable<int>(fontSize.value);
    }
    if (hasSeenOnboarding.present) {
      map['has_seen_onboarding'] = Variable<bool>(hasSeenOnboarding.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('term: $term, ')
          ..write('theme: $theme, ')
          ..write('gridStyle: $gridStyle, ')
          ..write('startHour: $startHour, ')
          ..write('endHour: $endHour, ')
          ..write('activeDays: $activeDays, ')
          ..write('activeDraftId: $activeDraftId, ')
          ..write('scheduleZoom: $scheduleZoom, ')
          ..write('fontSize: $fontSize, ')
          ..write('hasSeenOnboarding: $hasSeenOnboarding')
          ..write(')'))
        .toString();
  }
}

class $SubjectsTable extends Subjects with TableInfo<$SubjectsTable, Subject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<int> credits = GeneratedColumn<int>(
    'credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hoursPerWeekMeta = const VerificationMeta(
    'hoursPerWeek',
  );
  @override
  late final GeneratedColumn<int> hoursPerWeek = GeneratedColumn<int>(
    'hours_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    colorHex,
    credits,
    hoursPerWeek,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subjects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    } else if (isInserting) {
      context.missing(_creditsMeta);
    }
    if (data.containsKey('hours_per_week')) {
      context.handle(
        _hoursPerWeekMeta,
        hoursPerWeek.isAcceptableOrUnknown(
          data['hours_per_week']!,
          _hoursPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hoursPerWeekMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credits'],
      )!,
      hoursPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hours_per_week'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SubjectsTable createAlias(String alias) {
    return $SubjectsTable(attachedDatabase, alias);
  }
}

class Subject extends DataClass implements Insertable<Subject> {
  final String id;
  final String code;
  final String name;
  final String colorHex;
  final int credits;
  final int hoursPerWeek;
  final int sortOrder;
  const Subject({
    required this.id,
    required this.code,
    required this.name,
    required this.colorHex,
    required this.credits,
    required this.hoursPerWeek,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<String>(colorHex);
    map['credits'] = Variable<int>(credits);
    map['hours_per_week'] = Variable<int>(hoursPerWeek);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SubjectsCompanion toCompanion(bool nullToAbsent) {
    return SubjectsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      colorHex: Value(colorHex),
      credits: Value(credits),
      hoursPerWeek: Value(hoursPerWeek),
      sortOrder: Value(sortOrder),
    );
  }

  factory Subject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subject(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      credits: serializer.fromJson<int>(json['credits']),
      hoursPerWeek: serializer.fromJson<int>(json['hoursPerWeek']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<String>(colorHex),
      'credits': serializer.toJson<int>(credits),
      'hoursPerWeek': serializer.toJson<int>(hoursPerWeek),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Subject copyWith({
    String? id,
    String? code,
    String? name,
    String? colorHex,
    int? credits,
    int? hoursPerWeek,
    int? sortOrder,
  }) => Subject(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    credits: credits ?? this.credits,
    hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Subject copyWithCompanion(SubjectsCompanion data) {
    return Subject(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      credits: data.credits.present ? data.credits.value : this.credits,
      hoursPerWeek: data.hoursPerWeek.present
          ? data.hoursPerWeek.value
          : this.hoursPerWeek,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subject(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('credits: $credits, ')
          ..write('hoursPerWeek: $hoursPerWeek, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, colorHex, credits, hoursPerWeek, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subject &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.credits == this.credits &&
          other.hoursPerWeek == this.hoursPerWeek &&
          other.sortOrder == this.sortOrder);
}

class SubjectsCompanion extends UpdateCompanion<Subject> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> colorHex;
  final Value<int> credits;
  final Value<int> hoursPerWeek;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SubjectsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.credits = const Value.absent(),
    this.hoursPerWeek = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubjectsCompanion.insert({
    required String id,
    required String code,
    required String name,
    required String colorHex,
    required int credits,
    required int hoursPerWeek,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       colorHex = Value(colorHex),
       credits = Value(credits),
       hoursPerWeek = Value(hoursPerWeek);
  static Insertable<Subject> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? colorHex,
    Expression<int>? credits,
    Expression<int>? hoursPerWeek,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (credits != null) 'credits': credits,
      if (hoursPerWeek != null) 'hours_per_week': hoursPerWeek,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? colorHex,
    Value<int>? credits,
    Value<int>? hoursPerWeek,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SubjectsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      credits: credits ?? this.credits,
      hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (credits.present) {
      map['credits'] = Variable<int>(credits.value);
    }
    if (hoursPerWeek.present) {
      map['hours_per_week'] = Variable<int>(hoursPerWeek.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubjectsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('credits: $credits, ')
          ..write('hoursPerWeek: $hoursPerWeek, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubjectGroupsTable extends SubjectGroups
    with TableInfo<$SubjectGroupsTable, SubjectGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubjectGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subjects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groupCodeMeta = const VerificationMeta(
    'groupCode',
  );
  @override
  late final GeneratedColumn<String> groupCode = GeneratedColumn<String>(
    'group_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classroomMeta = const VerificationMeta(
    'classroom',
  );
  @override
  late final GeneratedColumn<String> classroom = GeneratedColumn<String>(
    'classroom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _professorMeta = const VerificationMeta(
    'professor',
  );
  @override
  late final GeneratedColumn<String> professor = GeneratedColumn<String>(
    'professor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _professorRatingMeta = const VerificationMeta(
    'professorRating',
  );
  @override
  late final GeneratedColumn<double> professorRating = GeneratedColumn<double>(
    'professor_rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _professorDifficultyMeta =
      const VerificationMeta('professorDifficulty');
  @override
  late final GeneratedColumn<String> professorDifficulty =
      GeneratedColumn<String>(
        'professor_difficulty',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($SubjectGroupsTable.$convertertags);
  static const VerificationMeta _reviewMeta = const VerificationMeta('review');
  @override
  late final GeneratedColumn<String> review = GeneratedColumn<String>(
    'review',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectId,
    groupCode,
    classroom,
    professor,
    professorRating,
    professorDifficulty,
    tags,
    review,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subject_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubjectGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('group_code')) {
      context.handle(
        _groupCodeMeta,
        groupCode.isAcceptableOrUnknown(data['group_code']!, _groupCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_groupCodeMeta);
    }
    if (data.containsKey('classroom')) {
      context.handle(
        _classroomMeta,
        classroom.isAcceptableOrUnknown(data['classroom']!, _classroomMeta),
      );
    } else if (isInserting) {
      context.missing(_classroomMeta);
    }
    if (data.containsKey('professor')) {
      context.handle(
        _professorMeta,
        professor.isAcceptableOrUnknown(data['professor']!, _professorMeta),
      );
    } else if (isInserting) {
      context.missing(_professorMeta);
    }
    if (data.containsKey('professor_rating')) {
      context.handle(
        _professorRatingMeta,
        professorRating.isAcceptableOrUnknown(
          data['professor_rating']!,
          _professorRatingMeta,
        ),
      );
    }
    if (data.containsKey('professor_difficulty')) {
      context.handle(
        _professorDifficultyMeta,
        professorDifficulty.isAcceptableOrUnknown(
          data['professor_difficulty']!,
          _professorDifficultyMeta,
        ),
      );
    }
    if (data.containsKey('review')) {
      context.handle(
        _reviewMeta,
        review.isAcceptableOrUnknown(data['review']!, _reviewMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubjectGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubjectGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      groupCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_code'],
      )!,
      classroom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classroom'],
      )!,
      professor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}professor'],
      )!,
      professorRating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}professor_rating'],
      )!,
      professorDifficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}professor_difficulty'],
      )!,
      tags: $SubjectGroupsTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
      review: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SubjectGroupsTable createAlias(String alias) {
    return $SubjectGroupsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertertags =
      const StringListConverter();
}

class SubjectGroup extends DataClass implements Insertable<SubjectGroup> {
  final String id;
  final String subjectId;
  final String groupCode;
  final String classroom;
  final String professor;
  final double professorRating;
  final String professorDifficulty;
  final List<String> tags;
  final String review;
  final int sortOrder;
  const SubjectGroup({
    required this.id,
    required this.subjectId,
    required this.groupCode,
    required this.classroom,
    required this.professor,
    required this.professorRating,
    required this.professorDifficulty,
    required this.tags,
    required this.review,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_id'] = Variable<String>(subjectId);
    map['group_code'] = Variable<String>(groupCode);
    map['classroom'] = Variable<String>(classroom);
    map['professor'] = Variable<String>(professor);
    map['professor_rating'] = Variable<double>(professorRating);
    map['professor_difficulty'] = Variable<String>(professorDifficulty);
    {
      map['tags'] = Variable<String>(
        $SubjectGroupsTable.$convertertags.toSql(tags),
      );
    }
    map['review'] = Variable<String>(review);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SubjectGroupsCompanion toCompanion(bool nullToAbsent) {
    return SubjectGroupsCompanion(
      id: Value(id),
      subjectId: Value(subjectId),
      groupCode: Value(groupCode),
      classroom: Value(classroom),
      professor: Value(professor),
      professorRating: Value(professorRating),
      professorDifficulty: Value(professorDifficulty),
      tags: Value(tags),
      review: Value(review),
      sortOrder: Value(sortOrder),
    );
  }

  factory SubjectGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubjectGroup(
      id: serializer.fromJson<String>(json['id']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      groupCode: serializer.fromJson<String>(json['groupCode']),
      classroom: serializer.fromJson<String>(json['classroom']),
      professor: serializer.fromJson<String>(json['professor']),
      professorRating: serializer.fromJson<double>(json['professorRating']),
      professorDifficulty: serializer.fromJson<String>(
        json['professorDifficulty'],
      ),
      tags: serializer.fromJson<List<String>>(json['tags']),
      review: serializer.fromJson<String>(json['review']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectId': serializer.toJson<String>(subjectId),
      'groupCode': serializer.toJson<String>(groupCode),
      'classroom': serializer.toJson<String>(classroom),
      'professor': serializer.toJson<String>(professor),
      'professorRating': serializer.toJson<double>(professorRating),
      'professorDifficulty': serializer.toJson<String>(professorDifficulty),
      'tags': serializer.toJson<List<String>>(tags),
      'review': serializer.toJson<String>(review),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SubjectGroup copyWith({
    String? id,
    String? subjectId,
    String? groupCode,
    String? classroom,
    String? professor,
    double? professorRating,
    String? professorDifficulty,
    List<String>? tags,
    String? review,
    int? sortOrder,
  }) => SubjectGroup(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    groupCode: groupCode ?? this.groupCode,
    classroom: classroom ?? this.classroom,
    professor: professor ?? this.professor,
    professorRating: professorRating ?? this.professorRating,
    professorDifficulty: professorDifficulty ?? this.professorDifficulty,
    tags: tags ?? this.tags,
    review: review ?? this.review,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SubjectGroup copyWithCompanion(SubjectGroupsCompanion data) {
    return SubjectGroup(
      id: data.id.present ? data.id.value : this.id,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      groupCode: data.groupCode.present ? data.groupCode.value : this.groupCode,
      classroom: data.classroom.present ? data.classroom.value : this.classroom,
      professor: data.professor.present ? data.professor.value : this.professor,
      professorRating: data.professorRating.present
          ? data.professorRating.value
          : this.professorRating,
      professorDifficulty: data.professorDifficulty.present
          ? data.professorDifficulty.value
          : this.professorDifficulty,
      tags: data.tags.present ? data.tags.value : this.tags,
      review: data.review.present ? data.review.value : this.review,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubjectGroup(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('groupCode: $groupCode, ')
          ..write('classroom: $classroom, ')
          ..write('professor: $professor, ')
          ..write('professorRating: $professorRating, ')
          ..write('professorDifficulty: $professorDifficulty, ')
          ..write('tags: $tags, ')
          ..write('review: $review, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectId,
    groupCode,
    classroom,
    professor,
    professorRating,
    professorDifficulty,
    tags,
    review,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubjectGroup &&
          other.id == this.id &&
          other.subjectId == this.subjectId &&
          other.groupCode == this.groupCode &&
          other.classroom == this.classroom &&
          other.professor == this.professor &&
          other.professorRating == this.professorRating &&
          other.professorDifficulty == this.professorDifficulty &&
          other.tags == this.tags &&
          other.review == this.review &&
          other.sortOrder == this.sortOrder);
}

class SubjectGroupsCompanion extends UpdateCompanion<SubjectGroup> {
  final Value<String> id;
  final Value<String> subjectId;
  final Value<String> groupCode;
  final Value<String> classroom;
  final Value<String> professor;
  final Value<double> professorRating;
  final Value<String> professorDifficulty;
  final Value<List<String>> tags;
  final Value<String> review;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const SubjectGroupsCompanion({
    this.id = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.groupCode = const Value.absent(),
    this.classroom = const Value.absent(),
    this.professor = const Value.absent(),
    this.professorRating = const Value.absent(),
    this.professorDifficulty = const Value.absent(),
    this.tags = const Value.absent(),
    this.review = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubjectGroupsCompanion.insert({
    required String id,
    required String subjectId,
    required String groupCode,
    required String classroom,
    required String professor,
    this.professorRating = const Value.absent(),
    this.professorDifficulty = const Value.absent(),
    required List<String> tags,
    this.review = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectId = Value(subjectId),
       groupCode = Value(groupCode),
       classroom = Value(classroom),
       professor = Value(professor),
       tags = Value(tags);
  static Insertable<SubjectGroup> custom({
    Expression<String>? id,
    Expression<String>? subjectId,
    Expression<String>? groupCode,
    Expression<String>? classroom,
    Expression<String>? professor,
    Expression<double>? professorRating,
    Expression<String>? professorDifficulty,
    Expression<String>? tags,
    Expression<String>? review,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectId != null) 'subject_id': subjectId,
      if (groupCode != null) 'group_code': groupCode,
      if (classroom != null) 'classroom': classroom,
      if (professor != null) 'professor': professor,
      if (professorRating != null) 'professor_rating': professorRating,
      if (professorDifficulty != null)
        'professor_difficulty': professorDifficulty,
      if (tags != null) 'tags': tags,
      if (review != null) 'review': review,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubjectGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectId,
    Value<String>? groupCode,
    Value<String>? classroom,
    Value<String>? professor,
    Value<double>? professorRating,
    Value<String>? professorDifficulty,
    Value<List<String>>? tags,
    Value<String>? review,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return SubjectGroupsCompanion(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      groupCode: groupCode ?? this.groupCode,
      classroom: classroom ?? this.classroom,
      professor: professor ?? this.professor,
      professorRating: professorRating ?? this.professorRating,
      professorDifficulty: professorDifficulty ?? this.professorDifficulty,
      tags: tags ?? this.tags,
      review: review ?? this.review,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (groupCode.present) {
      map['group_code'] = Variable<String>(groupCode.value);
    }
    if (classroom.present) {
      map['classroom'] = Variable<String>(classroom.value);
    }
    if (professor.present) {
      map['professor'] = Variable<String>(professor.value);
    }
    if (professorRating.present) {
      map['professor_rating'] = Variable<double>(professorRating.value);
    }
    if (professorDifficulty.present) {
      map['professor_difficulty'] = Variable<String>(professorDifficulty.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $SubjectGroupsTable.$convertertags.toSql(tags.value),
      );
    }
    if (review.present) {
      map['review'] = Variable<String>(review.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubjectGroupsCompanion(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('groupCode: $groupCode, ')
          ..write('classroom: $classroom, ')
          ..write('professor: $professor, ')
          ..write('professorRating: $professorRating, ')
          ..write('professorDifficulty: $professorDifficulty, ')
          ..write('tags: $tags, ')
          ..write('review: $review, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleSlotsTable extends ScheduleSlots
    with TableInfo<$ScheduleSlotsTable, ScheduleSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subject_groups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinutesMeta = const VerificationMeta(
    'startMinutes',
  );
  @override
  late final GeneratedColumn<int> startMinutes = GeneratedColumn<int>(
    'start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinutesMeta = const VerificationMeta(
    'endMinutes',
  );
  @override
  late final GeneratedColumn<int> endMinutes = GeneratedColumn<int>(
    'end_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    day,
    startMinutes,
    endMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('start_minutes')) {
      context.handle(
        _startMinutesMeta,
        startMinutes.isAcceptableOrUnknown(
          data['start_minutes']!,
          _startMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinutesMeta);
    }
    if (data.containsKey('end_minutes')) {
      context.handle(
        _endMinutesMeta,
        endMinutes.isAcceptableOrUnknown(data['end_minutes']!, _endMinutesMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      startMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minutes'],
      )!,
      endMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minutes'],
      )!,
    );
  }

  @override
  $ScheduleSlotsTable createAlias(String alias) {
    return $ScheduleSlotsTable(attachedDatabase, alias);
  }
}

class ScheduleSlot extends DataClass implements Insertable<ScheduleSlot> {
  final String id;
  final String groupId;
  final String day;
  final int startMinutes;
  final int endMinutes;
  const ScheduleSlot({
    required this.id,
    required this.groupId,
    required this.day,
    required this.startMinutes,
    required this.endMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['day'] = Variable<String>(day);
    map['start_minutes'] = Variable<int>(startMinutes);
    map['end_minutes'] = Variable<int>(endMinutes);
    return map;
  }

  ScheduleSlotsCompanion toCompanion(bool nullToAbsent) {
    return ScheduleSlotsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      day: Value(day),
      startMinutes: Value(startMinutes),
      endMinutes: Value(endMinutes),
    );
  }

  factory ScheduleSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleSlot(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      day: serializer.fromJson<String>(json['day']),
      startMinutes: serializer.fromJson<int>(json['startMinutes']),
      endMinutes: serializer.fromJson<int>(json['endMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'day': serializer.toJson<String>(day),
      'startMinutes': serializer.toJson<int>(startMinutes),
      'endMinutes': serializer.toJson<int>(endMinutes),
    };
  }

  ScheduleSlot copyWith({
    String? id,
    String? groupId,
    String? day,
    int? startMinutes,
    int? endMinutes,
  }) => ScheduleSlot(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    day: day ?? this.day,
    startMinutes: startMinutes ?? this.startMinutes,
    endMinutes: endMinutes ?? this.endMinutes,
  );
  ScheduleSlot copyWithCompanion(ScheduleSlotsCompanion data) {
    return ScheduleSlot(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      day: data.day.present ? data.day.value : this.day,
      startMinutes: data.startMinutes.present
          ? data.startMinutes.value
          : this.startMinutes,
      endMinutes: data.endMinutes.present
          ? data.endMinutes.value
          : this.endMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleSlot(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('day: $day, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('endMinutes: $endMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, day, startMinutes, endMinutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleSlot &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.day == this.day &&
          other.startMinutes == this.startMinutes &&
          other.endMinutes == this.endMinutes);
}

class ScheduleSlotsCompanion extends UpdateCompanion<ScheduleSlot> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> day;
  final Value<int> startMinutes;
  final Value<int> endMinutes;
  final Value<int> rowid;
  const ScheduleSlotsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.day = const Value.absent(),
    this.startMinutes = const Value.absent(),
    this.endMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleSlotsCompanion.insert({
    required String id,
    required String groupId,
    required String day,
    required int startMinutes,
    required int endMinutes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       day = Value(day),
       startMinutes = Value(startMinutes),
       endMinutes = Value(endMinutes);
  static Insertable<ScheduleSlot> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? day,
    Expression<int>? startMinutes,
    Expression<int>? endMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (day != null) 'day': day,
      if (startMinutes != null) 'start_minutes': startMinutes,
      if (endMinutes != null) 'end_minutes': endMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleSlotsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? day,
    Value<int>? startMinutes,
    Value<int>? endMinutes,
    Value<int>? rowid,
  }) {
    return ScheduleSlotsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      day: day ?? this.day,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (startMinutes.present) {
      map['start_minutes'] = Variable<int>(startMinutes.value);
    }
    if (endMinutes.present) {
      map['end_minutes'] = Variable<int>(endMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleSlotsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('day: $day, ')
          ..write('startMinutes: $startMinutes, ')
          ..write('endMinutes: $endMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, Draft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Draft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Draft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Draft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class Draft extends DataClass implements Insertable<Draft> {
  final String id;
  final String name;
  final int sortOrder;
  const Draft({required this.id, required this.name, required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory Draft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Draft(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Draft copyWith({String? id, String? name, int? sortOrder}) => Draft(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Draft copyWithCompanion(DraftsCompanion data) {
    return Draft(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Draft(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Draft &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class DraftsCompanion extends UpdateCompanion<Draft> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const DraftsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String id,
    required String name,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Draft> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftSelectionsTable extends DraftSelections
    with TableInfo<$DraftSelectionsTable, DraftSelection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftSelectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _draftIdMeta = const VerificationMeta(
    'draftId',
  );
  @override
  late final GeneratedColumn<String> draftId = GeneratedColumn<String>(
    'draft_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES drafts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subject_groups (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [draftId, groupId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_selections';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftSelection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('draft_id')) {
      context.handle(
        _draftIdMeta,
        draftId.isAcceptableOrUnknown(data['draft_id']!, _draftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_draftIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {draftId, groupId};
  @override
  DraftSelection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftSelection(
      draftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
    );
  }

  @override
  $DraftSelectionsTable createAlias(String alias) {
    return $DraftSelectionsTable(attachedDatabase, alias);
  }
}

class DraftSelection extends DataClass implements Insertable<DraftSelection> {
  final String draftId;
  final String groupId;
  const DraftSelection({required this.draftId, required this.groupId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['draft_id'] = Variable<String>(draftId);
    map['group_id'] = Variable<String>(groupId);
    return map;
  }

  DraftSelectionsCompanion toCompanion(bool nullToAbsent) {
    return DraftSelectionsCompanion(
      draftId: Value(draftId),
      groupId: Value(groupId),
    );
  }

  factory DraftSelection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftSelection(
      draftId: serializer.fromJson<String>(json['draftId']),
      groupId: serializer.fromJson<String>(json['groupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'draftId': serializer.toJson<String>(draftId),
      'groupId': serializer.toJson<String>(groupId),
    };
  }

  DraftSelection copyWith({String? draftId, String? groupId}) => DraftSelection(
    draftId: draftId ?? this.draftId,
    groupId: groupId ?? this.groupId,
  );
  DraftSelection copyWithCompanion(DraftSelectionsCompanion data) {
    return DraftSelection(
      draftId: data.draftId.present ? data.draftId.value : this.draftId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftSelection(')
          ..write('draftId: $draftId, ')
          ..write('groupId: $groupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(draftId, groupId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftSelection &&
          other.draftId == this.draftId &&
          other.groupId == this.groupId);
}

class DraftSelectionsCompanion extends UpdateCompanion<DraftSelection> {
  final Value<String> draftId;
  final Value<String> groupId;
  final Value<int> rowid;
  const DraftSelectionsCompanion({
    this.draftId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftSelectionsCompanion.insert({
    required String draftId,
    required String groupId,
    this.rowid = const Value.absent(),
  }) : draftId = Value(draftId),
       groupId = Value(groupId);
  static Insertable<DraftSelection> custom({
    Expression<String>? draftId,
    Expression<String>? groupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (draftId != null) 'draft_id': draftId,
      if (groupId != null) 'group_id': groupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftSelectionsCompanion copyWith({
    Value<String>? draftId,
    Value<String>? groupId,
    Value<int>? rowid,
  }) {
    return DraftSelectionsCompanion(
      draftId: draftId ?? this.draftId,
      groupId: groupId ?? this.groupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (draftId.present) {
      map['draft_id'] = Variable<String>(draftId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftSelectionsCompanion(')
          ..write('draftId: $draftId, ')
          ..write('groupId: $groupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $SubjectsTable subjects = $SubjectsTable(this);
  late final $SubjectGroupsTable subjectGroups = $SubjectGroupsTable(this);
  late final $ScheduleSlotsTable scheduleSlots = $ScheduleSlotsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $DraftSelectionsTable draftSelections = $DraftSelectionsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettingsTable,
    subjects,
    subjectGroups,
    scheduleSlots,
    drafts,
    draftSelections,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subjects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('subject_groups', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subject_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('schedule_slots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'drafts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('draft_selections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subject_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('draft_selections', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      required String term,
      required String theme,
      required String gridStyle,
      required int startHour,
      required int endHour,
      required List<String> activeDays,
      Value<String?> activeDraftId,
      Value<double> scheduleZoom,
      Value<int> fontSize,
      Value<bool> hasSeenOnboarding,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> term,
      Value<String> theme,
      Value<String> gridStyle,
      Value<int> startHour,
      Value<int> endHour,
      Value<List<String>> activeDays,
      Value<String?> activeDraftId,
      Value<double> scheduleZoom,
      Value<int> fontSize,
      Value<bool> hasSeenOnboarding,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gridStyle => $composableBuilder(
    column: $table.gridStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startHour => $composableBuilder(
    column: $table.startHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endHour => $composableBuilder(
    column: $table.endHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get activeDays => $composableBuilder(
    column: $table.activeDays,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get activeDraftId => $composableBuilder(
    column: $table.activeDraftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scheduleZoom => $composableBuilder(
    column: $table.scheduleZoom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get term => $composableBuilder(
    column: $table.term,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gridStyle => $composableBuilder(
    column: $table.gridStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startHour => $composableBuilder(
    column: $table.startHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endHour => $composableBuilder(
    column: $table.endHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeDays => $composableBuilder(
    column: $table.activeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeDraftId => $composableBuilder(
    column: $table.activeDraftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scheduleZoom => $composableBuilder(
    column: $table.scheduleZoom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get gridStyle =>
      $composableBuilder(column: $table.gridStyle, builder: (column) => column);

  GeneratedColumn<int> get startHour =>
      $composableBuilder(column: $table.startHour, builder: (column) => column);

  GeneratedColumn<int> get endHour =>
      $composableBuilder(column: $table.endHour, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get activeDays =>
      $composableBuilder(
        column: $table.activeDays,
        builder: (column) => column,
      );

  GeneratedColumn<String> get activeDraftId => $composableBuilder(
    column: $table.activeDraftId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scheduleZoom => $composableBuilder(
    column: $table.scheduleZoom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fontSize =>
      $composableBuilder(column: $table.fontSize, builder: (column) => column);

  GeneratedColumn<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> term = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<String> gridStyle = const Value.absent(),
                Value<int> startHour = const Value.absent(),
                Value<int> endHour = const Value.absent(),
                Value<List<String>> activeDays = const Value.absent(),
                Value<String?> activeDraftId = const Value.absent(),
                Value<double> scheduleZoom = const Value.absent(),
                Value<int> fontSize = const Value.absent(),
                Value<bool> hasSeenOnboarding = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                term: term,
                theme: theme,
                gridStyle: gridStyle,
                startHour: startHour,
                endHour: endHour,
                activeDays: activeDays,
                activeDraftId: activeDraftId,
                scheduleZoom: scheduleZoom,
                fontSize: fontSize,
                hasSeenOnboarding: hasSeenOnboarding,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String term,
                required String theme,
                required String gridStyle,
                required int startHour,
                required int endHour,
                required List<String> activeDays,
                Value<String?> activeDraftId = const Value.absent(),
                Value<double> scheduleZoom = const Value.absent(),
                Value<int> fontSize = const Value.absent(),
                Value<bool> hasSeenOnboarding = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                term: term,
                theme: theme,
                gridStyle: gridStyle,
                startHour: startHour,
                endHour: endHour,
                activeDays: activeDays,
                activeDraftId: activeDraftId,
                scheduleZoom: scheduleZoom,
                fontSize: fontSize,
                hasSeenOnboarding: hasSeenOnboarding,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$SubjectsTableCreateCompanionBuilder =
    SubjectsCompanion Function({
      required String id,
      required String code,
      required String name,
      required String colorHex,
      required int credits,
      required int hoursPerWeek,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SubjectsTableUpdateCompanionBuilder =
    SubjectsCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<String> colorHex,
      Value<int> credits,
      Value<int> hoursPerWeek,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SubjectsTableReferences
    extends BaseReferences<_$AppDatabase, $SubjectsTable, Subject> {
  $$SubjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SubjectGroupsTable, List<SubjectGroup>>
  _subjectGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subjectGroups,
    aliasName: 'subjects__id__subject_groups__subject_id',
  );

  $$SubjectGroupsTableProcessedTableManager get subjectGroupsRefs {
    final manager = $$SubjectGroupsTableTableManager(
      $_db,
      $_db.subjectGroups,
    ).filter((f) => f.subjectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subjectGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubjectsTableFilterComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hoursPerWeek => $composableBuilder(
    column: $table.hoursPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> subjectGroupsRefs(
    Expression<bool> Function($$SubjectGroupsTableFilterComposer f) f,
  ) {
    final $$SubjectGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableFilterComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hoursPerWeek => $composableBuilder(
    column: $table.hoursPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<int> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<int> get hoursPerWeek => $composableBuilder(
    column: $table.hoursPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> subjectGroupsRefs<T extends Object>(
    Expression<T> Function($$SubjectGroupsTableAnnotationComposer a) f,
  ) {
    final $$SubjectGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubjectsTable,
          Subject,
          $$SubjectsTableFilterComposer,
          $$SubjectsTableOrderingComposer,
          $$SubjectsTableAnnotationComposer,
          $$SubjectsTableCreateCompanionBuilder,
          $$SubjectsTableUpdateCompanionBuilder,
          (Subject, $$SubjectsTableReferences),
          Subject,
          PrefetchHooks Function({bool subjectGroupsRefs})
        > {
  $$SubjectsTableTableManager(_$AppDatabase db, $SubjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<int> credits = const Value.absent(),
                Value<int> hoursPerWeek = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion(
                id: id,
                code: code,
                name: name,
                colorHex: colorHex,
                credits: credits,
                hoursPerWeek: hoursPerWeek,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                required String colorHex,
                required int credits,
                required int hoursPerWeek,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion.insert(
                id: id,
                code: code,
                name: name,
                colorHex: colorHex,
                credits: credits,
                hoursPerWeek: hoursPerWeek,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubjectsTable, Subject>(table),
                  $$SubjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({subjectGroupsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (subjectGroupsRefs) db.subjectGroups,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (subjectGroupsRefs)
                    await $_getPrefetchedDataByColumns<
                      Subject,
                      $SubjectsTable,
                      SubjectGroup,
                      $SubjectGroupsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SubjectsTableReferences
                          ._subjectGroupsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SubjectsTableReferences(
                        db,
                        table,
                        p0,
                      ).subjectGroupsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'subject_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SubjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubjectsTable,
      Subject,
      $$SubjectsTableFilterComposer,
      $$SubjectsTableOrderingComposer,
      $$SubjectsTableAnnotationComposer,
      $$SubjectsTableCreateCompanionBuilder,
      $$SubjectsTableUpdateCompanionBuilder,
      (Subject, $$SubjectsTableReferences),
      Subject,
      PrefetchHooks Function({bool subjectGroupsRefs})
    >;
typedef $$SubjectGroupsTableCreateCompanionBuilder =
    SubjectGroupsCompanion Function({
      required String id,
      required String subjectId,
      required String groupCode,
      required String classroom,
      required String professor,
      Value<double> professorRating,
      Value<String> professorDifficulty,
      required List<String> tags,
      Value<String> review,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$SubjectGroupsTableUpdateCompanionBuilder =
    SubjectGroupsCompanion Function({
      Value<String> id,
      Value<String> subjectId,
      Value<String> groupCode,
      Value<String> classroom,
      Value<String> professor,
      Value<double> professorRating,
      Value<String> professorDifficulty,
      Value<List<String>> tags,
      Value<String> review,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$SubjectGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $SubjectGroupsTable, SubjectGroup> {
  $$SubjectGroupsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SubjectsTable _subjectIdTable(_$AppDatabase db) =>
      db.subjects.createAlias('subject_groups__subject_id__subjects__id');

  $$SubjectsTableProcessedTableManager get subjectId {
    final $_column = $_itemColumn<String>('subject_id')!;

    final manager = $$SubjectsTableTableManager(
      $_db,
      $_db.subjects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subjectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ScheduleSlotsTable, List<ScheduleSlot>>
  _scheduleSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.scheduleSlots,
    aliasName: 'subject_groups__id__schedule_slots__group_id',
  );

  $$ScheduleSlotsTableProcessedTableManager get scheduleSlotsRefs {
    final manager = $$ScheduleSlotsTableTableManager(
      $_db,
      $_db.scheduleSlots,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_scheduleSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DraftSelectionsTable, List<DraftSelection>>
  _draftSelectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.draftSelections,
    aliasName: 'subject_groups__id__draft_selections__group_id',
  );

  $$DraftSelectionsTableProcessedTableManager get draftSelectionsRefs {
    final manager = $$DraftSelectionsTableTableManager(
      $_db,
      $_db.draftSelections,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _draftSelectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubjectGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $SubjectGroupsTable> {
  $$SubjectGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classroom => $composableBuilder(
    column: $table.classroom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get professor => $composableBuilder(
    column: $table.professor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get professorRating => $composableBuilder(
    column: $table.professorRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get professorDifficulty => $composableBuilder(
    column: $table.professorDifficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$SubjectsTableFilterComposer get subjectId {
    final $$SubjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableFilterComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> scheduleSlotsRefs(
    Expression<bool> Function($$ScheduleSlotsTableFilterComposer f) f,
  ) {
    final $$ScheduleSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleSlots,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleSlotsTableFilterComposer(
            $db: $db,
            $table: $db.scheduleSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> draftSelectionsRefs(
    Expression<bool> Function($$DraftSelectionsTableFilterComposer f) f,
  ) {
    final $$DraftSelectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftSelections,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftSelectionsTableFilterComposer(
            $db: $db,
            $table: $db.draftSelections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubjectGroupsTable> {
  $$SubjectGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupCode => $composableBuilder(
    column: $table.groupCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classroom => $composableBuilder(
    column: $table.classroom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get professor => $composableBuilder(
    column: $table.professor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get professorRating => $composableBuilder(
    column: $table.professorRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get professorDifficulty => $composableBuilder(
    column: $table.professorDifficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubjectsTableOrderingComposer get subjectId {
    final $$SubjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableOrderingComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubjectGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubjectGroupsTable> {
  $$SubjectGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupCode =>
      $composableBuilder(column: $table.groupCode, builder: (column) => column);

  GeneratedColumn<String> get classroom =>
      $composableBuilder(column: $table.classroom, builder: (column) => column);

  GeneratedColumn<String> get professor =>
      $composableBuilder(column: $table.professor, builder: (column) => column);

  GeneratedColumn<double> get professorRating => $composableBuilder(
    column: $table.professorRating,
    builder: (column) => column,
  );

  GeneratedColumn<String> get professorDifficulty => $composableBuilder(
    column: $table.professorDifficulty,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get review =>
      $composableBuilder(column: $table.review, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$SubjectsTableAnnotationComposer get subjectId {
    final $$SubjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> scheduleSlotsRefs<T extends Object>(
    Expression<T> Function($$ScheduleSlotsTableAnnotationComposer a) f,
  ) {
    final $$ScheduleSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleSlots,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.scheduleSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> draftSelectionsRefs<T extends Object>(
    Expression<T> Function($$DraftSelectionsTableAnnotationComposer a) f,
  ) {
    final $$DraftSelectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftSelections,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftSelectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.draftSelections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubjectGroupsTable,
          SubjectGroup,
          $$SubjectGroupsTableFilterComposer,
          $$SubjectGroupsTableOrderingComposer,
          $$SubjectGroupsTableAnnotationComposer,
          $$SubjectGroupsTableCreateCompanionBuilder,
          $$SubjectGroupsTableUpdateCompanionBuilder,
          (SubjectGroup, $$SubjectGroupsTableReferences),
          SubjectGroup,
          PrefetchHooks Function({
            bool subjectId,
            bool scheduleSlotsRefs,
            bool draftSelectionsRefs,
          })
        > {
  $$SubjectGroupsTableTableManager(_$AppDatabase db, $SubjectGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubjectGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubjectGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubjectGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> groupCode = const Value.absent(),
                Value<String> classroom = const Value.absent(),
                Value<String> professor = const Value.absent(),
                Value<double> professorRating = const Value.absent(),
                Value<String> professorDifficulty = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<String> review = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectGroupsCompanion(
                id: id,
                subjectId: subjectId,
                groupCode: groupCode,
                classroom: classroom,
                professor: professor,
                professorRating: professorRating,
                professorDifficulty: professorDifficulty,
                tags: tags,
                review: review,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectId,
                required String groupCode,
                required String classroom,
                required String professor,
                Value<double> professorRating = const Value.absent(),
                Value<String> professorDifficulty = const Value.absent(),
                required List<String> tags,
                Value<String> review = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectGroupsCompanion.insert(
                id: id,
                subjectId: subjectId,
                groupCode: groupCode,
                classroom: classroom,
                professor: professor,
                professorRating: professorRating,
                professorDifficulty: professorDifficulty,
                tags: tags,
                review: review,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubjectGroupsTable, SubjectGroup>(table),
                  $$SubjectGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                subjectId = false,
                scheduleSlotsRefs = false,
                draftSelectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scheduleSlotsRefs) db.scheduleSlots,
                    if (draftSelectionsRefs) db.draftSelections,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (subjectId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subjectId,
                                    referencedTable:
                                        $$SubjectGroupsTableReferences
                                            ._subjectIdTable(db),
                                    referencedColumn:
                                        $$SubjectGroupsTableReferences
                                            ._subjectIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scheduleSlotsRefs)
                        await $_getPrefetchedDataByColumns<
                          SubjectGroup,
                          $SubjectGroupsTable,
                          ScheduleSlot,
                          $ScheduleSlotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubjectGroupsTableReferences
                              ._scheduleSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubjectGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleSlotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                      if (draftSelectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          SubjectGroup,
                          $SubjectGroupsTable,
                          DraftSelection,
                          $DraftSelectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubjectGroupsTableReferences
                              ._draftSelectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubjectGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).draftSelectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubjectGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubjectGroupsTable,
      SubjectGroup,
      $$SubjectGroupsTableFilterComposer,
      $$SubjectGroupsTableOrderingComposer,
      $$SubjectGroupsTableAnnotationComposer,
      $$SubjectGroupsTableCreateCompanionBuilder,
      $$SubjectGroupsTableUpdateCompanionBuilder,
      (SubjectGroup, $$SubjectGroupsTableReferences),
      SubjectGroup,
      PrefetchHooks Function({
        bool subjectId,
        bool scheduleSlotsRefs,
        bool draftSelectionsRefs,
      })
    >;
typedef $$ScheduleSlotsTableCreateCompanionBuilder =
    ScheduleSlotsCompanion Function({
      required String id,
      required String groupId,
      required String day,
      required int startMinutes,
      required int endMinutes,
      Value<int> rowid,
    });
typedef $$ScheduleSlotsTableUpdateCompanionBuilder =
    ScheduleSlotsCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> day,
      Value<int> startMinutes,
      Value<int> endMinutes,
      Value<int> rowid,
    });

final class $$ScheduleSlotsTableReferences
    extends BaseReferences<_$AppDatabase, $ScheduleSlotsTable, ScheduleSlot> {
  $$ScheduleSlotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SubjectGroupsTable _groupIdTable(_$AppDatabase db) => db.subjectGroups
      .createAlias('schedule_slots__group_id__subject_groups__id');

  $$SubjectGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $$SubjectGroupsTableTableManager(
      $_db,
      $_db.subjectGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleSlotsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleSlotsTable> {
  $$ScheduleSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => ColumnFilters(column),
  );

  $$SubjectGroupsTableFilterComposer get groupId {
    final $$SubjectGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableFilterComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleSlotsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleSlotsTable> {
  $$ScheduleSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubjectGroupsTableOrderingComposer get groupId {
    final $$SubjectGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleSlotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleSlotsTable> {
  $$ScheduleSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get startMinutes => $composableBuilder(
    column: $table.startMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinutes => $composableBuilder(
    column: $table.endMinutes,
    builder: (column) => column,
  );

  $$SubjectGroupsTableAnnotationComposer get groupId {
    final $$SubjectGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleSlotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleSlotsTable,
          ScheduleSlot,
          $$ScheduleSlotsTableFilterComposer,
          $$ScheduleSlotsTableOrderingComposer,
          $$ScheduleSlotsTableAnnotationComposer,
          $$ScheduleSlotsTableCreateCompanionBuilder,
          $$ScheduleSlotsTableUpdateCompanionBuilder,
          (ScheduleSlot, $$ScheduleSlotsTableReferences),
          ScheduleSlot,
          PrefetchHooks Function({bool groupId})
        > {
  $$ScheduleSlotsTableTableManager(_$AppDatabase db, $ScheduleSlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> startMinutes = const Value.absent(),
                Value<int> endMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleSlotsCompanion(
                id: id,
                groupId: groupId,
                day: day,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String day,
                required int startMinutes,
                required int endMinutes,
                Value<int> rowid = const Value.absent(),
              }) => ScheduleSlotsCompanion.insert(
                id: id,
                groupId: groupId,
                day: day,
                startMinutes: startMinutes,
                endMinutes: endMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleSlotsTable, ScheduleSlot>(table),
                  $$ScheduleSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.groupId,
                                referencedTable: $$ScheduleSlotsTableReferences
                                    ._groupIdTable(db),
                                referencedColumn: $$ScheduleSlotsTableReferences
                                    ._groupIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ScheduleSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleSlotsTable,
      ScheduleSlot,
      $$ScheduleSlotsTableFilterComposer,
      $$ScheduleSlotsTableOrderingComposer,
      $$ScheduleSlotsTableAnnotationComposer,
      $$ScheduleSlotsTableCreateCompanionBuilder,
      $$ScheduleSlotsTableUpdateCompanionBuilder,
      (ScheduleSlot, $$ScheduleSlotsTableReferences),
      ScheduleSlot,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$DraftsTableCreateCompanionBuilder =
    DraftsCompanion Function({
      required String id,
      required String name,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$DraftsTableUpdateCompanionBuilder =
    DraftsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$DraftsTableReferences
    extends BaseReferences<_$AppDatabase, $DraftsTable, Draft> {
  $$DraftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DraftSelectionsTable, List<DraftSelection>>
  _draftSelectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.draftSelections,
    aliasName: 'drafts__id__draft_selections__draft_id',
  );

  $$DraftSelectionsTableProcessedTableManager get draftSelectionsRefs {
    final manager = $$DraftSelectionsTableTableManager(
      $_db,
      $_db.draftSelections,
    ).filter((f) => f.draftId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _draftSelectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DraftsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> draftSelectionsRefs(
    Expression<bool> Function($$DraftSelectionsTableFilterComposer f) f,
  ) {
    final $$DraftSelectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftSelections,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftSelectionsTableFilterComposer(
            $db: $db,
            $table: $db.draftSelections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> draftSelectionsRefs<T extends Object>(
    Expression<T> Function($$DraftSelectionsTableAnnotationComposer a) f,
  ) {
    final $$DraftSelectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftSelections,
      getReferencedColumn: (t) => t.draftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftSelectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.draftSelections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftsTable,
          Draft,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (Draft, $$DraftsTableReferences),
          Draft,
          PrefetchHooks Function({bool draftSelectionsRefs})
        > {
  $$DraftsTableTableManager(_$AppDatabase db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, Draft>(table),
                  $$DraftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftSelectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (draftSelectionsRefs) db.draftSelections,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (draftSelectionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Draft,
                      $DraftsTable,
                      DraftSelection,
                      $DraftSelectionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DraftsTableReferences
                          ._draftSelectionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$DraftsTableReferences(
                        db,
                        table,
                        p0,
                      ).draftSelectionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'draft_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftsTable,
      Draft,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (Draft, $$DraftsTableReferences),
      Draft,
      PrefetchHooks Function({bool draftSelectionsRefs})
    >;
typedef $$DraftSelectionsTableCreateCompanionBuilder =
    DraftSelectionsCompanion Function({
      required String draftId,
      required String groupId,
      Value<int> rowid,
    });
typedef $$DraftSelectionsTableUpdateCompanionBuilder =
    DraftSelectionsCompanion Function({
      Value<String> draftId,
      Value<String> groupId,
      Value<int> rowid,
    });

final class $$DraftSelectionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DraftSelectionsTable, DraftSelection> {
  $$DraftSelectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DraftsTable _draftIdTable(_$AppDatabase db) =>
      db.drafts.createAlias('draft_selections__draft_id__drafts__id');

  $$DraftsTableProcessedTableManager get draftId {
    final $_column = $_itemColumn<String>('draft_id')!;

    final manager = $$DraftsTableTableManager(
      $_db,
      $_db.drafts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_draftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubjectGroupsTable _groupIdTable(_$AppDatabase db) => db.subjectGroups
      .createAlias('draft_selections__group_id__subject_groups__id');

  $$SubjectGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $$SubjectGroupsTableTableManager(
      $_db,
      $_db.subjectGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DraftSelectionsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftSelectionsTable> {
  $$DraftSelectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DraftsTableFilterComposer get draftId {
    final $$DraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableFilterComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubjectGroupsTableFilterComposer get groupId {
    final $$SubjectGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableFilterComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftSelectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftSelectionsTable> {
  $$DraftSelectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DraftsTableOrderingComposer get draftId {
    final $$DraftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableOrderingComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubjectGroupsTableOrderingComposer get groupId {
    final $$SubjectGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftSelectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftSelectionsTable> {
  $$DraftSelectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$DraftsTableAnnotationComposer get draftId {
    final $$DraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.draftId,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubjectGroupsTableAnnotationComposer get groupId {
    final $$SubjectGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.subjectGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.subjectGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftSelectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftSelectionsTable,
          DraftSelection,
          $$DraftSelectionsTableFilterComposer,
          $$DraftSelectionsTableOrderingComposer,
          $$DraftSelectionsTableAnnotationComposer,
          $$DraftSelectionsTableCreateCompanionBuilder,
          $$DraftSelectionsTableUpdateCompanionBuilder,
          (DraftSelection, $$DraftSelectionsTableReferences),
          DraftSelection,
          PrefetchHooks Function({bool draftId, bool groupId})
        > {
  $$DraftSelectionsTableTableManager(
    _$AppDatabase db,
    $DraftSelectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftSelectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftSelectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftSelectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> draftId = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftSelectionsCompanion(
                draftId: draftId,
                groupId: groupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String draftId,
                required String groupId,
                Value<int> rowid = const Value.absent(),
              }) => DraftSelectionsCompanion.insert(
                draftId: draftId,
                groupId: groupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftSelectionsTable, DraftSelection>(table),
                  $$DraftSelectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({draftId = false, groupId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (draftId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.draftId,
                                referencedTable:
                                    $$DraftSelectionsTableReferences
                                        ._draftIdTable(db),
                                referencedColumn:
                                    $$DraftSelectionsTableReferences
                                        ._draftIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (groupId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.groupId,
                                referencedTable:
                                    $$DraftSelectionsTableReferences
                                        ._groupIdTable(db),
                                referencedColumn:
                                    $$DraftSelectionsTableReferences
                                        ._groupIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DraftSelectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftSelectionsTable,
      DraftSelection,
      $$DraftSelectionsTableFilterComposer,
      $$DraftSelectionsTableOrderingComposer,
      $$DraftSelectionsTableAnnotationComposer,
      $$DraftSelectionsTableCreateCompanionBuilder,
      $$DraftSelectionsTableUpdateCompanionBuilder,
      (DraftSelection, $$DraftSelectionsTableReferences),
      DraftSelection,
      PrefetchHooks Function({bool draftId, bool groupId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$SubjectsTableTableManager get subjects =>
      $$SubjectsTableTableManager(_db, _db.subjects);
  $$SubjectGroupsTableTableManager get subjectGroups =>
      $$SubjectGroupsTableTableManager(_db, _db.subjectGroups);
  $$ScheduleSlotsTableTableManager get scheduleSlots =>
      $$ScheduleSlotsTableTableManager(_db, _db.scheduleSlots);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
  $$DraftSelectionsTableTableManager get draftSelections =>
      $$DraftSelectionsTableTableManager(_db, _db.draftSelections);
}
