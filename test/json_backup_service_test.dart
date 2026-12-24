import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/core/constants/app_constants.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/domain/models/schedule_models.dart';

void main() {
  group('JsonBackupService', () {
    test('importa el JSON inicial de v1 sin campo version', () async {
      final rawSeed = await File('assets/initial_data.json').readAsString();
      final snapshot = JsonBackupService.parseAndValidate(rawSeed);

      expect(snapshot.settings.term, 'Semestre Ago - Dic 2026');
      expect(snapshot.settings.theme, 'dark');
      expect(snapshot.settings.gridStyle, 'default');
      expect(snapshot.settings.activeDraftId, 'draft-1');
      expect(snapshot.subjects, hasLength(6));
      expect(snapshot.drafts, hasLength(2));

      final subject = snapshot.subjects.first;
      expect(subject.code, 'MAT-204');
      expect(subject.groups, hasLength(2));
      expect(subject.groups.first.schedule.first.startMinutes, 420);
      expect(subject.groups.first.schedule.first.endMinutes, 540);
      expect(snapshot.selectedGroupIds, contains('grp-calc-a'));
    });

    test('exporta con version y permite ciclo completo ida y vuelta', () async {
      final rawSeed = await File('assets/initial_data.json').readAsString();
      final original = JsonBackupService.parseAndValidate(rawSeed);

      final exportedStr = JsonBackupService.exportSnapshot(original);
      final exportedMap = jsonDecode(exportedStr) as Map<String, dynamic>;

      expect(exportedMap['version'], AppConstants.backupFormatVersion);
      expect(exportedMap['exportedAt'], isA<String>());

      final modified = ScheduleSnapshot(
        settings: original.settings.copyWith(
          scheduleZoom: 0.8,
          fontSize: 16,
        ),
        subjects: original.subjects,
        drafts: original.drafts,
      );
      final modifiedExport = JsonBackupService.exportSnapshot(modified);
      final modifiedReimported = JsonBackupService.parseAndValidate(modifiedExport);
      expect(modifiedReimported.settings.scheduleZoom, 0.8);
      expect(modifiedReimported.settings.fontSize, 16);

      final reimported = JsonBackupService.parseAndValidate(exportedStr);
      expect(reimported.settings, original.settings);
      expect(reimported.subjects, original.subjects);
      expect(reimported.drafts, original.drafts);
    });

    test('rechaza JSON invalido, versiones futuras o bloques incoherentes', () {
      expect(
        () => JsonBackupService.parseAndValidate('{no valido'),
        throwsA(isA<BackupFormatException>()),
      );

      expect(
        () => JsonBackupService.parseAndValidate('{"version": 99, "subjects": []}'),
        throwsA(isA<BackupFormatException>()),
      );

      expect(
        () => JsonBackupService.parseAndValidate('{"term": "Sin materias"}'),
        throwsA(isA<BackupFormatException>()),
      );

      const invalidSlotJson = '''
      {
        "subjects": [
          {
            "id": "sub-1",
            "name": "Materia",
            "groups": [
              {
                "id": "grp-1",
                "groupCode": "A",
                "schedule": [
                  {"day": "Lun", "start": "12:00", "end": "10:00"}
                ]
              }
            ]
          }
        ]
      }
      ''';
      expect(
        () => JsonBackupService.parseAndValidate(invalidSlotJson),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('filtra IDs huerfanos en borradores y crea borrador por defecto', () {
      const legacyJson = '''
      {
        "subjects": [
          {
            "id": "sub-1",
            "name": "Fisica",
            "groups": [
              {
                "id": "grp-1",
                "groupCode": "A",
                "schedule": []
              }
            ]
          }
        ],
        "selectedGroupIds": ["grp-1", "grp-inexistente"]
      }
      ''';

      final snapshot = JsonBackupService.parseAndValidate(legacyJson);
      expect(snapshot.drafts, hasLength(1));
      expect(snapshot.selectedGroupIds, ['grp-1']);
    });

    test('importa JSON con BOM UTF-8 generado por editores de Windows', () async {
      final rawSeed = await File('assets/initial_data.json').readAsString();
      final withBom = '\uFEFF$rawSeed';
      final snapshot = JsonBackupService.parseAndValidate(withBom);
      expect(snapshot.subjects, hasLength(6));
      expect(snapshot.settings.term, 'Semestre Ago - Dic 2026');
    });
  });
}
