import 'package:horario_escolar/data/storage/browser_storage_info.dart';
import 'package:horario_escolar/data/storage/web_key_value_store.dart';
import 'package:web/web.dart' as web;

/// Implementacion respaldada por `window.localStorage` en el navegador.
class BrowserLocalStorageStore implements WebKeyValueStore {
  BrowserLocalStorageStore() {
    _storageAvailable = _probeLocalStorage();
  }

  late final bool _storageAvailable;
  final Map<String, String> _fallbackMemory = <String, String>{};

  bool _probeLocalStorage() {
    try {
      const probeKey = '__horario_probe__';
      web.window.localStorage.setItem(probeKey, '1');
      web.window.localStorage.removeItem(probeKey);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  String? getItem(String key) {
    if (_storageAvailable) {
      try {
        return web.window.localStorage.getItem(key);
      } catch (_) {}
    }
    return _fallbackMemory[key];
  }

  @override
  void setItem(String key, String value) {
    if (_storageAvailable) {
      try {
        web.window.localStorage.setItem(key, value);
        return;
      } catch (_) {}
    }
    _fallbackMemory[key] = value;
  }

  @override
  void removeItem(String key) {
    if (_storageAvailable) {
      try {
        web.window.localStorage.removeItem(key);
      } catch (_) {}
    }
    _fallbackMemory.remove(key);
  }

  @override
  DatabaseLocationInfo describeStorage() {
    if (_storageAvailable) {
      return const DatabaseLocationInfo(
        filePath: 'window.localStorage (clave: horario_escolar_v2_state)',
        mode: DatabaseStorageMode.browserLocalStorage,
        usedFallback: false,
      );
    }
    return const DatabaseLocationInfo(
      filePath: 'Memoria temporal de sesion',
      mode: DatabaseStorageMode.memoryFallback,
      usedFallback: true,
      noticeMessage:
          'El navegador bloqueo el acceso a localStorage. Tus cambios permanecen en memoria mientras esta pestana siga abierta; descarga un respaldo JSON para conservarlos.',
    );
  }
}

WebKeyValueStore createKeyValueStoreImpl() => BrowserLocalStorageStore();
