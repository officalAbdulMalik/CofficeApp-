import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/context_ext.dart';
import 'messages.dart';

/// Opens a web page, phone call or map outside the app.
Future<void> openLink(BuildContext context, Uri uri) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    // No app on this device can open it.
  }
  if (!opened && context.mounted) {
    showMessage(context, context.l10n.commonLinkFailed);
  }
}
