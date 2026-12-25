import 'package:url_launcher/url_launcher.dart';

/// The credit union's password reset website, from the signed config's
/// `passwordResetUrl` (company backend, 24 December 2026). The banking
/// backend removed its own reset page on 28 November, when this separate
/// website replaced it. [staffId], when typed, is added as `staffId`, the
/// way the banking backend's welcome SMS links to the same site.
Uri passwordResetUri(String resetSiteUrl, {String staffId = ''}) {
  final site = Uri.parse(resetSiteUrl);
  final id = staffId.trim();
  if (id.isEmpty) {
    return site;
  }
  return site.replace(
    queryParameters: {...site.queryParameters, 'staffId': id},
  );
}

/// Opens [uri] in the staff member's browser. Returns false when no
/// browser could be opened.
typedef OpenInBrowser = Future<bool> Function(Uri uri);

/// The real [OpenInBrowser]: the system's default browser.
Future<bool> openUrlInBrowser(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
