import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'show_message.dart';

/// R27: opens https:, mailto: or tel: and CHECKS the bool — launchUrl
/// returns false when nothing on the phone can open the link.
Future<void> openLink(BuildContext context, Uri uri) async {
  bool ok;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    ok = false;
  }
  if (!ok && context.mounted) {
    showMessage(context, 'Nothing on this phone can open ${uri.scheme}: links');
  }
}
