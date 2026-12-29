import 'dart:typed_data';

import 'web_download_stub.dart'
    if (dart.library.js_interop) 'web_download_browser.dart';

/// Descarga un archivo binario directamente desde el navegador.
Future<void> triggerBrowserDownload({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  return triggerBrowserDownloadImpl(
    bytes: bytes,
    fileName: fileName,
    mimeType: mimeType,
  );
}
