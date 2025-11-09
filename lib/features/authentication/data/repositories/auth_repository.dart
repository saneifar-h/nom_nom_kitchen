import '../models/auth_model.dart';

abstract class AuthRepository {
  Future<AuthResponse> login(LoginModel credentials);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<String?> getToken();
  Future<void> saveToken(String token);
}

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthResponse> login(LoginModel credentials) async {
    // TODO: Implement real API call
    await Future.delayed(const Duration(seconds: 2));

    // Simulate API response
    return AuthResponse(
      token: 'jwt_token_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_123',
      username: credentials.username,
      email: '${credentials.username}@example.com',
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );
  }

  @override
  Future<void> logout() async {
    // TODO: Implement real logout
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<bool> isLoggedIn() async {
    // TODO: Implement real check
    await Future.delayed(const Duration(milliseconds: 500));
    return false;
  }

  @override
  Future<String?> getToken() async {
    // TODO: Implement real token retrieval
    await Future.delayed(const Duration(milliseconds: 300));
    return null;
  }

  @override
  Future<void> saveToken(String token) async {
    // TODO: Implement real token saving
    await Future.delayed(const Duration(milliseconds: 300));
  }
}

class DemoAuthRepository implements AuthRepository {
  @override
  Future<AuthResponse> login(LoginModel credentials) async {
    await Future.delayed(const Duration(seconds: 1));

    // Demo successful login
    return AuthResponse(
      token: 'demo_jwt_token_123456',
      userId: 'demo_user_123',
      username: credentials.username,
      email: '${credentials.username}@demo.com',
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<bool> isLoggedIn() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return false; // Always return false for demo
  }

  @override
  Future<String?> getToken() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return 'demo_jwt_token_123456';
  }

  @override
  Future<void> saveToken(String token) async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
