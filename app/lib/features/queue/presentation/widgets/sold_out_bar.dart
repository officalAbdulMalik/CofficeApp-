import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/messages.dart';
import '../../../branches/presentation/branch_providers.dart';
import '../../../menu/data/menu_repository.dart';
import '../../../menu/domain/menu_item.dart';
import '../../../menu/presentation/menu_providers.dart';

/// Chips of sold-out items (tap to bring one back) and a picker to mark
/// another item sold out (section 9).
class SoldOutBar extends ConsumerWidget {
  const SoldOutBar({super.key});

  Future<void> _pick(BuildContext context, WidgetRef ref, Menu menu) async {
    final available = menu.items.where((i) => !i.isSoldOut).toList();
    final picked = await showModalBottomSheet<MenuItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
              child: Text(
                context.l10n.queueMarkSoldOutTitle,
                style: context.text.headlineMedium,
              ),
            ),
            for (final item in available)
              ListTile(
                title: Text(item.name),
                onTap: () => Navigator.pop(context, item),
              ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) {
      await _setSoldOut(context, ref, picked, isSoldOut: true);
    }
  }

  Future<void> _setSoldOut(
    BuildContext context,
    WidgetRef ref,
    MenuItem item, {
    required bool isSoldOut,
  }) async {
    final branchId = ref.read(currentBranchIdProvider).value;
    if (branchId == null) return;
    try {
      await ref
          .read(menuRepositoryProvider)
          .setSoldOut(item.id, branchId: branchId, isSoldOut: isSoldOut);
    } on ApiException catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider).value;
    if (menu == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final c = context.colors;
    final soldOut = menu.items.where((i) => i.isSoldOut);
    return Wrap(
      spacing: AppSpacing.sm.w,
      runSpacing: AppSpacing.sm.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.queueSoldOut, style: context.text.labelMedium),
        for (final item in soldOut)
          InputChip(
            label: Text(item.name),
            backgroundColor: c.dangerSoft,
            labelStyle: context.text.labelMedium?.copyWith(color: c.danger),
            deleteIconColor: c.danger,
            onDeleted: () => _setSoldOut(context, ref, item, isSoldOut: false),
            deleteButtonTooltipMessage: l10n.queueBackInStock(item.name),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded),
          label: Text(l10n.queueMarkSoldOut),
          onPressed: () => _pick(context, ref, menu),
        ),
      ],
    );
  }
}
