import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;

import '../database/local_database.dart';
import '../models/user.dart';

final databaseProvider = Provider<LocalDatabase>((ref) => LocalDatabase());

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(databaseProvider));
});

class AuthState {
  final AppUser? currentUser;
  final bool isLoading;
  final String? error;

  const AuthState({this.currentUser, this.isLoading = false, this.error});

  AuthState copyWith({AppUser? currentUser, bool? isLoading, String? error}) {
    return AuthState(
      currentUser: currentUser ?? this.currentUser,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  bool get isAuthenticated => currentUser != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LocalDatabase _db;

  AuthNotifier(this._db) : super(const AuthState());

  static String hashPin(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }

  Future<bool> loginWithPin(String pin) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final hashedPin = hashPin(pin);
      final user = await _db.getUserByPin(hashedPin);

      if (user == null) {
        state = const AuthState(error: 'Invalid PIN');
        return false;
      }

      if (!user.isActive) {
        state = const AuthState(error: 'Account is disabled');
        return false;
      }

      state = AuthState(
        currentUser: AppUser(
          id: user.id,
          name: user.name,
          pin: user.pin,
          role: UserRole.values.firstWhere((r) => r.name == user.role),
          isActive: user.isActive,
          createdAt: user.createdAt,
        ),
      );
      return true;
    } catch (e) {
      state = AuthState(error: 'Login failed: $e');
      return false;
    }
  }

  void logout() {
    state = const AuthState();
  }

  Future<void> createUser({
    required String name,
    required String pin,
    required UserRole role,
  }) async {
    final id =
        DateTime.now().millisecondsSinceEpoch.toString();
    await _db.insertUser(UsersTableCompanion(
      id: Value(id),
      name: Value(name),
      pin: Value(hashPin(pin)),
      role: Value(role.name),
      isActive: const Value(true),
    ));
  }
}
