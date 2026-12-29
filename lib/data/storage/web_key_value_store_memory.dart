import 'package:horario_escolar/data/storage/browser_storage_info.dart';
import 'package:horario_escolar/data/storage/web_key_value_store.dart';

/// Implementacion en memoria utilizada en pruebas fuera del navegador.
class InMemoryWebKeyValueStore implements WebKeyValueStore {
  final Map<String, String> _storage = <String, String>{};

  @override
  String? getItem(String key) => _storage[key];

  @override
  void setItem(String key, String value) {
    _storage[key] = value;
  }

  @override
  void removeItem(String key) {
    _storage.remove(key);
  }

  @override
  DatabaseLocationInfo describeStorage() {
    return const DatabaseLocationInfo(
      filePath: 'Almacenamiento temporal en memoria (VM de prueba)',
      mode: DatabaseStorageMode.memoryFallback,
      usedFallback: false,
    );
  }
}

WebKeyValueStore createKeyValueStoreImpl() => InMemoryWebKeyValueStore();
