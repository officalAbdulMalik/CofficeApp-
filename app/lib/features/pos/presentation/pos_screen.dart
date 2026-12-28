import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/brand/brand_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palettes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../menu/presentation/menu_providers.dart';
import 'widgets/pos_item_grid.dart';
import 'widgets/pos_order_panel.dart';
import 'widgets/pos_rail.dart';

/// Counter POS on the tablet: category rail, item grid and the order panel
/// with loyalty, tip and pay (section 9). Drawn in the light palette, like
/// the design, while the bar queue stays dark.
class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  String? _categoryId;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final brand = ref.watch(brandConfigProvider);
    final menu = ref.watch(menuProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark status bar icons: this screen is light, the staff theme dark.
      value: SystemUiOverlayStyle.dark,
      child: Theme(
        data: AppTheme.build(
          AppPalettes.branded(AppThemeId.light, accent: brand.accentColor),
        ),
        child: Builder(
          builder: (context) => Scaffold(
            body: SafeArea(
              child: switch (menu) {
                AsyncData(:final value) when value.categories.isEmpty =>
                  EmptyState(
                    icon: Icons.coffee_outlined,
                    title: context.l10n.menuEmptyTitle,
                    actionLabel: context.l10n.staffOpenQueue,
                    onAction: () => context.goNamed(AppRoutes.staffQueue.name),
                  ),
                AsyncData(:final value) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: AppSizes.posRail.w,
                      child: PosRail(
                        categories: value.categories,
                        selectedId: value.categoryOrFirst(_categoryId),
                        onSelected: (id) => setState(() {
                          _categoryId = id;
                          _query = '';
                        }),
                      ),
                    ),
                    Expanded(
                      child: PosItemGrid(
                        menu: value,
                        categoryId: value.categoryOrFirst(_categoryId),
                        query: _query,
                        onQuery: (q) => setState(() => _query = q),
                      ),
                    ),
                    SizedBox(
                      width: AppSizes.posPanel.w,
                      child: const PosOrderPanel(),
                    ),
                  ],
                ),
                AsyncError() => ErrorState(onRetry: () => reloadMenu(ref)),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ),
      ),
    );
  }
}
