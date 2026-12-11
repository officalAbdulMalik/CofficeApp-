/// How long a ticket has waited in its column (section 9): amber after
/// 4 minutes, red after 7.
enum TicketUrgency {
  onTime,
  slow,
  late;

  static const slowAfter = Duration(minutes: 4);
  static const lateAfter = Duration(minutes: 7);

  static TicketUrgency of(Duration waited) {
    if (waited >= lateAfter) return late;
    if (waited >= slowAfter) return slow;
    return onTime;
  }
}
