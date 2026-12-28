import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../brand/brand_config.dart';
import '../storage/key_value_store.dart';
import '../storage/storage_keys.dart';

/// Formats integer minor units (ADR-012) in the café's currency.
/// The only place prices become text.
final class MoneyFormat {
  MoneyFormat(String currency) : _format = _formatFor(currency);

  final NumberFormat _format;

  /// Currencies whose decimals intl counts differently from the server
  /// (`currencyDigits` in backend/src/domain/money.js). They must agree, or
  /// Rs 480 shows as Rs 4.80.
  static const _serverDigits = {
    'COP': 0,
    'HUF': 0,
    'IDR': 0,
    'PKR': 0,
    'RSD': 2,
  };

  static NumberFormat _formatFor(String currency) {
    final digits = _serverDigits[currency];
    final format = NumberFormat.simpleCurrency(
      name: currency,
      decimalDigits: digits,
    );
    final symbol = format.currencySymbol;
    if (!symbol.contains(RegExp(r'[A-Za-z]$'))) return format;
    // "Rs 480", not "Rs480".
    return NumberFormat.currency(
      name: currency,
      symbol: '$symbol\u00A0',
      decimalDigits: digits,
    );
  }

  String call(int minor) => _format.format(minor / _unit);

  /// Minor units from what someone typed, e.g. "1,250" or "12.50". Null when
  /// it isn't an amount.
  int? parse(String text) {
    final amount = double.tryParse(text.replaceAll(RegExp(r'[,\s]'), ''));
    if (amount == null || amount < 0 || !amount.isFinite) return null;
    return (amount * _unit).round();
  }

  int get _unit {
    var unit = 1;
    for (var i = 0; i < (_format.decimalDigits ?? 2); i++) {
      unit *= 10;
    }
    return unit;
  }
}

/// The currency the café's server prices in, remembered between launches.
/// Null until the first menu loads; then it wins over brand.json.
final cafeCurrencyProvider = NotifierProvider<CafeCurrency, String?>(
  CafeCurrency.new,
);

class CafeCurrency extends Notifier<String?> {
  @override
  String? build() =>
      ref.watch(keyValueStoreProvider).getString(StorageKeys.currency);

  void set(String currency) {
    if (currency == state) return;
    state = currency;
    unawaited(
      ref.read(keyValueStoreProvider).setString(StorageKeys.currency, currency),
    );
  }
}

final moneyFormatProvider = Provider<MoneyFormat>(
  (ref) => MoneyFormat(
    ref.watch(cafeCurrencyProvider) ?? ref.watch(brandConfigProvider).currency,
  ),
);
