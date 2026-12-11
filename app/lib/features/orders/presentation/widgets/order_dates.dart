import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/context_ext.dart';

/// "Today", "Yesterday" or "Mon 30 Nov".
String orderDayLabel(BuildContext context, DateTime at, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final day = DateUtils.dateOnly(at);
  final diff = today.difference(day).inDays;
  if (diff == 0) return context.l10n.ordersToday;
  if (diff == 1) return context.l10n.ordersYesterday;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat('EEE d MMM', locale).format(at);
}

/// "8:52 AM".
String orderTimeLabel(BuildContext context, DateTime at) =>
    DateFormat.jm(Localizations.localeOf(context).toLanguageTag()).format(at);
