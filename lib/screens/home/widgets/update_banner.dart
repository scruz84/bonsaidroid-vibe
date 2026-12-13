import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/update_checker.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';

/// Opens the APK (or release page) of [update] in the browser, which
/// downloads it; Android then offers to install it over the current app.
Future<void> openUpdateDownload(BuildContext context, LatestRelease update) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  var launched = false;
  try {
    launched = await launchUrl(Uri.parse(update.downloadUrl),
        mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.toastCannotOpenLink)));
  }
}

/// Small card at the top of the home screen announcing a newer GitHub
/// Release, with "Download" and "Not now" actions.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({
    super.key,
    required this.update,
    required this.onDownload,
    required this.onDismiss,
  });

  final LatestRelease update;
  final VoidCallback onDownload;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: kPolishPrimary.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: kPolishPrimary.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.system_update, color: kPolishPrimary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.updateAvailableTitle,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(
                          l10n.updateAvailableDesc(
                              update.versionName, update.buildNumber),
                          style: TextStyle(
                              fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: onDismiss, child: Text(l10n.btnDismissUpdate)),
                  TextButton(
                    onPressed: onDownload,
                    child: Text(l10n.btnDownloadUpdate,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
