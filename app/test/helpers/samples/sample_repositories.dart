import 'dart:async';

import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/models/branch.dart';
import 'package:brewline_app/core/network/api_exception.dart';
import 'package:brewline_app/features/account/data/account_repository.dart';
import 'package:brewline_app/features/account/domain/customer_profile.dart';
import 'package:brewline_app/features/auth/data/auth_repository.dart';
import 'package:brewline_app/features/branches/data/branch_repository.dart';
import 'package:brewline_app/features/cart/data/slot_repository.dart';
import 'package:brewline_app/features/cart/domain/pickup.dart';
import 'package:brewline_app/features/day_close/data/day_close_repository.dart';
import 'package:brewline_app/features/day_close/domain/day_summary.dart';
import 'package:brewline_app/features/menu/data/menu_repository.dart';
import 'package:brewline_app/features/menu/domain/menu_item.dart';
import 'package:brewline_app/features/notifications/data/notifications_repository.dart';
import 'package:brewline_app/features/notifications/domain/app_notification.dart';
import 'package:brewline_app/features/rewards/data/loyalty_lookup_repository.dart';
import 'package:brewline_app/features/rewards/data/rewards_repository.dart';
import 'package:brewline_app/features/rewards/domain/rewards_summary.dart';
import 'package:brewline_app/features/shifts/data/shift_repository.dart';

import 'sample_menu.dart';

/// In-memory stand-ins for the API, one per repository. Set `nextError` to
/// make the next change fail.
mixin _CanFail {
  ApiException? nextError;

  void failIfAsked() {
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }
}

/// A value that streams its changes.
final class _Live<T> {
  _Live(this.value);

  T value;
  final _changes = StreamController<T>.broadcast();

  Stream<T> watch() => Stream.multi((listener) {
    final sub = _changes.stream.listen(listener.add);
    listener
      ..onCancel = sub.cancel
      ..add(value);
  });

  void set(T next) {
    value = next;
    _changes.add(next);
  }
}

final class SampleAuthRepository with _CanFail implements AuthRepository {
  static const devCode = '1234';
  static const customerPhone = '3001234567';
  static const staffPhone = '3000000000';

  final requestedPhones = <String>[];
  bool isSignedOut = false;

  @override
  Future<void> requestCode(String phone) async {
    failIfAsked();
    requestedPhones.add(phone);
  }

  @override
  Future<VerifiedUser> verifyCode(String phone, String code) async {
    failIfAsked();
    if (code != devCode) throw const InvalidCodeException();
    final isStaff = phone == staffPhone;
    return (
      session: isStaff
          ? const Session(
              userId: 2,
              displayName: 'Nida',
              role: AppRole.staff,
              branchId: 1,
            )
          : const Session(
              userId: 1,
              displayName: 'Sara',
              role: AppRole.customer,
            ),
      token: isStaff ? 'dev-staff' : 'dev-customer',
      isNewUser: !isStaff && phone != customerPhone,
    );
  }

  @override
  Future<Session> fetchSession() async =>
      const Session(userId: 1, displayName: 'Sara', role: AppRole.customer);

  @override
  Future<void> signOut() async => isSignedOut = true;
}

final class SampleAccountRepository with _CanFail implements AccountRepository {
  CustomerProfile profile = const CustomerProfile(
    name: 'Sara Khan',
    phone: '+92 300 1234567',
  );
  String? inviteCode;
  final messages = <({String text, int? orderId})>[];
  bool isDeleted = false;

  @override
  Future<CustomerProfile> fetchProfile() async => profile;

  @override
  Future<CustomerProfile> updateProfile({
    String? name,
    DateTime? birthday,
    int? favouriteBranchId,
    bool? isOrderNotificationsOn,
    String? inviteCode,
  }) async {
    failIfAsked();
    this.inviteCode = inviteCode;
    return profile = profile.copyWith(
      name: name,
      birthday: birthday,
      favouriteBranchId: favouriteBranchId,
      isOrderNotificationsOn: isOrderNotificationsOn,
    );
  }

  @override
  Future<void> sendMessage(String message, {int? orderId}) async {
    failIfAsked();
    messages.add((text: message, orderId: orderId));
  }

  @override
  Future<void> deleteAccount() async {
    failIfAsked();
    isDeleted = true;
  }
}

final class SampleBranchRepository with _CanFail implements BranchRepository {
  SampleBranchRepository([List<Branch> branches = sampleBranches])
    : _branches = _Live(branches);

  static const sampleBranches = [
    Branch(
      id: 1,
      name: 'Ember',
      area: 'Saddar',
      isOpen: true,
      waitMinutes: 6,
      address: '12 Zaibunnisa Street',
      phone: '021 1234567',
      mapUrl: 'https://maps.example.com/saddar',
    ),
    Branch(
      id: 2,
      name: 'Ember',
      area: 'University Rd',
      isOpen: true,
      waitMinutes: 9,
    ),
  ];

  final _Live<List<Branch>> _branches;

  @override
  Stream<List<Branch>> watchBranches() => _branches.watch();

  @override
  Future<void> setOrderingMode(int branchId, AppOrderingMode mode) async {
    failIfAsked();
    _branches.set([
      for (final b in _branches.value)
        b.id == branchId ? b.copyWith(orderingMode: mode) : b,
    ]);
  }
}

/// Five-minute slots; every third one is full.
final class SampleSlotRepository implements SlotRepository {
  SampleSlotRepository(this._first);

