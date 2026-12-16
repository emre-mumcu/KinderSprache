import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../content/language_pairs.dart';
import 'progress_store.dart';

/// Bir çocuk profili. Ad yalnızca cihazda saklanır.
class Profile {
  const Profile({
    required this.id,
    required this.avatar,
    required this.name,
    this.pair = LanguagePair.defaultId,
  });

  final String id;
  final String avatar;
  final String name;

  /// Öğrenilen dil çifti, ör. "tr_de".
  final String pair;

  /// İlerleme deposunun anahtarı. Her dil çiftinin ilerlemesi ayrı tutulur.
  String get storageKey => storageKeyFor(pair);

  /// İlk profil eski sürümün anahtarını kullanır; Almanca da eski anahtarda kalır
  /// (güncellemeden sonra ilerleme kaybolmaz).
  String storageKeyFor(String pair) {
    final base = id == 'p1' ? ProgressStore.defaultKey : '${ProgressStore.defaultKey}_$id';
    return pair == LanguagePair.defaultId ? base : '${base}_$pair';
  }

  Map<String, dynamic> toJson() => {'id': id, 'avatar': avatar, 'name': name, 'pair': pair};

  static Profile fromJson(Map<String, dynamic> j) => Profile(
    id: j['id'] as String,
    avatar: j['avatar'] as String,
    name: j['name'] as String? ?? '',
    // Kapatılmış bir dil seçiliyse varsayılana (Almanca) dön.
    pair: LanguagePair.isEnabled(j['pair'] as String? ?? '') ? j['pair'] as String : LanguagePair.defaultId,
  );
}

/// Profilleri ve etkin profilin ilerleme deposunu yönetir.
class ProfileManager extends ChangeNotifier {
  ProfileManager._(this._prefs, this._profiles, this._active, this._activeId);

  static const avatars = ['🐼', '🐯', '🐸', '🐰', '🦄', '🐻', '🐧', '🐨', '🦁', '🐙'];
  static const _key = 'profiles_v1';
  static const _activeKey = 'active_profile';

  final SharedPreferences? _prefs;
  final List<Profile> _profiles;
  ProgressStore _active;
  String _activeId;

  List<Profile> get profiles => List.unmodifiable(_profiles);
  ProgressStore get progress => _active;
  Profile get activeProfile => _profiles.firstWhere((p) => p.id == _activeId, orElse: () => _profiles.first);

  static Future<ProfileManager> load() async {
    SharedPreferences? prefs;
    var profiles = <Profile>[];
    String? activeId;
    try {
      prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        profiles = [for (final p in jsonDecode(raw) as List) Profile.fromJson(p as Map<String, dynamic>)];
      }
      activeId = prefs.getString(_activeKey);
    } catch (e) {
      debugPrint('Profiller yüklenemedi: $e');
    }
    if (profiles.isEmpty) profiles = [const Profile(id: 'p1', avatar: '🐼', name: '')];
    final active = profiles.firstWhere((p) => p.id == activeId, orElse: () => profiles.first);
    final store = await ProgressStore.load(key: active.storageKey);
    return ProfileManager._(prefs, profiles, store, active.id);
  }

  Future<void> _save() async {
    await _prefs?.setString(_key, jsonEncode([for (final p in _profiles) p.toJson()]));
    await _prefs?.setString(_activeKey, _activeId);
  }

  Future<void> select(String id) async {
    final p = _profiles.firstWhere((p) => p.id == id);
    _active = await ProgressStore.load(key: p.storageKey);
    _activeId = id;
    notifyListeners();
    await _save();
  }

  Future<Profile> add({
    required String avatar,
    required String name,
    String pair = LanguagePair.defaultId,
  }) async {
    var n = _profiles.length + 1;
    while (_profiles.any((p) => p.id == 'p$n')) {
      n++;
    }
    final p = Profile(id: 'p$n', avatar: avatar, name: name.trim(), pair: pair);
    _profiles.add(p);
    notifyListeners();
    await _save();
    return p;
  }

  Future<void> update(String id, {required String avatar, required String name, String? pair}) async {
    final i = _profiles.indexWhere((p) => p.id == id);
    if (i < 0) return;
    final old = _profiles[i];
    _profiles[i] = Profile(id: id, avatar: avatar, name: name.trim(), pair: pair ?? old.pair);
    // Etkin profilin dili değiştiyse o dilin ilerleme deposuna geç.
    if (id == _activeId && _profiles[i].pair != old.pair) {
      _active = await ProgressStore.load(key: _profiles[i].storageKey);
    }
    notifyListeners();
    await _save();
  }

  /// Profili ve ilerlemesini siler. Son profil silinemez.
  Future<void> remove(String id) async {
    if (_profiles.length <= 1) return;
    final p = _profiles.firstWhere((p) => p.id == id);
    _profiles.remove(p);
    for (final lp in LanguagePair.all) {
      await _prefs?.remove(p.storageKeyFor(lp.id));
    }
    if (_activeId == id) {
      await select(_profiles.first.id);
    } else {
      notifyListeners();
      await _save();
    }
  }
}
