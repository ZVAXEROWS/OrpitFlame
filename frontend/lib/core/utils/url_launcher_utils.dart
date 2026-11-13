import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/evidence.dart';
import '../../data/services/api_client.dart';

class UrlLauncherUtils {
  UrlLauncherUtils._();

  static Future<void> openSource(
    BuildContext context,
    Evidence source,
    ApiClient api,
  ) async {
    final uri = api.evidenceUri(source);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open ${source.url}')));
    }
  }

  static Future<void> openUri(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open $uri')));
    }
  }
}
