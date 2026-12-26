import 'app_role.dart';
import 'permission.dart';

/// The signed-in user. The bearer token is kept separately in `TokenStore`.
final class Session {
  const Session({
    required this.userId,
    required this.displayName,
    required this.role,
    this.branchId,
  });

  factory Session.fromJson(Map<String, Object?> json) => Session(
    userId: json['user_id']! as int,
    displayName: json['display_name']! as String,
    role: AppRole.fromApi(json['role'] as String?),
    branchId: json['branch_id'] as int?,
  );

  final int userId;
  final String displayName;
  final AppRole role;

  /// Where a team member works, or the customer's favourite branch.
  final int? branchId;

  Session renamed(String name) => Session(
    userId: userId,
    displayName: name,
    role: role,
    branchId: branchId,
  );

  bool can(Permission permission) => role.can(permission);

  Map<String, Object?> toJson() => {
    'user_id': userId,
    'display_name': displayName,
    'role': role.name,
    'branch_id': branchId,
  };

  @override
  bool operator ==(Object other) =>
      other is Session &&
      other.userId == userId &&
      other.displayName == displayName &&
      other.role == role &&
      other.branchId == branchId;

  @override
  int get hashCode => Object.hash(userId, displayName, role, branchId);
}
