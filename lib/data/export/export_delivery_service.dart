import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:horario_escolar/data/web/web_download_helper.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

/// Resultado estandar al entregar una exportacion PNG o PDF.
class ExportOutcome {
  const ExportOutcome({required this.completed, required this.message});

  final bool completed;
  final String message;
}

/// Servicio Web para descargar imagenes PNG o imprimir/descargar documentos PDF.
class ExportDeliveryService {
  const ExportDeliveryService();

  /// Descarga la imagen PNG directamente en el navegador.
  Future<ExportOutcome> deliverPng(
    Uint8List pngBytes, {
    String suggestedFileName = 'mi_horario.png',
  }) async {
    await triggerBrowserDownload(
      bytes: pngBytes,
      fileName: suggestedFileName,
      mimeType: 'image/png',
    );
    return const ExportOutcome(
      completed: true,
      message: 'Imagen PNG descargada correctamente.',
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

  /// Abre el dialogo nativo de impresion del navegador para el PDF.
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

  /// Descarga directamente el documento PDF en el navegador.
  Future<ExportOutcome> saveOrSharePdf(
    Uint8List pdfBytes, {
    String suggestedFileName = 'horario.pdf',
  }) async {
    await triggerBrowserDownload(
      bytes: pdfBytes,
      fileName: suggestedFileName,
      mimeType: 'application/pdf',
    );
    return const ExportOutcome(
      completed: true,
      message: 'Documento PDF descargado correctamente.',
    );
  }
}
