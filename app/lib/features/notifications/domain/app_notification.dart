/// A message in the customer's inbox: order ready, a reward, an offer.
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, Object?> json) =>
      AppNotification(
        id: json['id']! as int,
        title: json['title']! as String,
        body: json['body'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at']! as String).toLocal(),
        orderId: json['order_id'] as int?,
        isRead: json['is_read']! as bool,
      );

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Order to open when tapped.
  final int? orderId;
  final bool isRead;
}
