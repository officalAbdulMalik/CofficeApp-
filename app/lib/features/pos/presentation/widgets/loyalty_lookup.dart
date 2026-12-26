import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/messages.dart';
import '../pos_controller.dart';

/// Find a loyalty member by phone, or show the attached one.
class LoyaltyLookup extends ConsumerStatefulWidget {
  const LoyaltyLookup({super.key});

  @override
  ConsumerState<LoyaltyLookup> createState() => _LoyaltyLookupState();
}

class _LoyaltyLookupState extends ConsumerState<LoyaltyLookup> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _lookUp(String phone) async {
    try {
      await ref.read(posControllerProvider.notifier).lookUp(phone);
    } on ApiException catch (error) {
      if (mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final ticket = ref.watch(posControllerProvider);
    // The next customer mustn't see this one's number.
    ref.listen(posControllerProvider, (before, now) {
      final isNewTicket = now.cart.isEmpty && !(before?.cart.isEmpty ?? true);
      if (now.member != null || isNewTicket) _phone.clear();
    });
    final controller = ref.read(posControllerProvider.notifier);
    final member = ticket.member;
    if (member != null) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.smd.w,
          vertical: AppSpacing.sm.h,
        ),
        decoration: BoxDecoration(
          color: c.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.chipSm.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${member.name} · ${member.maskedPhone}',
                    style: context.text.labelLarge?.copyWith(
                      color: c.onAccentSoft,
                    ),
                  ),
                  Text(
                    member.isNextDrinkFree
                        ? l10n.posMemberNextFree(member.stamps)
                        : l10n.posMemberStamps(member.stamps),
                    style: context.text.bodySmall?.copyWith(
                      color: c.onAccentSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (member.rewards.isNotEmpty)
              Flexible(
                child: FilterChip(
                  label: Text(l10n.posUseReward),
                  selected: ticket.cart.hasReward,
                  onSelected: ticket.cart.hasDrink
                      ? (isOn) => controller.setReward(isUsed: isOn)
                      : null,
                ),
              ),
            IconButton(
              tooltip: l10n.posRemoveMember,
              onPressed: controller.clearMember,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      );
    }
    return TextField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.search,
      onSubmitted: _lookUp,
      decoration: InputDecoration(
        hintText: l10n.posLoyaltyHint,
        errorText: ticket.isLookupMissed ? l10n.posLoyaltyMissed : null,
        suffixIcon: IconButton(
          tooltip: l10n.posLoyaltyFind,
          onPressed: () => _lookUp(_phone.text),
          icon: const Icon(Icons.person_search_outlined),
        ),
      ),
    );
  }
}
