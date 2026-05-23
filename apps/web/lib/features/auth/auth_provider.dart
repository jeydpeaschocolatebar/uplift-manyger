import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/auth_storage.dart';

class AuthState {
  final String? token;
  final bool loading;
  final String? error;

  const AuthState({this.token, this.loading = false, this.error});

  AuthState copyWith({String? token, bool? loading, String? error, bool clearToken = false}) =>
      AuthState(
        token: clearToken ? null : token ?? this.token,
        loading: loading ?? this.loading,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(AuthState(token: AuthStorage.getToken()));

  Future<void> login(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final dio = _ref.read(apiClientProvider);
      final res = await dio.post('/auth/login', data: {'email': email, 'password': password});
      final token = res.data['token'] as String;
      AuthStorage.saveToken(token);
      state = AuthState(token: token);
    } catch (e) {
      state = state.copyWith(loading: false, error: _parseError(e));
    }
  }

  Future<void> register(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final dio = _ref.read(apiClientProvider);
      final res = await dio.post('/auth/register', data: {'email': email, 'password': password});
      final token = res.data['token'] as String;
      AuthStorage.saveToken(token);
      state = AuthState(token: token);
    } catch (e) {
      state = state.copyWith(loading: false, error: _parseError(e));
    }
  }

  void logout() {
    AuthStorage.clearToken();
    state = const AuthState();
  }

  String _parseError(Object e) => e.toString();
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);
