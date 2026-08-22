import 'user_model.dart';

class AuthResponse {
  final String token;
  final String tokenType;
  final User user;

  AuthResponse({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      tokenType: json['tokenType'] ?? 'Bearer',
      user: User.fromJson(json),
    );
  }
}
