import 'dart:math';

/// One key per attempt to place an order (section 6.10). Retrying the same
/// order reuses the key, so a tap after a lost reply can't order twice;
/// changing the order gets a new one.
class IdempotencyKey {
  static final _random = Random.secure();

  String? _key;
  String? _signature;

  String forOrder(String signature) {
    if (_key == null || signature != _signature) {
      _signature = signature;
      _key = [
        for (var i = 0; i < 16; i++)
          _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
    }
    return _key!;
  }

  /// Call once the order went through.
  void clear() => _key = _signature = null;
}
