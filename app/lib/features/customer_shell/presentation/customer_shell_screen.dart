import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/bottom_nav.dart';

/// Hosts the customer tabs (Home, Menu, Orders, Account). Each tab keeps its
/// own navigation stack and scroll position (section 14.4).
class CustomerShellScreen extends StatelessWidget {
  const CustomerShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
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
