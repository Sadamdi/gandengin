import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/live_query.dart';

Future<void> openLink(BuildContext context, Uri uri, String problem) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    opened = false;
  }
  if (!opened && context.mounted) showMessage(context, problem);
}

/// Spasi di alamat mailto harus %20. Uri biasa menulisnya sebagai tanda tambah.
Uri mailUri({
  required String to,
  required String subject,
  required String body,
}) => Uri.parse(
  'mailto:${Uri.encodeComponent(to)}'
  '?subject=${Uri.encodeComponent(subject)}'
  '&body=${Uri.encodeComponent(body)}',
);
