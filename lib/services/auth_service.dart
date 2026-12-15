import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  const AppUser({required this.uid, required this.email, required this.name});
  final String uid;
  final String email;
  final String name;
}

/// Galat yang pesannya sudah dalam bahasa Indonesia dan siap ditampilkan.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class AuthService {
  AppUser? get current;
  Stream<AppUser?> get changes;

  /// true bila memakai simulasi lokal (Firebase belum dikonfigurasi).
  bool get isLocal;

  Future<AppUser> signIn(String email, String password);
  Future<AppUser> register(String name, String email, String password);
  Future<void> signOut();
}

String _namaDariEmail(String email) {
  final at = email.indexOf('@');
  final base = at > 0 ? email.substring(0, at) : email;
  if (base.isEmpty) return 'Pengguna';
  return base[0].toUpperCase() + base.substring(1);
}

// ------------------------------------------------------------------ Firebase

class FirebaseAuthService implements AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  AppUser? _map(User? u) {
    if (u == null) return null;
    final email = u.email ?? '';
    final name = (u.displayName != null && u.displayName!.trim().isNotEmpty)
        ? u.displayName!.trim()
        : _namaDariEmail(email);
    return AppUser(uid: u.uid, email: email, name: name);
  }

  @override
  bool get isLocal => false;

  @override
  AppUser? get current => _map(_auth.currentUser);

  @override
  Stream<AppUser?> get changes => _auth.authStateChanges().map(_map);

  String _pesan(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _map(cred.user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesan(e));
    }
  }

  @override
  Future<AppUser> register(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      if (name.trim().isNotEmpty) {
        await user.updateDisplayName(name.trim());
        await user.reload();
      }
      return _map(_auth.currentUser)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_pesan(e));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

// --------------------------------------------------------------------- Lokal

/// Simulasi login di perangkat. HANYA untuk demo offline: kata sandi
/// disimpan apa adanya di penyimpanan lokal, jangan dipakai untuk data nyata.
class LocalAuthService implements AuthService {
  LocalAuthService(this._prefs);
  final SharedPreferences _prefs;
  final StreamController<AppUser?> _ctrl =
      StreamController<AppUser?>.broadcast();

  static const _usersKey = 'local_users';
  static const _sessionKey = 'local_session';

  @override
  bool get isLocal => true;

  Map<String, dynamic> _users() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  AppUser _toUser(String email, Map<String, dynamic> data) => AppUser(
    uid: 'local_${email.toLowerCase()}',
    email: email,
    name: (data['name'] as String?)?.trim().isNotEmpty == true
        ? data['name'] as String
        : _namaDariEmail(email),
  );

  @override
  AppUser? get current {
    final email = _prefs.getString(_sessionKey);
    if (email == null) return null;
    final data = _users()[email];
    if (data == null) return null;
    return _toUser(email, Map<String, dynamic>.from(data as Map));
  }

  @override
  Stream<AppUser?> get changes => _ctrl.stream;

  @override
  Future<AppUser> signIn(String email, String password) async {
    final key = email.trim().toLowerCase();
    final data = _users()[key];
    if (data == null || (data as Map)['password'] != password) {
      throw AuthException('Email atau kata sandi salah.');
    }
    await _prefs.setString(_sessionKey, key);
    final user = _toUser(key, Map<String, dynamic>.from(data));
    _ctrl.add(user);
    return user;
  }

  @override
  Future<AppUser> register(String name, String email, String password) async {
    final key = email.trim().toLowerCase();
    final users = _users();
    if (users.containsKey(key)) {
      throw AuthException('Email sudah terdaftar. Silakan masuk.');
    }
    users[key] = {'name': name.trim(), 'password': password};
    await _prefs.setString(_usersKey, jsonEncode(users));
    await _prefs.setString(_sessionKey, key);
    final user = _toUser(key, Map<String, dynamic>.from(users[key] as Map));
    _ctrl.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
    _ctrl.add(null);
  }
}
