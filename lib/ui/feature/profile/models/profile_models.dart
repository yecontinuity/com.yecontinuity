// lib/ui/feature/profile/models/profile_models.dart
import 'package:material_ui/material_ui.dart';

class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    this.nickname,
    required this.email,
    this.photoUrl,
    this.points = 0,
  });

  final String firstName;
  final String lastName;
  final String? nickname;
  final String email;

  /// Optional. When null (or when it fails to load) the initials are shown.
  final String? photoUrl;

  /// Reputation points. Drives the quality level.
  final int points;

  // ASSUMED JSON keys: adjust to your API.
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      nickname: json['nickname'] as String?,
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      points: (json['points'] as num?)?.toInt() ?? 0,
    );
  }

  String get fullName => '$firstName $lastName'.trim();

  /// Chat nickname when set, otherwise the full name.
  String get displayName {
    final nick = nickname?.trim();
    return (nick != null && nick.isNotEmpty) ? nick : fullName;
  }

  /// First letter of the first name + first letter of the last name.
  /// A single name gives a single letter.
  String get initials {
    final parts = fullName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  TrustLevel get level => TrustLevel.fromPoints(points);
}

/// Quality / trust level. Grows with the points the user earns.
/// Thresholds are examples: adjust them to your real rules.
enum TrustLevel {
  newcomer('Novo', 0, Icons.eco_outlined, Color(0xFF4CAF7A)),
  bronze('Bronze', 100, Icons.workspace_premium, Color(0xFFCD7F32)),
  silver('Prata', 300, Icons.workspace_premium, Color(0xFF9AA5B1)),
  gold('Ouro', 600, Icons.workspace_premium, Color(0xFFE0A800)),
  platinum('Platina', 1000, Icons.diamond_outlined, Color(0xFF3FA7A0));

  const TrustLevel(this.label, this.minPoints, this.icon, this.color);

  final String label;
  final int minPoints;
  final IconData icon;
  final Color color;

  static TrustLevel fromPoints(int points) =>
      values.lastWhere((l) => points >= l.minPoints);

  TrustLevel? get next => index + 1 < values.length ? values[index + 1] : null;

  /// Progress (0..1) towards the next level.
  double progress(int points) {
    final n = next;
    if (n == null) return 1;
    final span = n.minPoints - minPoints;
    return ((points - minPoints) / span).clamp(0.0, 1.0);
  }
}
