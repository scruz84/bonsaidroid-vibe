import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';

/// First-run consent prompt: shown once, before any telemetry is ever sent
/// (see AppViewModel.hasSeenTelemetryPrompt/completeTelemetryPrompt and
/// TelemetryService). The toggle defaults to on, matching
/// AppViewModel.isTelemetryEnabled's own default, but nothing is actually
/// collected until the user confirms — flipping it off before confirming
/// keeps telemetry off from the very first session.
class TelemetryConsentDialog extends StatefulWidget {
  const TelemetryConsentDialog({super.key});

  @override
  State<TelemetryConsentDialog> createState() => _TelemetryConsentDialogState();
}

class _TelemetryConsentDialogState extends State<TelemetryConsentDialog> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.shield, color: kPolishPrimary),
        title: Text(l10n.telemetryPromptTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.telemetryPromptDesc, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settingsTelemetryTitle,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                Switch(
                  value: _enabled,
                  onChanged: (value) => setState(() => _enabled = value),
                  activeThumbColor: Colors.white,
                  activeTrackColor: kPolishPrimary,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              AppScope.of(context).completeTelemetryPrompt(_enabled);
              Navigator.of(context).pop();
            },
            child: Text(l10n.btnContinue),
          ),
        ],
      ),
    );
  }
}
