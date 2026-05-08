import '../../../core/storage/secure_storage_service.dart';

import '../services/auth_services.dart';

class AuthRepository {

  final AuthService _authService =
  AuthService();

  Future<void> login({
    required String email,
    required String password,
  }) async {

    final response = await _authService.login(
      email: email,
      password: password,
    );

    final token = response['token'];

    await SecureStorageService.saveToken(token);
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {

    final response = await _authService.signup(
      name: name,
      email: email,
      password: password,
    );

    final token = response['token'];

    await SecureStorageService.saveToken(token);
  }
}