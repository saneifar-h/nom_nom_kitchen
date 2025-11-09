import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_model.g.dart';

@JsonSerializable()
class LoginModel extends Equatable {
  final String username;
  final String password;

  const LoginModel({required this.username, required this.password});

  factory LoginModel.fromJson(Map<String, dynamic> json) =>
      _$LoginModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginModelToJson(this);

  @override
  List<Object?> get props => [username, password];
}

@JsonSerializable()
class AuthResponse extends Equatable {
  final String token;
  final String userId;
  final String username;
  final String email;
  final DateTime expiresAt;

  const AuthResponse({
    required this.token,
    required this.userId,
    required this.username,
    required this.email,
    required this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);

  @override
  List<Object?> get props => [token, userId, username, email, expiresAt];
}
