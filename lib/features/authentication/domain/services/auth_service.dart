import '../../../authentication/data/models/auth_model.dart';
import '../../data/repositories/auth_repository.dart';

abstract class AuthService {
  Future<AuthResponse> login(String username, String password);
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<bool> validateCredentials(String username, String password);
}

class AuthServiceImpl implements AuthService {
  final AuthRepository _repository;

  AuthServiceImpl(this._repository);

  @override
  Future<AuthResponse> login(String username, String password) async {
    if (!validateCredentialsSync(username, password)) {
      throw Exception('Invalid credentials format');
    }

    final credentials = LoginModel(username: username, password: password);
    final response = await _repository.login(credentials);
    await _repository.saveToken(response.token);
    return response;
  }

  @override
  Future<void> logout() async {
    await _repository.logout();
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _repository.isLoggedIn();
  }

  @override
  Future<bool> validateCredentials(String username, String password) async {
    return validateCredentialsSync(username, password);
  }

  bool validateCredentialsSync(String username, String password) {
    if (username.isEmpty || password.isEmpty) {
      return false;
    }

    if (username.length < 3) {
      return false;
    }

    if (password.length < 6) {
      return false;
    }

    return true;
  }
}
