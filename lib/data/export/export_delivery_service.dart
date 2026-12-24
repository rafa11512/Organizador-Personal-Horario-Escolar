import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Resultado estandar al entregar una exportacion PNG o PDF.
class ExportOutcome {
  const ExportOutcome({required this.completed, required this.message});

  final bool completed;
  final String message;
}

/// Servicio desacoplado para guardar, imprimir o compartir PNGs y PDFs.
class ExportDeliveryService {
  const ExportDeliveryService();

  /// Guarda en disco (desktop) o comparte (movil) una imagen PNG de horario.
  Future<ExportOutcome> deliverPng(
    Uint8List pngBytes, {
    String suggestedFileName = 'mi_horario.png',
  }) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Guardar imagen de horario (PNG)',
        fileName: suggestedFileName,
        bytes: pngBytes,
        mimeType: 'image/png',
        windowsOptions: const WindowsOptions(
          saveExtensions: ['png'],
          enforceSaveExtension: true,
        ),
      );
      if (uri == null) {
        return const ExportOutcome(
          completed: false,
          message: 'Exportacion de imagen cancelada.',
        );
      }
      return const ExportOutcome(
        completed: true,
        message: 'Imagen PNG guardada correctamente.',
      );
    }

    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, suggestedFileName));
    await tempFile.writeAsBytes(pngBytes, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(tempFile.path, mimeType: 'image/png')],
        subject: 'Mi Horario Escolar',
        text: 'Horario generado con Organizador de Horario Escolar',
      ),
    );

    if (result.status == ShareResultStatus.dismissed) {
      return const ExportOutcome(
        completed: false,
        message: 'Comparticion cancelada.',
      );
    }
    return const ExportOutcome(
      completed: true,
      message: 'Imagen PNG lista para guardar o compartir.',
    );
  }

  /// Construye el visor interactivo de paginas PDF dentro de la aplicacion.
  Widget buildPdfPreviewWidget({
    required Future<Uint8List> Function(PdfPageFormat format) onLayout,
    required PdfPageFormat initialFormat,
    required String documentName,
  }) {
    return PdfPreview(
      build: onLayout,
      initialPageFormat: initialFormat,
      pdfFileName: documentName,
      useActions: false,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      loadingWidget: const Center(child: CircularProgressIndicator()),
    );
  }

  /// Abre la vista previa e impresion nativa del sistema para un PDF.
  Future<ExportOutcome> previewAndPrintPdf({
    required Future<Uint8List> Function(PdfPageFormat format) onLayout,
    required PdfPageFormat initialFormat,
    required String documentName,
  }) async {
    final printed = await Printing.layoutPdf(
      onLayout: onLayout,
      format: initialFormat,
      name: documentName,
    );
    return ExportOutcome(
      completed: printed,
      message: printed
          ? 'Documento PDF procesado correctamente.'
          : 'Impresion o vista previa cerrada.',
    );
  }

  /// Guarda directamente el PDF en disco (desktop) o abre compartir PDF (movil).
  Future<ExportOutcome> saveOrSharePdf(
    Uint8List pdfBytes, {
    String suggestedFileName = 'horario.pdf',
  }) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Guardar documento PDF',
        fileName: suggestedFileName,
        bytes: pdfBytes,
        mimeType: 'application/pdf',
        windowsOptions: const WindowsOptions(
          saveExtensions: ['pdf'],
          enforceSaveExtension: true,
        ),
      );
      if (uri == null) {
        return const ExportOutcome(
          completed: false,
          message: 'Guardado de PDF cancelado.',
        );
      }
      return const ExportOutcome(
        completed: true,
        message: 'Documento PDF guardado correctamente.',
      );
    }

    final shared = await Printing.sharePdf(
      bytes: pdfBytes,
      filename: suggestedFileName,
    );
    return ExportOutcome(
      completed: shared,
      message: shared
          ? 'Documento PDF compartido correctamente.'
          : 'Comparticion de PDF cancelada.',
    );
  }
}
