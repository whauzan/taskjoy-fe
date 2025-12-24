import 'user_model.dart';

class AuthResponseModel {
  final String token;
  final DateTime expiresAt;
  final UserModel user;

  AuthResponseModel({
    required this.token,
    required this.expiresAt,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
