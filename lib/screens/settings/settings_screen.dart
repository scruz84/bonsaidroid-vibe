import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../home/widgets/update_banner.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import 'widgets/settings_item_card.dart';

const _supportEmail = 'sergio.applications@gmail.com';

/// "Ajustes" tab: language switcher (system + es/en/fr/it), theme mode, JSON
/// backup export/import, clear-all-data, and a contact-email action.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionLabel(l10n.settingsSectionLanguage.toUpperCase()),
        const _LanguageCard(),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsSectionTheme.toUpperCase()),
        _ThemeCard(themeMode: vm.themeMode, onChanged: vm.setThemeMode),
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsSectionData.toUpperCase()),
        SettingsItemCard(
          title: l10n.settingsBtnExportFile,
          description: l10n.settingsDescExportFile,
          icon: Icons.save_alt,
          color: kPolishPrimary,
          onTap: () => _exportBackup(context),
        ),
        const SizedBox(height: 8),
        SettingsItemCard(
          title: l10n.settingsBtnImportFile,
          description: l10n.settingsDescImportFile,
          icon: Icons.file_upload,
          color: kPolishSecondary,
          onTap: () => _importBackup(context),
        ),
        const SizedBox(height: 8),
        SettingsItemCard(
          title: l10n.settingsBtnClearAll,
          description: l10n.settingsDescClearAll,
          icon: Icons.delete_forever,
          color: Theme.of(context).colorScheme.error,
          onTap: () => _confirmClearAll(context),
        ),
        if (vm.updateCheckSupported) ...[
          const SizedBox(height: 20),
          _SectionLabel(l10n.settingsSectionUpdates.toUpperCase()),
          _buildUpdateCard(context),
        ],
        const SizedBox(height: 20),
        _SectionLabel(l10n.settingsSectionContact.toUpperCase()),
        SettingsItemCard(
          title: l10n.settingsBtnContact,
          description: l10n.settingsDescContact(_supportEmail),
          icon: Icons.email,
          color: kPolishPrimary,
          onTap: () => _contactSupport(context),
        ),
      ],
    );
  }

  Widget _buildUpdateCard(BuildContext context) {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final installed = vm.installedVersionLabel ?? '-';
    final update = vm.availableUpdate;
    if (update != null) {
      return SettingsItemCard(
        title: l10n.settingsBtnUpdateAvailable,
        description: l10n.settingsDescUpdateAvailable(update.buildNumber, installed),
        icon: Icons.system_update,
        color: kPolishPrimary,
        onTap: () => openUpdateDownload(context, update),
      );
    }
    return SettingsItemCard(
      title: l10n.settingsBtnCheckUpdates,
      description: l10n.settingsDescCheckUpdates(installed),
      icon: vm.isCheckingForUpdates ? Icons.hourglass_top : Icons.update,
      color: kPolishSecondary,
      onTap: () => _checkForUpdates(context),
    );
  }

  Future<void> _checkForUpdates(BuildContext context) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (vm.isCheckingForUpdates) return;
    final reached = await vm.checkForUpdates(force: true);
    // A found update replaces this card with the "Download update" one.
    if (vm.availableUpdate != null) return;
    messenger.showSnackBar(SnackBar(
      content: Text(reached ? l10n.toastUpToDate : l10n.toastUpdateCheckFailed),
    ));
  }

  Future<void> _exportBackup(BuildContext context) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await vm.exportBackup();
      final uri = await FilePicker.saveFile(
        dialogTitle: l10n.exportBackupDialogTitle,
        fileName: 'bonsaidroid_backup.zip',
        bytes: bytes,
        mimeType: 'application/zip',
      );
      if (uri == null) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.toastExportSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.toastErrorPrefix('$e'))));
      }
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: l10n.importBackupDialogTitle,
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (file == null) return;
      await vm.importBackup(await file.readAsBytes());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.toastImportSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.toastErrorPrefix('$e'))));
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final vm = AppScope.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: Text(l10n.dialogClearConfirmTitle),
        content: Text(l10n.dialogClearConfirmMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.btnCancel)),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.btnDeleteAllConfirm, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.toastClearSuccess)),
        );
      }
    }
  }

  Future<void> _contactSupport(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {'subject': 'BonsaiDroid Contact / Support'},
    );
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.toastNoEmailClient)),
      );
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.bold, color: kSoftGray, letterSpacing: 1),
      ),
    );
  }
}

class _LanguageOption {
  const _LanguageOption(this.flag, this.mode);
  final String flag;
  final LanguageModeSetting mode;
}

const _languageOptions = [
  _LanguageOption('🌐', LanguageModeSetting.system),
  _LanguageOption('🇪🇸', LanguageModeSetting.es),
  _LanguageOption('🇬🇧', LanguageModeSetting.en),
  _LanguageOption('🇫🇷', LanguageModeSetting.fr),
  _LanguageOption('🇮🇹', LanguageModeSetting.it),
];

class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  String _labelFor(AppLocalizations l10n, LanguageModeSetting mode) {
    return switch (mode) {
      LanguageModeSetting.system => l10n.langOptionSystem,
      LanguageModeSetting.es => l10n.langOptionEs,
      LanguageModeSetting.en => l10n.langOptionEn,
      LanguageModeSetting.fr => l10n.langOptionFr,
      LanguageModeSetting.it => l10n.langOptionIt,
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final vm = AppScope.of(context);
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: kPolishPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.language, size: 24, color: kPolishPrimary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.settingsLanguageTitle,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(l10n.settingsLanguageDesc,
                          style: const TextStyle(fontSize: 12, color: kSoftGray)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<LanguageModeSetting>(
              initialValue: vm.languageMode,
              icon: const Icon(Icons.expand_more),
              decoration: const InputDecoration(isDense: true),
              items: [
                for (final option in _languageOptions)
                  DropdownMenuItem(
                    value: option.mode,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(option.flag, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Text(_labelFor(l10n, option.mode)),
                      ],
                    ),
                  ),
              ],
              onChanged: (mode) {
                if (mode != null) vm.setLanguageMode(mode);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.themeMode, required this.onChanged});

  final ThemeModeSetting themeMode;
  final ValueChanged<ThemeModeSetting> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: kPolishPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.palette, size: 24, color: kPolishPrimary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.settingsThemeTitle,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(l10n.settingsThemeDesc,
                          style: const TextStyle(fontSize: 12, color: kSoftGray)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ThemeOption(
                    icon: Icons.wb_sunny,
                    label: l10n.themeOptionLight,
                    selected: themeMode == ThemeModeSetting.light,
                    onTap: () => onChanged(ThemeModeSetting.light),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ThemeOption(
                    icon: Icons.nights_stay,
                    label: l10n.themeOptionDark,
                    selected: themeMode == ThemeModeSetting.dark,
                    onTap: () => onChanged(ThemeModeSetting.dark),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ThemeOption(
                    icon: Icons.settings_suggest,
                    label: l10n.themeOptionSystem,
                    selected: themeMode == ThemeModeSetting.system,
                    onTap: () => onChanged(ThemeModeSetting.system),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(kFieldRadius),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kPolishPrimary : scheme.surface,
          borderRadius: BorderRadius.circular(kFieldRadius),
          border: Border.all(
              color: selected ? kPolishPrimary : scheme.outline.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: selected ? Colors.white : scheme.onSurface),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : scheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
