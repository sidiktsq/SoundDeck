import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  AuthService get _authService => ref.read(authServiceProvider);

  @override
  AuthState build() {
    // Schedule checkAuth after initial build
    Future.microtask(() => checkAuth());
    return AuthState(isLoading: true);
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final isAuth = await _authService.isAuthenticated();
      if (isAuth) {
        final profile = await _authService.getProfile();
        state = state.copyWith(
          user: profile,
          isAuthenticated: true,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isAuthenticated: false, isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isAuthenticated: false, isLoading: false);
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _authService.login(email: email, password: password);
      state = state.copyWith(
        user: res['user'] as UserModel,
        isAuthenticated: true,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid credentials or connection issue',
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? robloxUsername,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _authService.register(
        name: name,
        email: email,
        password: password,
        robloxUsername: robloxUsername,
      );
      state = state.copyWith(
        user: res['user'] as UserModel,
        isAuthenticated: true,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Registration failed. Please check inputs.',
      );
      return false;
    }
  }

  Future<bool> loginWithGoogle({
    required String email,
    required String name,
    String? googleId,
    String? avatar,
    String? idToken,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _authService.loginWithGoogle(
        email: email,
        name: name,
        googleId: googleId,
        avatar: avatar,
        idToken: idToken,
      );
      state = state.copyWith(
        user: res['user'] as UserModel,
        isAuthenticated: true,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Google Sign-in failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> checkGoogleAuth() async {
    try {
      final res = await _authService.checkGoogleAuth();
      if (res != null) {
        state = state.copyWith(
          user: res['user'] as UserModel,
          isAuthenticated: true,
          isLoading: false,
        );
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> logout() async {
    await _authService.logout();
    state = AuthState(isAuthenticated: false);
  }

  Future<void> refreshProfile() async {
    try {
      final profile = await _authService.getProfile();
      state = state.copyWith(user: profile);
    } catch (_) {}
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
