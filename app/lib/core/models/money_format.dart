import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../brand/brand_config.dart';

/// Formats integer minor units (ADR-012) in the café's currency.
/// The only place prices become text.
final class MoneyFormat {
  MoneyFormat(String currency)
    : _format = NumberFormat.simpleCurrency(name: currency);

  final NumberFormat _format;

  String call(int minor) {
    final digits = _format.decimalDigits ?? 2;
    var divisor = 1;
    for (var i = 0; i < digits; i++) {
      divisor *= 10;
    }
    return _format.format(minor / divisor);
  }
}

final moneyFormatProvider = Provider<MoneyFormat>(
  (ref) => MoneyFormat(ref.watch(brandConfigProvider).currency),
);
