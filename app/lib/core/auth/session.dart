import 'app_role.dart';
import 'permission.dart';

/// The signed-in user. The bearer token is kept separately in `TokenStore`.
final class Session {
  const Session({
    required this.userId,
    required this.displayName,
    required this.role,
  });

  factory Session.fromJson(Map<String, Object?> json) => Session(
    userId: json['user_id']! as int,
    displayName: json['display_name']! as String,
    role: AppRole.fromApi(json['role'] as String?),
  );

  final int userId;
  final String displayName;
  final AppRole role;

  bool can(Permission permission) => role.can(permission);

  Map<String, Object?> toJson() => {
    'user_id': userId,
    'display_name': displayName,
    'role': role.name,
  };

  @override
  bool operator ==(Object other) =>
      other is Session &&
      other.userId == userId &&
      other.displayName == displayName &&
      other.role == role;

  @override
  int get hashCode => Object.hash(userId, displayName, role);
}
