import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/user_repository.dart';
import '../data/database/database_service.dart';
import 'user_profile_provider.dart';

// Provide the UserRepository (singleton-ish)
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return UserRepository(db);
});

// Authentication State
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;

  AuthState({this.isAuthenticated = false, this.isLoading = false, this.error});

  AuthState copyWith({bool? isAuthenticated, bool? isLoading, String? error}) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final UserRepository _repository;
  final Ref _ref;

  AuthNotifier(this._repository, this._ref) : super(AuthState());

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final success = await _repository.login(username, password);
      if (success) {
        state = state.copyWith(isAuthenticated: true, isLoading: false);
        // Force refresh user profile
        _ref.invalidate(userProfileProvider);
      } else {
        state = state.copyWith(
          isAuthenticated: false,
          isLoading: false,
          error: 'Invalid username or password',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: 'An error occurred during login',
      );
    }
  }

  Future<void> register(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final success = await _repository.register(username, password);
      if (success) {
        // Auto login after register
        state = state.copyWith(isAuthenticated: true, isLoading: false);
        // Force refresh user profile
        _ref.invalidate(userProfileProvider);
      } else {
        state = state.copyWith(
          isAuthenticated: false,
          isLoading: false,
          error: 'Username already exists',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: 'An error occurred during registration',
      );
    }
  }

  void logout() {
    state = AuthState(isAuthenticated: false);
    // Optional: clear any other state if needed
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return AuthNotifier(repo, ref);
});
