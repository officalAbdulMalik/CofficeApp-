import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/api_client.dart';
import '../domain/rewards_summary.dart';

/// A loyalty member found by phone at the counter.
final class LoyaltyMember {
  const LoyaltyMember({
    required this.id,
    required this.name,
    required this.maskedPhone,
    required this.stamps,
    this.goal = 10,
    this.rewards = const [],
  });

  factory LoyaltyMember.fromJson(Map<String, Object?> json) => LoyaltyMember(
    id: json['id']! as int,
    name: json['name']! as String,
    maskedPhone: json['masked_phone']! as String,
    stamps: json['stamps']! as int,
    goal: json['goal']! as int,
    rewards: [
      for (final reward in json['rewards']! as List<Object?>)
        Reward.fromJson(reward! as Map<String, Object?>),
    ],
  );

  final int id;

  /// "Usman K."
  final String name;

  /// "0300 •••• 812"
  final String maskedPhone;
  final int stamps;
  final int goal;

  /// Free drinks ready to use now.
  final List<Reward> rewards;

  /// The next drink fills the card.
  bool get isNextDrinkFree => stamps >= goal - 1;
}

/// Counter loyalty lookup by phone (section 9).
abstract interface class LoyaltyLookupRepository {
  /// Null when nobody has that number.
  Future<LoyaltyMember?> findByPhone(String digits);
}

final class ApiLoyaltyLookupRepository implements LoyaltyLookupRepository {
  const ApiLoyaltyLookupRepository(this._dio);

  final Dio _dio;

  @override
  Future<LoyaltyMember?> findByPhone(String digits) => apiCall(() async {
    final response = await _dio.get<Map<String, Object?>>(
      '/staff/members',
      queryParameters: {'phone': digits},
    );
    final member = response.data!['member'];
    return member is Map<String, Object?>
        ? LoyaltyMember.fromJson(member)
        : null;
  });
}

final loyaltyLookupRepositoryProvider = Provider<LoyaltyLookupRepository>(
  (ref) => ApiLoyaltyLookupRepository(ref.watch(apiClientProvider)),
);
