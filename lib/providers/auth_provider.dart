import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/user_repository.dart';
import '../core/services/token_storage_service.dart';
import 'user_profile_provider.dart';
import 'telemetry_provider.dart';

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

  AuthNotifier(this._repository, this._ref) : super(AuthState()) {
    // Check for existing tokens on initialization
    _checkExistingTokens();
  }

  /// Checks for existing tokens and validates them
  Future<void> _checkExistingTokens() async {
    final hasTokens = await TokenStorageService.hasTokens();
    if (!hasTokens) {
      state = AuthState(isAuthenticated: false);
      return;
    }

    // Validate and refresh tokens if needed
    final isValid = await _repository.validateAndRefreshTokens();
    if (isValid) {
      // Restore user ID from token
      final userId = await TokenStorageService.getUserId();
      if (userId != null) {
        final db = _ref.read(databaseServiceProvider);
        db.setCurrentUserId(userId);
        state = state.copyWith(isAuthenticated: true);
        // Force refresh user profile
        _ref.invalidate(userProfileProvider);
      }
    } else {
      state = AuthState(isAuthenticated: false);
    }
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final telemetry = _ref.read(telemetryServiceProvider);
      await telemetry.traceAction('auth_login', () async {
        final tokens = await _repository.login(username, password);
        if (tokens != null) {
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
      });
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
      final telemetry = _ref.read(telemetryServiceProvider);
      await telemetry.traceAction('auth_register', () async {
        final tokens = await _repository.register(username, password);
        if (tokens != null) {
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
      });
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: 'An error occurred during registration',
      );
    }
  }

  /// Refreshes the access token
  Future<bool> refreshToken() async {
    try {
      final tokens = await _repository.refreshAccessToken();
      return tokens != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = AuthState(isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return AuthNotifier(repo, ref);
});
