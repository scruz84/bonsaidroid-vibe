import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import 'widgets/settings_item_card.dart';
import 'widgets/settings_toggle_card.dart';

const _supportEmail = 'sergio.applications@gmail.com';

/// "Ajustes" tab: language (Spanish-only for now, structured for future
/// locales), theme mode, JSON backup export/import, clear-all-data,
/// telemetry preference toggle, and a contact-email action.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionLabel('IDIOMA'),
        _LanguageCard(),
        const SizedBox(height: 20),
        const _SectionLabel('APARIENCIA Y TEMA'),
        _ThemeCard(themeMode: vm.themeMode, onChanged: vm.setThemeMode),
        const SizedBox(height: 20),
        const _SectionLabel('GESTIÓN DE DATOS (MIGRACIÓN)'),
        SettingsItemCard(
          title: 'Exportar a Archivo',
          description:
              'Guarda un archivo JSON en tu dispositivo para transferirlo a otro móvil',
          icon: Icons.save_alt,
          color: kPolishPrimary,
          onTap: () => _exportBackup(context),
        ),
        const SizedBox(height: 8),
        SettingsItemCard(
          title: 'Importar desde Archivo',
          description:
              'Selecciona un archivo JSON previamente exportado para recuperar tus datos',
          icon: Icons.file_upload,
          color: kPolishSecondary,
          onTap: () => _importBackup(context),
        ),
        const SizedBox(height: 8),
        SettingsItemCard(
          title: 'Borrar Toda la Base de Datos',
          description:
              'Elimina de forma permanente todas las plantas y registros de tu teléfono',
          icon: Icons.delete_forever,
          color: Theme.of(context).colorScheme.error,
          onTap: () => _confirmClearAll(context),
        ),
        const SizedBox(height: 20),
        const _SectionLabel('PRIVACIDAD Y TELEMETRÍA'),
        SettingsToggleCard(
          title: 'Enviar datos de rendimiento y fallos',
          description:
              'Ayuda a mejorar BonsaiDroid enviando telemetría de rendimiento y reportes de errores de forma 100% anónima',
          icon: Icons.shield,
          color: kPolishPrimary,
          checked: vm.isTelemetryEnabled,
          onChanged: vm.setTelemetryEnabled,
        ),
        const SizedBox(height: 20),
        const _SectionLabel('SOPORTE Y CONTACTO'),
        SettingsItemCard(
          title: 'Contactar por Email',
          description: 'Envía tus comentarios o problemas a $_supportEmail',
          icon: Icons.email,
          color: kPolishPrimary,
          onTap: () => _contactSupport(context),
        ),
      ],
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final vm = AppScope.of(context);
    final json = vm.exportBackup();
    try {
      final path = await FilePicker.saveFile(
        dialogTitle: 'Exportar copia de seguridad',
        fileName: 'bonsaidroid_backup.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (path == null) return;
      await File(path).writeAsString(json);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Copia de seguridad exportada correctamente')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    final vm = AppScope.of(context);
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Importar copia de seguridad',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      final path = result?.files.single.path;
      if (path == null) return;
      final json = await File(path).readAsString();
      await vm.importBackup(json);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datos importados correctamente')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final vm = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
        title: const Text('¿Borrar todos los datos?'),
        content: const Text(
            'Esta acción eliminará permanentemente todas las plantas, registros y fotos. No se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar todo', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await vm.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todos los datos han sido eliminados')),
        );
      }
    }
  }

  Future<void> _contactSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {'subject': 'BonsaiDroid Contact / Support'},
    );
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontró un cliente de correo')),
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
  const _LanguageOption(this.flag, this.label, this.available);
  final String flag;
  final String label;
  final bool available;
}

const _languageOptions = [
  _LanguageOption('🌐', 'Sistema', true),
  _LanguageOption('🇪🇸', 'Español', true),
  _LanguageOption('🇬🇧', 'English', false),
  _LanguageOption('🇫🇷', 'Français', false),
  _LanguageOption('🇮🇹', 'Italiano', false),
];

class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Idioma de la aplicación',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Selecciona el idioma de la interfaz',
                          style: TextStyle(fontSize: 12, color: kSoftGray)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // App text is Spanish-only for now; other languages are shown for
            // visual parity with native but aren't wired up yet.
            for (final option in _languageOptions)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                enabled: option.available,
                leading: Text(option.flag, style: const TextStyle(fontSize: 20)),
                title: Text(option.label,
                    style: TextStyle(
                        fontWeight: option.label == 'Español'
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: option.label == 'Español' ? kPolishPrimary : null)),
                trailing: option.label == 'Español'
                    ? const Icon(Icons.check, color: kPolishPrimary, size: 18)
                    : (!option.available
                        ? const Text('Próximamente',
                            style: TextStyle(fontSize: 11, color: kSoftGray))
                        : null),
                onTap: option.available && option.label != 'Español'
                    ? () {} // Sistema currently resolves to Spanish text too.
                    : null,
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tema de la aplicación',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Elige la apariencia visual de la aplicación',
                          style: TextStyle(fontSize: 12, color: kSoftGray)),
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
                    label: 'Claro',
                    selected: themeMode == ThemeModeSetting.light,
                    onTap: () => onChanged(ThemeModeSetting.light),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ThemeOption(
                    icon: Icons.nights_stay,
                    label: 'Oscuro',
                    selected: themeMode == ThemeModeSetting.dark,
                    onTap: () => onChanged(ThemeModeSetting.dark),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ThemeOption(
                    icon: Icons.settings_suggest,
                    label: 'Sistema',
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
