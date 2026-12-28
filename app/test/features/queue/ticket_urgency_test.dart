import 'package:brewline_app/features/queue/domain/ticket_urgency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('amber after 4 minutes, red after 7', () {
    expect(
      TicketUrgency.of(const Duration(minutes: 3, seconds: 59)),
      TicketUrgency.onTime,
    );
    expect(TicketUrgency.of(const Duration(minutes: 4)), TicketUrgency.slow);
    expect(
      TicketUrgency.of(const Duration(minutes: 6, seconds: 59)),
      TicketUrgency.slow,
    );
    expect(TicketUrgency.of(const Duration(minutes: 7)), TicketUrgency.late);
  });
}
