import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class InspectorGroupStorage {
  InspectorGroupStorage(this._storage);

  static const _activeInspectorGroupKey = 'active_inspector_group_id';
  final FlutterSecureStorage _storage;

  Future<void> saveActiveGroupId(String groupId) async {
    await _storage.write(key: _activeInspectorGroupKey, value: groupId);
  }

  Future<String?> readActiveGroupId() async {
    final value = await _storage.read(key: _activeInspectorGroupKey);
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value.trim();
  }

  Future<void> clearActiveGroupId() async {
    await _storage.delete(key: _activeInspectorGroupKey);
  }
}
