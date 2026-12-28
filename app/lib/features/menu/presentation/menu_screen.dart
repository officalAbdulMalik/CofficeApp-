import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../branches/presentation/widgets/branch_status_text.dart';
import '../../cart/presentation/widgets/view_cart_bar.dart';
import '../domain/menu_item.dart';
import 'menu_providers.dart';
import 'widgets/category_tabs.dart';
import 'widgets/menu_item_row.dart';

/// Search, 4 category tabs, sold-out items dimmed, sticky cart bar
/// (section 8, screen 4).
class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final _search = TextEditingController();
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen.w,
                  AppSpacing.md.h,
                  AppSpacing.screen.w,
                  AppSpacing.smd.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.navMenu,
                        style: context.text.displayMedium,
                      ),
                    ),
                    SizedBox(height: AppSpacing.smd.h),
                    TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.menuSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: l10n.menuSearchClear,
                                onPressed: _search.clear,
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (menu) {
                  AsyncData(:final value) when value.categories.isEmpty =>
                    EmptyState(
                      icon: Icons.coffee_outlined,
                      title: l10n.menuEmptyTitle,
                      message: l10n.menuEmptyMessage,
                    ),
                  AsyncData(:final value) => _MenuBody(
                    menu: value,
                    query: _search.text,
                    categoryId: value.categoryOrFirst(_categoryId),
                    onCategory: (id) => setState(() => _categoryId = id),
                  ),
                  AsyncError() => ErrorState(onRetry: () => reloadMenu(ref)),
                  _ => Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen.w,
                    ),
                    child: const LoadingSkeleton(itemCount: 5),
                  ),
                },
              ),
              const ViewCartBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuBody extends StatelessWidget {
  const _MenuBody({
    required this.menu,
    required this.query,
    required this.categoryId,
    required this.onCategory,
  });

  final Menu menu;
  final String query;
  final String categoryId;
  final ValueChanged<String> onCategory;

  @override
  Widget build(BuildContext context) {
    final isSearching = query.trim().isNotEmpty;
    final items = isSearching
        ? menu.search(query)
        : menu.inCategory(categoryId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isSearching)
          CategoryTabs(
            categories: menu.categories,
            selectedId: categoryId,
            onSelected: onCategory,
          ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: context.l10n.menuNoResults,
                  message: context.l10n.menuNoResultsHint,
                )
              : CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(child: _BranchLine()),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.screen.w,
                        AppSpacing.sm.h,
                        AppSpacing.screen.w,
                        AppSpacing.lg.h,
                      ),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) => MenuItemRow(
                          item: items[i],
                          onTap: () => context.pushNamed(
                            AppRoutes.menuItem.name,
                            pathParameters: {'itemId': '${items[i].id}'},
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Which branch this menu is for, and whether it takes orders right now.
class _BranchLine extends ConsumerWidget {
  const _BranchLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branch = ref.watch(selectedBranchProvider);
    if (branch == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen.w,
        AppSpacing.smd.h,
        AppSpacing.screen.w,
        0,
      ),
      child: Text(
        '${branch.fullName} · ${branch.statusText(context.l10n)}',
        style: context.text.bodySmall?.copyWith(
          color: branch.isTakingAppOrders ? null : context.colors.danger,
        ),
      ),
    );
  }
}