  final DateTime _first;

  @override
  Future<List<PickupSlot>> fetchSlots(int branchId) async => [
    for (var i = 0; i < 6; i++)
      PickupSlot(
        start: _first.add(Duration(minutes: 5 * i)),
        isFull: i % 3 == 1,
      ),
  ];
}

final class SampleMenuRepository with _CanFail implements MenuRepository {
  SampleMenuRepository({Menu menu = SampleMenu.menu}) : _menu = _Live(menu);

  final _Live<Menu> _menu;
  final watched = <({int branchId, MenuChannel channel})>[];

  @override
  Stream<Menu> watchMenu({
    required int branchId,
    required MenuChannel channel,
  }) {
    watched.add((branchId: branchId, channel: channel));
    return _menu.watch();
  }

  @override
  Future<void> setSoldOut(
    int itemId, {
    required int branchId,
    required bool isSoldOut,
  }) async {
    failIfAsked();
    _menu.set(
      Menu(
        categories: _menu.value.categories,
        items: [
          for (final item in _menu.value.items)
            item.id == itemId ? item.copyWith(isSoldOut: isSoldOut) : item,
        ],
      ),
    );
  }
}

/// Sara's loyalty: 7 of 10 stamps and a birthday drink.
final class SampleRewardsRepository implements RewardsRepository {
  const SampleRewardsRepository(this._now);

  final DateTime _now;

  @override
  Stream<RewardsSummary> watchSummary() => Stream.value(
    RewardsSummary(
      stamps: 7,
      inviteCode: 'SARA22',
      rewards: [
        Reward(
          id: 5,
          title: 'Free birthday drink',
          detail: 'Any size',
          expiresAt: _now.add(const Duration(days: 7)),
        ),
      ],
    ),
  );
}

final class SampleLoyaltyLookupRepository
    with _CanFail
    implements LoyaltyLookupRepository {
  static const _members = {
    '3001234567': LoyaltyMember(
      id: 1,
      name: 'Sara K.',
      maskedPhone: '0300 •••• 567',
      stamps: 7,
      rewards: [Reward(id: 5, title: 'Free birthday drink', detail: '')],
    ),
    '3004561812': LoyaltyMember(
      id: 9,
      name: 'Usman K.',
      maskedPhone: '0300 •••• 812',
      stamps: 9,
    ),
  };

  @override
  Future<LoyaltyMember?> findByPhone(String digits) async {
    failIfAsked();
    return _members[digits.startsWith('0') ? digits.substring(1) : digits];
  }
}

final class SampleNotificationsRepository implements NotificationsRepository {
  SampleNotificationsRepository(DateTime now)
    : _messages = _Live([
        AppNotification(
          id: 2,
          title: 'Order A-214 is ready',
          body: 'It’s on shelf B14.',
          createdAt: now,
          orderId: 214,
        ),
        AppNotification(
          id: 1,
          title: 'You have a free drink',
          body: 'Use it on your next order.',
          createdAt: now.subtract(const Duration(days: 2)),
          isRead: true,
        ),
      ]);

  final _Live<List<AppNotification>> _messages;

  @override
  Stream<List<AppNotification>> watchNotifications() => _messages.watch();

  void receive(AppNotification message) =>
      _messages.set([message, ..._messages.value]);

  @override
  Future<void> markAllRead() async => _messages.set([
    for (final m in _messages.value)
      AppNotification(
        id: m.id,
        title: m.title,
        body: m.body,
        createdAt: m.createdAt,
        orderId: m.orderId,
        isRead: true,
      ),
  ]);
}

final class SampleShiftRepository with _CanFail implements ShiftRepository {
  static const pin = '1234';

  final clocked = <ClockType>[];

  @override
  Future<ClockResult> clock(
    ClockType type, {
    required String pin,
    required int branchId,
  }) async {
    failIfAsked();
    if (pin != SampleShiftRepository.pin) {
      throw const ValidationException({
        'pin': ['Unknown PIN'],
      });
    }
    clocked.add(type);
    return (name: 'Nida', at: DateTime(2026, 12, 11, 7, 58));
  }

  @override
  Future<List<Shift>> fetchMyShifts() async => [
    (date: DateTime(2026, 12, 12), starts: '08:00', ends: '16:00'),
  ];
}

final class SampleDayCloseRepository
    with _CanFail
    implements DayCloseRepository {
  DaySummary day = DaySummary(
    date: DateTime(2026, 12, 11),
    orderCount: 42,
    salesMinor: 21400,
    tipsMinor: 900,
    refundsMinor: 480,
    cashMinor: 8200,
    cardMinor: 11000,
    qrMinor: 3100,
    openOrderCount: 0,
  );

  @override
  Future<DaySummary> fetchToday(int branchId) async => day;

  @override
  Future<DaySummary> closeDay(
    int branchId, {
    required int countedCashMinor,
    String? note,
  }) async {
    failIfAsked();
    return day = DaySummary(
      date: day.date,
      orderCount: day.orderCount,
      salesMinor: day.salesMinor,
      tipsMinor: day.tipsMinor,
      refundsMinor: day.refundsMinor,
      cashMinor: day.cashMinor,
      cardMinor: day.cardMinor,
      qrMinor: day.qrMinor,
      openOrderCount: 0,
      isClosed: true,
      countedCashMinor: countedCashMinor,
    );
  }
}
