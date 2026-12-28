import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/widgets/content_column.dart';
import '../../../core/widgets/field_label.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/pinned_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/screen_title_bar.dart';
import '../../branches/presentation/branch_providers.dart';
import '../../orders/presentation/order_providers.dart';
import '../data/account_repository.dart';
import 'widgets/settings_group.dart';

/// Call or find a branch, or write to the café, optionally about one order.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key, this.orderId});

  final int? orderId;

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final _message = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _isSending = true);
    try {
      await ref
          .read(accountRepositoryProvider)
          .sendMessage(_message.text.trim(), orderId: widget.orderId);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSending = false);
      return showError(context, error);
    }
    if (!mounted) return;
    setState(() => _isSending = false);
    showMessage(context, context.l10n.helpSent);
    await Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final orderId = widget.orderId;
    final order = orderId == null
        ? null
        : ref.watch(orderByIdProvider(orderId)).value;
    return Scaffold(
      body: SafeArea(
        child: ContentColumn(
          child: Column(
            children: [
              ScreenTitleBar(title: l10n.helpTitle),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen.w,
                    vertical: AppSpacing.smd.h,
                  ),
                  children: [
                    _BranchContacts(branchId: order?.branchId),
                    FieldLabel(
                      text: l10n.helpMessageLabel,
                      hint: order == null
                          ? null
                          : l10n.helpMessageAbout(order.code),
                    ),
                    TextField(
                      controller: _message,
                      minLines: 4,
                      maxLines: 8,
                      maxLength: 1000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.helpMessageHint,
                      ),
                    ),
                  ],
                ),
              ),
              PinnedActionBar(
                child: PrimaryButton(
                  label: l10n.helpSend,
                  isLoading: _isSending,
                  onPressed: _message.text.trim().isEmpty ? null : _send,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Phone and map links where the owner set them: of the branch that made the
/// order, or else the selected one.
class _BranchContacts extends ConsumerWidget {
  const _BranchContacts({this.branchId});

  final int? branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final branches = ref.watch(branchesProvider).value ?? const [];
    final branch =
        branches.where((b) => b.id == branchId).firstOrNull ??
        ref.watch(selectedBranchProvider);
    final phone = branch?.phone;
    final map = Uri.tryParse(branch?.mapUrl ?? '');
    final rows = [
      if (branch != null && phone != null && phone.isNotEmpty)
        SettingsRowData(
          title: l10n.helpCall(branch.fullName),
          subtitle: phone,
          onTap: () => openLink(context, Uri(scheme: 'tel', path: phone)),
        ),
      if (branch != null && map != null && map.hasScheme)
        SettingsRowData(
          title: l10n.helpDirections(branch.fullName),
          subtitle: [?branch.address, branch.hours].join('\n').trim(),
          onTap: () => openLink(context, map),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.lg.h),
      child: SettingsGroup(rows: rows),
    );
  }
}
