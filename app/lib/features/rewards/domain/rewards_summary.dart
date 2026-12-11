/// A reward ready to use at checkout, e.g. a free birthday drink.
final class Reward {
  const Reward({required this.title, required this.detail, this.expiresAt});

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
  });

  final int stamps;

  /// Stamps per free drink (section 6.7).
  final int goal;
  final List<Reward> rewards;

  int get stampsToGo => (goal - stamps).clamp(0, goal);
}
