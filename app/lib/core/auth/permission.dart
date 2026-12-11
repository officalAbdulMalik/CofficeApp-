/// Things a signed-in user may do. Screens and router guards check these,
/// never the role directly, so roles can change without touching features.
enum Permission {
  /// Order ahead, rewards, account: the customer app.
  orderAhead,

  /// Barista queue and ticket status changes.
  useStaffQueue,

  /// Counter POS: take counter and table orders.
  useCounterPos,

  /// Mark menu items sold out and switch app ordering On / Busy / Off.
  manageAvailability,

  /// Clock in and out with a staff PIN.
  clockInOut,

  /// Approve refunds and voids with a manager PIN.
  approveRefunds,

  /// Every branch, settings and finance exports.
  manageAllBranches,
}
