import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight metadata for a save slot (everything needed to render the
/// Continue list without loading the full game state).
class SaveMeta {
  final String id;
  final String name;
  final DateTime updatedAt;
  final String label; // progress summary, e.g. "Texting Mark"

  SaveMeta({
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.label,
  });
}

/// Multi-slot, on-device save storage (SharedPreferences).
///
/// Each save is one JSON blob: `{ name, updatedAt, label, state }`, keyed by
/// `unread_save_<id>`. An ordered id list lives under `unread_save_ids`.
class SaveService {
  SaveService._internal();
  static final SaveService instance = SaveService._internal();

  static const String _indexKey = 'unread_save_ids';
  String _slotKey(String id) => 'unread_save_$id';

  Future<List<String>> _ids(SharedPreferences p) async =>
      p.getStringList(_indexKey) ?? <String>[];

  Future<List<SaveMeta>> listSaves() async {
    final p = await SharedPreferences.getInstance();
    final ids = await _ids(p);
    final metas = <SaveMeta>[];
    for (final id in ids) {
      final raw = p.getString(_slotKey(id));
      if (raw == null) continue;
      try {
        final blob = jsonDecode(raw) as Map<String, dynamic>;
        metas.add(SaveMeta(
          id: id,
          name: blob['name'] as String? ?? 'Save',
          updatedAt:
              DateTime.tryParse(blob['updatedAt'] as String? ?? '') ??
                  DateTime.fromMillisecondsSinceEpoch(0),
          label: blob['label'] as String? ?? '',
        ));
      } catch (_) {
        // Skip corrupt slots rather than crashing the menu.
      }
    }
    metas.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return metas;
  }

  Future<bool> hasAnySave() async {
    final p = await SharedPreferences.getInstance();
    return (await _ids(p)).isNotEmpty;
  }

  Future<int> count() async {
    final p = await SharedPreferences.getInstance();
    return (await _ids(p)).length;
  }

  /// Creates an empty slot and returns its id.
  Future<String> createSave({required String name}) async {
    final p = await SharedPreferences.getInstance();
    final ids = await _ids(p);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    ids.add(id);
    await p.setStringList(_indexKey, ids);
    await p.setString(
      _slotKey(id),
      jsonEncode({
        'name': name,
        'updatedAt': DateTime.now().toIso8601String(),
        'label': 'New game',
        'state': <String, dynamic>{},
      }),
    );
    return id;
  }

  /// Writes (autosaves) the game state into [id], preserving its name.
  Future<void> writeState(
    String id,
    Map<String, dynamic> state, {
    required String label,
  }) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_slotKey(id));

    String name = 'Save';
    if (raw != null) {
      try {
        name = (jsonDecode(raw) as Map<String, dynamic>)['name'] as String? ??
            name;
      } catch (_) {}
    } else {
      final ids = await _ids(p);
      if (!ids.contains(id)) {
        ids.add(id);
        await p.setStringList(_indexKey, ids);
      }
    }

    await p.setString(
      _slotKey(id),
      jsonEncode({
        'name': name,
        'updatedAt': DateTime.now().toIso8601String(),
        'label': label,
        'state': state,
      }),
    );
  }

  Future<Map<String, dynamic>?> loadState(String id) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_slotKey(id));
    if (raw == null) return null;
    try {
      final blob = jsonDecode(raw) as Map<String, dynamic>;
      return blob['state'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  Future<void> rename(String id, String name) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_slotKey(id));
    if (raw == null) return;
    try {
      final blob = jsonDecode(raw) as Map<String, dynamic>;
      blob['name'] = name;
      await p.setString(_slotKey(id), jsonEncode(blob));
    } catch (_) {}
  }

  Future<void> delete(String id) async {
    final p = await SharedPreferences.getInstance();
    final ids = await _ids(p);
    ids.remove(id);
    await p.setStringList(_indexKey, ids);
    await p.remove(_slotKey(id));
  }
}
