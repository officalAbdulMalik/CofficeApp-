import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/context_ext.dart';
import '../../../../core/widgets/sheet_body.dart';
import '../branch_providers.dart';
import 'branch_status_text.dart';

/// Lists every branch with its open state and wait.
class BranchPickerSheet extends ConsumerWidget {
  const BranchPickerSheet({super.key});

  /// Resolves to the picked branch id, or null when closed.
  static Future<int?> show(BuildContext context) =>
      SheetBody.show<int>(context, (_) => const BranchPickerSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final branches = ref.watch(branchesProvider).value ?? const [];
    return SheetBody(
      title: l10n.homePickBranch,
      children: [
        RadioGroup<int>(
          groupValue: ref.watch(selectedBranchProvider)?.id,
          onChanged: (id) => Navigator.pop(context, id),
          child: Column(
            children: [
              for (final branch in branches)
                RadioListTile<int>(
                  value: branch.id,
                  toggleable: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(branch.fullName),
                  subtitle: Text(
                    [?branch.address, branch.statusText(l10n)].join('\n'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
