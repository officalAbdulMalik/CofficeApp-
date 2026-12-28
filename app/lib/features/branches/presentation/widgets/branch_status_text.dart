import '../../../../core/models/branch.dart';
import '../../../../l10n/app_localizations.dart';

extension BranchStatusText on Branch {
  /// "Open · ready in about 6 min", "Closed right now" or paused.
  String statusText(AppLocalizations l10n) {
    if (!isOpen) return l10n.homeBranchClosed;
    if (!isTakingAppOrders) return l10n.homeBranchPaused;
    return l10n.homeBranchOpen(waitMinutes);
  }
}
