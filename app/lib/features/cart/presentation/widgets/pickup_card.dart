import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/branch.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/option_chip_group.dart';
import '../../domain/pickup.dart';
import '../checkout_controller.dart';

/// Pickup defaults to ASAP; time slots appear only after "Change", and full
/// slots stay visible but disabled (section 4 UX rules).
class PickupCard extends ConsumerStatefulWidget {
  const PickupCard({
    super.key,
    required this.branch,
    required this.choice,
    required this.onChanged,
  });

  final Branch branch;
  final PickupChoice choice;
  final ValueChanged<PickupChoice> onChanged;

  @override
  ConsumerState<PickupCard> createState() => _PickupCardState();
}

class _PickupCardState extends ConsumerState<PickupCard> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final branch = widget.branch;
    final time = DateFormat.jm(Localizations.localeOf(context).toLanguageTag());
    final summary = switch (widget.choice) {
      PickupAsap() => l10n.cartPickupAsap(branch.waitMinutes),
      PickupAt(:final slot) => l10n.cartPickupAt(time.format(slot.start)),
    };
    return BrewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cartPickupAtBranch(branch.fullName),
                      style: context.text.bodySmall,
                    ),
                    Text(summary, style: context.text.titleSmall),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _isOpen = !_isOpen),
                child: Text(_isOpen ? l10n.cartDone : l10n.cartChange),
              ),
            ],
          ),
          // Only ASAP moves with the queue: a picked time is kept.
          if (branch.orderingMode == AppOrderingMode.busy &&
              widget.choice is PickupAsap)
            Text(
              l10n.cartBusyNote,
              style: context.text.bodySmall?.copyWith(color: c.accentText),
            ),
          if (_isOpen) ...[
            SizedBox(height: AppSpacing.smd.h),
            _SlotGrid(choice: widget.choice, onChanged: widget.onChanged),
          ],
        ],
      ),
    );
  }
}

class _SlotGrid extends ConsumerWidget {
  const _SlotGrid({required this.choice, required this.onChanged});

  final PickupChoice choice;
  final ValueChanged<PickupChoice> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final slots = ref.watch(pickupSlotsProvider);
    final time = DateFormat.jm(Localizations.localeOf(context).toLanguageTag());
    return switch (slots) {
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OptionChipGroup<PickupSlot?>(
            style: OptionChipStyle.solid,
            selected: switch (choice) {
              PickupAsap() => null,
              PickupAt(:final slot) => slot,
            },
            onChanged: (slot) =>
                onChanged(slot == null ? const PickupAsap() : PickupAt(slot)),
            options: [
              OptionChip(value: null, label: l10n.cartSlotAsap),
              for (final slot in value)
                OptionChip(
                  value: slot,
                  label: time.format(slot.start),
                  sublabel: slot.isFull ? l10n.cartSlotFull : null,
                  isEnabled: !slot.isFull,
                ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(l10n.cartSlotsHint, style: context.text.bodySmall),
        ],
      ),
      AsyncError() => Text(l10n.cartSlotsError, style: context.text.bodySmall),
      _ => const LoadingSkeleton(itemCount: 1),
    };
  }
}
