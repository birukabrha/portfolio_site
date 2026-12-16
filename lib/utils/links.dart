import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an external link in a new browser tab.
Future<void> openLink(String? url) async {
  if (url == null || url.isEmpty) {
    Get.snackbar(
      'Link not set',
      'Add this URL in lib/data/portfolio_data.dart',
      snackPosition: SnackPosition.BOTTOM,
      maxWidth: 420,
    );
    return;
  }
  final uri = Uri.parse(url);
  await launchUrl(uri, webOnlyWindowName: '_blank');
}
