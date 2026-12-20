import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:horario_escolar/data/backup/json_backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Resultado al intentar exportar una copia JSON.
class BackupExportOutcome {
  const BackupExportOutcome({
    required this.completed,
    required this.message,
  });

  final bool completed;
  final String message;
}

/// Servicio desacoplado de lectura/escritura de respaldos JSON por plataforma.
class BackupIoService {
  const BackupIoService();

  /// Abre el selector nativo del sistema para elegir un archivo `.json` y leerlo.
  Future<String?> pickJsonContent() async {
    // En Android/iOS varios proveedores reportan `.json` como `text/plain` o
    // `application/octet-stream`; usar `FileType.any` evita que aparezcan deshabilitados.
    final isMobile = Platform.isAndroid || Platform.isIOS;
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Seleccionar copia de seguridad JSON',
      type: isMobile ? FileType.any : FileType.custom,
      allowedExtensions: isMobile ? null : const ['json'],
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

  /// Guarda una copia `.json` usando el dialogo del sistema (o compartir en movil).
  Future<BackupExportOutcome> exportJsonContent(
    String jsonContent, {
    String suggestedFileName = 'horario_respaldo.json',
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Guardar copia de seguridad',
        fileName: suggestedFileName,
        bytes: bytes,
        mimeType: 'application/json',
        windowsOptions: const WindowsOptions(
          saveExtensions: ['json'],
          enforceSaveExtension: true,
        ),
      );
      if (savedUri == null) {
        return const BackupExportOutcome(
          completed: false,
          message: 'Exportacion cancelada.',
        );
      }
      return const BackupExportOutcome(
        completed: true,
        message: 'Copia de seguridad guardada correctamente.',
      );
    }

    // En Android/movil permite elegir ubicacion o compartir directamente.
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, suggestedFileName));
    await tempFile.writeAsString(jsonContent, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(tempFile.path, mimeType: 'application/json')],
        subject: 'Respaldo de Horario Escolar',
        text: 'Copia de seguridad de Organizador de Horario Escolar',
      ),
    );

    if (result.status == ShareResultStatus.dismissed) {
      return const BackupExportOutcome(
        completed: false,
        message: 'Comparticion cancelada.',
      );
    }
    return const BackupExportOutcome(
      completed: true,
      message: 'Copia de seguridad exportada correctamente.',
    );
  }
}
