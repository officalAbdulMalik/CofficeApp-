/// A reward ready to use at checkout, e.g. a free birthday drink.
final class Reward {
  const Reward({
    required this.id,
    required this.title,
    required this.detail,
    this.expiresAt,
  });

  factory Reward.fromJson(Map<String, Object?> json) => Reward(
    id: json['id']! as int,
    title: json['title']! as String,
    detail: json['detail'] as String? ?? '',
    expiresAt: DateTime.tryParse(
      json['expires_at'] as String? ?? '',
    )?.toLocal(),
  );

  final int id;

  final String title;

  /// "Any size", shown before the expiry date.
  final String detail;
  final DateTime? expiresAt;
}

/// Loyalty state for Home and Rewards (section 7 `GET /me/rewards`).
final class RewardsSummary {
  const RewardsSummary({
    required this.stamps,
    this.goal = 10,
    this.rewards = const [],
    this.inviteCode,
  });

  factory RewardsSummary.fromJson(Map<String, Object?> json) => RewardsSummary(
    stamps: json['stamps']! as int,
    goal: json['goal']! as int,
    rewards: [
      for (final reward in json['rewards']! as List<Object?>)
        Reward.fromJson(reward! as Map<String, Object?>),
    ],
    inviteCode: json['referral_code'] as String?,
  );

  final int stamps;

  /// Stamps per free drink (section 6.7).
  final int goal;
  final List<Reward> rewards;

  /// Friends type this when they join; both get stamps.
  final String? inviteCode;

  int get stampsToGo => (goal - stamps).clamp(0, goal);
}
