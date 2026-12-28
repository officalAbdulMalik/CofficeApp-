import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/phone_format.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/brew_card.dart';
import '../../domain/customer_profile.dart';

/// Avatar initial, name, phone and an Edit link.
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile, required this.onEdit});

  final CustomerProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BrewCard(
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: AppSizes.avatar.r,
              height: AppSizes.avatar.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                profile.initial,
                style: context.text.headlineSmall?.copyWith(
                  color: c.onAccentSoft,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.smd.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: context.text.titleLarge),
                Text(
                  displayFullPhone(
                    context.l10n.signInCountryCode,
                    profile.phone,
                  ),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: Text(context.l10n.accountEdit)),
        ],
      ),
    );
  }
}
