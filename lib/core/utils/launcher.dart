import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Thin wrapper around `url_launcher` that never throws at the call site and
/// surfaces failures to the user as a snackbar instead of a silent no-op.
class Launcher {
  const Launcher._();

  /// Opens [url] in a new browser tab (or the platform handler for
  /// `mailto:` / `tel:` schemes). Returns true when the launch succeeded.
  static Future<bool> open(BuildContext context, String? url) async {
    if (url == null || url.trim().isEmpty) {
      _notify(context, 'That link has not been added yet.');
      return false;
    }

    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null) {
      _notify(context, 'Could not open that link.');
      return false;
    }

    try {
      final bool ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: uri.hasScheme && uri.scheme.startsWith('http')
            ? '_blank'
            : '_self',
      );
      if (!ok && context.mounted) {
        _notify(context, 'Could not open that link.');
      }
      return ok;
    } catch (_) {
      if (context.mounted) _notify(context, 'Could not open that link.');
      return false;
    }
  }

  /// Builds a `mailto:` URI with a pre-filled subject and body.
  static String mailTo({
    required String address,
    String? subject,
    String? body,
  }) {
    final Map<String, String> params = <String, String>{
      if (subject != null && subject.isNotEmpty) 'subject': subject,
      if (body != null && body.isNotEmpty) 'body': body,
    };

    final String query = params.entries
        .map((MapEntry<String, String> e) =>
            '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return query.isEmpty ? 'mailto:$address' : 'mailto:$address?$query';
  }

  static void _notify(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
      );
  }
}
