import 'package:horario_escolar/data/storage/browser_storage_info.dart';

import 'web_key_value_store_memory.dart'
    if (dart.library.js_interop) 'web_key_value_store_browser.dart';

/// Almacen clave-valor sincrono para persistir el estado en navegador o en memoria.
abstract class WebKeyValueStore {
  String? getItem(String key);

  void setItem(String key, String value);

  void removeItem(String key);

  DatabaseLocationInfo describeStorage();
}

/// Fabrica condicional que usa `window.localStorage` en Web y memoria en VM de pruebas.
WebKeyValueStore createPlatformKeyValueStore() => createKeyValueStoreImpl();
