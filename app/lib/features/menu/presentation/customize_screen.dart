import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/models/money_format.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/option_chip_group.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../cart/domain/cart.dart';
import '../../cart/presentation/cart_controller.dart';
import '../domain/menu_item.dart';
import 'menu_providers.dart';
import 'widgets/extras_row.dart';
import 'widgets/item_kind_icon.dart';

/// Size and milk up front, extras behind "Add", qty and "Add to cart"
/// (section 8, screen 5).
class CustomizeScreen extends ConsumerWidget {
  const CustomizeScreen({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider);
    final body = switch (menu) {
      AsyncData(:final value) => switch (value.itemById(itemId)) {
        final MenuItem item => _Customizer(key: ValueKey(item.id), item: item),
        null => EmptyState(
          icon: Icons.no_food_outlined,
          title: context.l10n.customizeNotFound,
        ),
      },
      AsyncError() => ErrorState(onRetry: () => reloadMenu(ref)),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return Scaffold(body: ContentColumn(child: body));
  }
}

class _Customizer extends ConsumerStatefulWidget {
  const _Customizer({super.key, required this.item});

  final MenuItem item;

  @override
  ConsumerState<_Customizer> createState() => _CustomizerState();
}

class _CustomizerState extends ConsumerState<_Customizer> {
  late final Map<String, OptionChoice> _primary = {
    for (final g in widget.item.primaryGroups) g.id: g.defaultChoice,
  };
  final Map<String, List<OptionChoice>> _extras = {};
  int _qty = 1;

  CartLine get _line => CartLine.fromItem(
    widget.item,
    choices: [
      ..._primary.values,
      for (final picked in _extras.values) ...picked,
    ],
    qty: _qty,
  );

  void _add() {
    ref.read(cartControllerProvider.notifier).add(_line);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = context.l10n;
    Navigator.maybePop(context);
    // The snack bar can cover the View cart bar, so it offers the same step.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // By default one with an action stays until it is closed.
          persist: false,
          content: Text(l10n.customizeAdded(widget.item.name)),
          action: SnackBarAction(
            label: l10n.customizeViewCart,
            onPressed: () => router.goNamed(AppRoutes.cart.name),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final money = ref.watch(moneyFormatProvider);
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Hero(item: item)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen.w,
                  AppSpacing.mdl.h,
                  AppSpacing.screen.w,
                  AppSpacing.lg.h,
                ),
                sliver: SliverList.list(
                  children: [
                    Text(item.name, style: context.text.displaySmall),
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      item.longDescription ?? item.description,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.inkMuted,
                      ),
                    ),
                    for (final group in item.primaryGroups) ...[
                      SizedBox(height: AppSpacing.mdl.h),
                      Text(group.name, style: context.text.titleSmall),
                      SizedBox(height: AppSpacing.sm.h),
                      OptionChipGroup<OptionChoice>(
                        selected: _primary[group.id],
                        onChanged: (c) =>
                            setState(() => _primary[group.id] = c),
                        options: [
                          for (final choice in group.choices)
                            OptionChip(
                              value: choice,
                              label: choice.name,
                              sublabel: _sublabel(context, choice, money),
                            ),
                        ],
                      ),
                    ],
                    for (final group in item.extraGroups) ...[
                      SizedBox(height: AppSpacing.mdl.h),
                      ExtrasRow(
                        group: group,
                        selected: _extras[group.id] ?? const [],
                        onChanged: (picked) =>
                            setState(() => _extras[group.id] = picked),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        _AddBar(
          qty: _qty,
          total: money(_line.totalMinor),
          onQty: (q) => setState(() => _qty = q),
          onAdd: item.isSoldOut ? null : _add,
        ),
      ],
    );
  }

  /// "12 oz", "Free" or "+$0.60".
  static String? _sublabel(
    BuildContext context,
    OptionChoice choice,
    MoneyFormat money,
  ) {
    final detail = choice.detail;
    if (detail != null) return detail;
    final delta = choice.priceDeltaMinor;
    if (delta > 0) return context.l10n.customizePriceDelta(money(delta));
    if (delta < 0) return money(delta);
    return context.l10n.customizeFree;
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: AppSizes.itemHero.h + MediaQuery.paddingOf(context).top,
      color: c.accentSoft,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Center(
              child: Icon(
                item.kind.icon,
                size: AppSizes.heroArtIcon.r,
                color: c.accentText,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.md.r),
              child: const AppBackButton(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddBar extends StatelessWidget {
  const _AddBar({
    required this.qty,
    required this.total,
    required this.onQty,
    required this.onAdd,
  });

  final int qty;
  final String total;
  final ValueChanged<int> onQty;

  /// Null while the item is sold out.
  final VoidCallback? onAdd;

  static const _maxQty = 20;

  @override
  Widget build(BuildContext context) {
    final stepper = QtyStepper(value: qty, max: _maxQty, onChanged: onQty);
    final button = PrimaryButton(
      label: onAdd == null
          ? context.l10n.menuSoldOutToday
          : context.l10n.customizeAddToCart,
      trailing: total,
      onPressed: onAdd,
    );
    // At very large text the stepper and the priced button no longer fit
    // side by side, so they stack.
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >= AppSizes.stackTextScale;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: AppSpacing.md.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen.w,
            AppSpacing.smd.h,
            AppSpacing.screen.w,
            0,
          ),
          child: isLargeText
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: stepper,
                    ),
                    SizedBox(height: AppSpacing.sm.h),
                    button,
                  ],
                )
              : Row(
                  children: [
                    stepper,
                    SizedBox(width: AppSpacing.smd.w),
                    Expanded(child: button),
                  ],
                ),
        ),
      ),
    );
  }
}
