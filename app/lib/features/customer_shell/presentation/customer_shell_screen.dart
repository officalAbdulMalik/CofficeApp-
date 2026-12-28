import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/bottom_nav.dart';
import '../../../core/widgets/messages.dart';
import '../../notifications/presentation/notification_providers.dart';

/// Hosts the customer tabs (Home, Menu, Orders, Account). Each tab keeps its
/// own navigation stack and scroll position (section 14.4).
class CustomerShellScreen extends ConsumerWidget {
  const CustomerShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Says "Order A-214 is ready" wherever the customer is in the app.
  void _announceNew(BuildContext context, WidgetRef ref) => ref.listen(
    notificationsProvider,
    (before, now) {
      final known = before?.value?.map((n) => n.id).toSet();
      // The first load is history, not news.
      if (known == null) return;
      final justNow = DateTime.now().subtract(const Duration(minutes: 2));
      final news = (now.value ?? const []).where(
        (n) =>
            !n.isRead && !known.contains(n.id) && n.createdAt.isAfter(justNow),
      );
      if (news.isNotEmpty) showMessage(context, news.first.title);
    },
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _announceNew(context, ref);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNav(
        currentIndex: navigationShell.currentIndex,
        // Tapping the active tab again returns it to its first screen.
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
