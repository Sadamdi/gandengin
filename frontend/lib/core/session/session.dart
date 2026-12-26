import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/api_client.dart';
import '../json.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.expiresAt,
  });

  factory User.fromJson(Json json) => User(
    id: json['id']! as String,
    name: json['name']! as String,
    email: json['email']! as String,
    expiresAt: json['expiresAt'] == null ? null : readTime(json['expiresAt']),
  );

  final String id;
  final String name;
  final String email;

  /// Terisi untuk akun coba.
  final DateTime? expiresAt;

  bool get isGuest => expiresAt != null;
}

/// Tempat menyimpan token. Dipisah supaya tes tidak memakai penyimpanan HP.
abstract interface class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'token';

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Exception {
      // Kunci Keystore bisa hilang, misalnya setelah data dipulihkan ke HP baru.
      await _storage.deleteAll();
      return null;
    }
  }

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

enum SessionStatus {
  /// Token tersimpan belum selesai diperiksa.
  restoring,
  signedOut,
  signedIn,
}

class Session extends ChangeNotifier {
  Session(this._api, [this._store = const SecureTokenStore()]) {
    _api.onSessionRejected = _expire;
  }

  final ApiClient _api;
  final TokenStore _store;

  SessionStatus status = SessionStatus.restoring;
  User? user;

  /// Diisi kalau sesi berakhir bukan karena pengguna keluar.
  String? notice;

  Future<void> restore() async {
    final token = await _store.read();
    if (token == null) return _set(SessionStatus.signedOut, null);
    _api.token = token;
    try {
      _set(SessionStatus.signedIn, await _loadUser());
    } on ApiException catch (error) {
      if (error.code == 'UNAUTHORIZED') return;
      // Tanpa internet pengguna tetap masuk. Tiap layar punya tombol coba lagi.
      _set(SessionStatus.signedIn, null);
    }
  }

  /// Mengisi [user] kalau tadi gagal dimuat.
  Future<void> ensureUser() async {
    if (user != null || status != SessionStatus.signedIn) return;
    user = await _loadUser();
    notifyListeners();
  }

  Future<void> login(String email, String password) =>
      _open('/auth/login', {'email': email, 'password': password});

  Future<void> register(String name, String email, String password) => _open(
    '/auth/register',
    {'name': name, 'email': email, 'password': password},
  );

  Future<void> enterAsGuest(String name) =>
      _open('/auth/guest', {if (name.isNotEmpty) 'name': name});

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } on ApiException {
      // Tetap keluar dari HP ini walau server tidak terjangkau.
    }
    await _forget(null);
  }

  /// Menghapus akun dan semua isinya dari server, lalu keluar.
  Future<void> deleteAccount() async {
    await _api.delete('/me');
    await _forget('Akunmu dan semua isinya sudah dihapus.');
  }

  Future<User> _loadUser() async =>
      User.fromJson(await _api.get('/me') as Json);

  Future<void> _open(String path, Json body) async {
    final data = await _api.post(path, body) as Json;
    final token = data['token']! as String;
    await _store.write(token);
    _api.token = token;
    notice = null;
    _set(SessionStatus.signedIn, User.fromJson(data['user']! as Json));
  }

  void _expire() => _forget('Sesimu sudah berakhir. Silakan masuk lagi.');

  Future<void> _forget(String? reason) async {
    _api.token = null;
    notice = reason;
    _set(SessionStatus.signedOut, null);
    await _store.clear();
  }

  void _set(SessionStatus next, User? nextUser) {
    status = next;
    user = nextUser;
    notifyListeners();
  }
}
