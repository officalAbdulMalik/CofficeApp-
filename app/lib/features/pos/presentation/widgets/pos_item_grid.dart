import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/money_format.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../branches/presentation/branch_providers.dart';
import '../../../menu/domain/menu_item.dart';
import '../../../menu/presentation/widgets/item_kind_icon.dart';
import '../pos_controller.dart';

/// Search and the item tiles of the selected category. Sold-out tiles stay
/// visible but can't be added.
class PosItemGrid extends ConsumerWidget {
  const PosItemGrid({
    super.key,
    required this.menu,
    required this.categoryId,
    required this.query,
    required this.onQuery,
  });

  final Menu menu;
  final String categoryId;
  final String query;
  final ValueChanged<String> onQuery;

  static const _columns = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final branch = ref.watch(selectedBranchProvider);
    final items = query.trim().isEmpty
        ? menu.inCategory(categoryId)
        : menu.search(query);
    return ColoredBox(
      color: context.colors.bgPanel,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: onQuery,
                    decoration: InputDecoration(
                      hintText: l10n.posSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                if (branch != null) ...[
                  SizedBox(width: AppSpacing.sm.w),
                  Chip(label: Text(l10n.posBarWait(branch.waitMinutes))),
                ],
              ],
            ),
            SizedBox(height: AppSpacing.md.h),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _columns,
                  mainAxisSpacing: AppSpacing.smd.h,
                  crossAxisSpacing: AppSpacing.smd.w,
                  mainAxisExtent: AppSizes.posTile.h,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) => _ItemTile(item: items[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final soldOut = item.isSoldOut;
    final flag = soldOut
        ? (l10n.posSoldOut, c.danger)
        : item.isPopular
        ? (l10n.posTopSeller, c.accentText)
        : null;
    return Semantics(
      enabled: !soldOut,
      child: BrewCard(
        padding: EdgeInsets.all(AppSpacing.sm.r),
        onTap: soldOut
            ? null
            : () => ref.read(posControllerProvider.notifier).addItem(item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: soldOut ? c.surfaceMuted : c.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.xs.r),
                ),
                child: Icon(
                  item.kind.icon,
                  color: soldOut ? c.inkDisabled : c.accentText,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge?.copyWith(
                color: soldOut ? c.inkDisabled : c.ink,
              ),
            ),
            Row(
              children: [
                Text(
                  money(item.priceMinor),
                  style: AppTypography.numeric(
                    13,
                  ).copyWith(color: soldOut ? c.inkDisabled : c.ink),
                ),
                if (flag != null)
                  Expanded(
                    child: Text(
                      flag.$1,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(color: flag.$2),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
