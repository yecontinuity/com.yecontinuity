// lib/ui/feature/auth/models/register_request.dart

/// Data collected by the multi-step register flow.
class RegisterRequest {
  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    this.nickname,
    required this.email,
    required this.password,
    required this.countryCode,
  });

  final String firstName;
  final String lastName;

  /// Optional alternative name shown in chats.
  final String? nickname;
  final String email;
  final String password;

  /// ISO 3166-1 alpha-2, e.g. "PT".
  final String countryCode;
}
