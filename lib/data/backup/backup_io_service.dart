import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:horario_escolar/data/web/web_download_helper.dart';

/// Resultado al intentar exportar una copia JSON.
class BackupExportOutcome {
  const BackupExportOutcome({
    required this.completed,
    required this.message,
  });

  final bool completed;
  final String message;
}

/// Servicio Web de lectura y descarga de copias de seguridad JSON.
class BackupIoService {
  const BackupIoService();

  /// Abre el selector de archivos del navegador para elegir un `.json`.
  Future<String?> pickJsonContent() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Seleccionar copia de seguridad JSON',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw const BackupFormatException(
        'El archivo seleccionado no contiene texto JSON valido (UTF-8).',
      );
    }
  }

  /// Descarga la copia `.json` directamente desde el navegador.
  Future<BackupExportOutcome> exportJsonContent(
    String jsonContent, {
    String suggestedFileName = 'horario_respaldo.json',
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));
    await triggerBrowserDownload(
      bytes: bytes,
      fileName: suggestedFileName,
      mimeType: 'application/json',
    );
    return const BackupExportOutcome(
      completed: true,
      message: 'Copia de seguridad descargada correctamente.',
    );
  }
}
