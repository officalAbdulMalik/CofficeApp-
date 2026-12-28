import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/money_format.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/brew_card.dart';
import '../../../core/widgets/confirm_sheet.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/field_label.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/primary_button.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../cart/presentation/widgets/cart_totals.dart';
import '../data/day_close_repository.dart';
import '../domain/day_summary.dart';

final daySummaryProvider = FutureProvider.autoDispose<DaySummary?>((ref) async {
  final branchId = ref.watch(currentBranchIdProvider).value;
  if (branchId == null) return null;
  return ref.watch(dayCloseRepositoryProvider).fetchToday(branchId);
});

/// Today's totals and the drawer count (section 9).
class DayCloseScreen extends ConsumerWidget {
  const DayCloseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              SizedBox(height: AppSpacing.md.h),
              Row(
                children: [
                  AppBackButton(
                    onPressed: () => context.goNamed(AppRoutes.staffPos.name),
                  ),
                  SizedBox(width: AppSpacing.smd.w),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.dayTitle,
                        style: context.text.headlineMedium,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: switch (ref.watch(daySummaryProvider)) {
                  AsyncValue(:final value?) => _Day(day: value),
                  AsyncError() => ErrorState(
                    onRetry: () => ref
                      ..invalidate(branchesProvider)
                      ..invalidate(daySummaryProvider),
                  ),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Day extends ConsumerWidget {
  const _Day({required this.day});

  final DaySummary day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListView(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md.h),
      children: [
        BrewCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                DateFormat.yMMMMEEEEd(locale).format(day.date),
                style: context.text.titleSmall,
              ),
              SizedBox(height: AppSpacing.sm.h),
              TotalRow(label: l10n.dayOrders, value: '${day.orderCount}'),
              TotalRow(label: l10n.daySales, value: money(day.salesMinor)),
              TotalRow(label: l10n.dayTips, value: money(day.tipsMinor)),
              TotalRow(label: l10n.dayRefunds, value: money(day.refundsMinor)),
              const Divider(),
              TotalRow(label: l10n.dayCard, value: money(day.cardMinor)),
              TotalRow(label: l10n.dayQr, value: money(day.qrMinor)),
              TotalRow(
                label: l10n.dayCash,
                value: money(day.cashMinor),
                isStrong: true,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.mdl.h),
        if (day.isClosed)
          Text(
            l10n.dayClosed(money(day.countedCashMinor ?? 0)),
            style: context.text.titleMedium,
          )
        else
          _CountForm(day: day),
      ],
    );
  }
}

class _CountForm extends ConsumerStatefulWidget {
  const _CountForm({required this.day});

  final DaySummary day;

  @override
  ConsumerState<_CountForm> createState() => _CountFormState();
}

class _CountFormState extends ConsumerState<_CountForm> {
  final _counted = TextEditingController();
  final _note = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _counted.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _counted.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _close(int counted) async {
    final l10n = context.l10n;
    final branchId = ref.read(currentBranchIdProvider).value;
    if (branchId == null) return;
    final confirmed = await ConfirmSheet.show(
      context,
      title: l10n.dayConfirmTitle,
      message: l10n.dayConfirmMessage,
      confirmLabel: l10n.dayClose,
    );
    if (!confirmed || !mounted) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(dayCloseRepositoryProvider)
          .closeDay(
            branchId,
            countedCashMinor: counted,
            note: _note.text.trim(),
          );
    } on ApiException catch (error) {
      if (mounted) showError(context, error);
    }
    if (!mounted) return;
    // Also after a refusal: a new ticket or another tablet may be why.
    ref.invalidate(daySummaryProvider);
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    final text = _counted.text.trim();
    final counted = text.isEmpty ? null : money.parse(text);
    final openCount = widget.day.openOrderCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(text: l10n.dayCounted, hint: l10n.dayCountedHint),
        TextField(
          controller: _counted,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            errorText: text.isNotEmpty && counted == null
                ? l10n.dayAmountError
                : null,
          ),
        ),
        if (counted != null) ...[
          SizedBox(height: AppSpacing.sm.h),
          _Difference(minor: counted - widget.day.cashMinor),
        ],
        SizedBox(height: AppSpacing.md.h),
        FieldLabel(text: l10n.dayNote, hint: l10n.dayNoteHint),
        TextField(
          controller: _note,
          maxLength: 400,
          decoration: const InputDecoration(counterText: ''),
        ),
        SizedBox(height: AppSpacing.mdl.h),
        if (openCount > 0) ...[
          Text(
            l10n.dayOpenOrders(openCount),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.danger,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
        ],
        PrimaryButton(
          label: l10n.dayClose,
          isLoading: _isSaving,
          onPressed: counted == null || openCount > 0
              ? null
              : () => _close(counted),
        ),
      ],
    );
  }
}

class _Difference extends ConsumerWidget {
  const _Difference({required this.minor});

  /// Counted minus expected.
  final int minor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final money = ref.watch(moneyFormatProvider);
    return Text(
      switch (minor) {
        0 => l10n.dayDifferenceNone,
        > 0 => l10n.dayDifferenceOver(money(minor)),
        _ => l10n.dayDifferenceShort(money(-minor)),
      },
      style: context.text.labelLarge?.copyWith(
        color: minor == 0 ? context.colors.success : context.colors.danger,
      ),
    );
  }
}
