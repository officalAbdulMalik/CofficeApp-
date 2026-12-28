import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/field_label.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../data/account_repository.dart';
import '../domain/customer_profile.dart';
import 'account_providers.dart';
import 'widgets/birthday_field.dart';

/// Name on the cup and birthday. The phone number is the sign-in, so it
/// can't change here.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: context.l10n.editProfileTitle),
              Expanded(
                child: switch (ref.watch(customerProfileProvider)) {
                  AsyncValue(:final value?) => _ProfileForm(profile: value),
                  AsyncError() => ErrorState(
                    onRetry: () => ref.invalidate(customerProfileProvider),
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

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final CustomerProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _name = TextEditingController(text: widget.profile.name);
  late DateTime? _birthday = widget.profile.birthday;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final session = ref.read(sessionControllerProvider);
    final sessions = ref.read(sessionControllerProvider.notifier);
    try {
      final saved = await ref
          .read(accountRepositoryProvider)
          .updateProfile(name: _name.text.trim(), birthday: _birthday);
      // Greeting and cup name read from the session; the profile reloads
      // with it.
      if (session != null) await sessions.update(session.renamed(saved.name));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      return showError(context, error);
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    ref.invalidate(customerProfileProvider);
    showMessage(context, context.l10n.commonSaved);
    await Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screen.w,
              vertical: AppSpacing.smd.h,
            ),
            children: [
              FieldLabel(text: l10n.signInNameLabel),
              TextField(
                controller: _name,
                maxLength: 80,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                style: context.text.titleMedium,
                decoration: InputDecoration(
                  counterText: '',
                  errorText: _name.text.trim().isEmpty
                      ? l10n.signInNameError
                      : null,
                ),
              ),
              SizedBox(height: AppSpacing.mdl.h),
              FieldLabel(
                text: l10n.signInBirthdayLabel,
                hint: l10n.signInBirthdayHint,
              ),
              BirthdayField(
                value: _birthday,
                onChanged: (day) => setState(() => _birthday = day),
              ),
            ],
          ),
        ),
        PinnedActionBar(
          child: PrimaryButton(
            label: l10n.commonSave,
            isLoading: _isSaving,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
        ),
      ],
    );
  }
}
