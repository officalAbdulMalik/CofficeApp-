import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../menu/presentation/menu_providers.dart';
import '../../menu/presentation/widgets/menu_item_row.dart';
import '../../notifications/presentation/widgets/inbox_button.dart';
import '../../orders/presentation/order_providers.dart';
import 'widgets/branch_card.dart';
import 'widgets/stamps_card.dart';
import 'widgets/usual_card.dart';

/// Greeting, branch and wait, "Your usual", stamps and 2 popular items
/// (section 8, screen 3).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final usual = ref.watch(usualOrderProvider);
    final hour = DateTime.now().hour;
    final name = session?.displayName;
    final hasName = name != null && name.isNotEmpty;
    final period = switch (hour) {
      < 12 => 'morning',
      < 17 => 'afternoon',
      _ => 'evening',
    };
    final greeting = !hasName
        ? l10n.homeGreetingGuest(period)
        : l10n.homeGreeting(period, name);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen.w,
              AppSpacing.md.h,
              AppSpacing.screen.w,
              AppSpacing.lg.h,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      greeting,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.inkMuted,
                      ),
                    ),
                  ),
                  if (session != null) const InboxButton(),
                ],
              ),
              Semantics(
                header: true,
                child: Text(l10n.homeTitle, style: context.text.displaySmall),
              ),
              SizedBox(height: AppSpacing.md.h),
              const BranchCard(),
              if (usual != null) ...[
                SizedBox(height: AppSpacing.smd.h),
                UsualCard(order: usual),
              ],
              SizedBox(height: AppSpacing.smd.h),
              const StampsCard(),
              SizedBox(height: AppSpacing.lg.h),
              _PopularHeader(),
              const _PopularList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopularHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(l10n.homePopular, style: context.text.headlineSmall),
          ),
        ),
        TextButton(
          onPressed: () => context.goNamed(AppRoutes.menu.name),
          child: Text(l10n.homeFullMenu),
        ),
      ],
    );
  }
}

class _PopularList extends ConsumerWidget {
  const _PopularList();

  static const _count = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    return switch (menu) {
      AsyncData(:final value) => Column(
        children: [
          for (final item in value.popular.take(_count))
            MenuItemRow(
              item: item,
              onTap: () => _open(context, item.id),
              trailing: IconButton.outlined(
                tooltip: context.l10n.homeAddItem(item.name),
                onPressed: () => _open(context, item.id),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
        ],
      ),
      AsyncError() => ErrorState(onRetry: () => reloadMenu(ref)),
      _ => const LoadingSkeleton(itemCount: _count),
    };
  }

  void _open(BuildContext context, int itemId) => context.pushNamed(
    AppRoutes.menuItem.name,
    pathParameters: {'itemId': '$itemId'},
  );
}
