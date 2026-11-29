import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? robloxUsername,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.register,
      data: {
        'name': name,
        'email': email,
        'password': password,
        'roblox_username': robloxUsername,
      },
    );

    final token = response.data['token'];
    final user = UserModel.fromJson(response.data['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _client.setToken(token);

    return {'token': token, 'user': user};
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final token = response.data['token'];
    final user = UserModel.fromJson(response.data['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _client.setToken(token);

    return {'token': token, 'user': user};
  }

  Future<Map<String, dynamic>> loginWithGoogle({
    required String email,
    required String name,
    String? googleId,
    String? avatar,
    String? idToken,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.googleLogin,
      data: {
        'email': email,
        'name': name,
        'google_id': googleId,
        'avatar': avatar,
        'id_token': idToken,
      },
    );

    final token = response.data['token'];
    final user = UserModel.fromJson(response.data['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _client.setToken(token);

    return {'token': token, 'user': user};
  }

  Future<Map<String, dynamic>?> checkGoogleAuth() async {
    try {
      final response = await _client.dio.get('/auth/google/check');
      if (response.data['success'] == true) {
        final token = response.data['token'];
        final user = UserModel.fromJson(response.data['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        _client.setToken(token);
        return {'token': token, 'user': user};
      }
    } catch (_) {}
    return null;
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiConstants.logout);
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _client.setToken(null);
  }

  Future<UserModel> getProfile() async {
    final response = await _client.dio.get(ApiConstants.user);
    return UserModel.fromJson(response.data['user']);
  }

  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return false;
    _client.setToken(token);
    return true;
  }
}
