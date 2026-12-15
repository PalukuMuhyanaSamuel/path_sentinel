import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/config/service_locator.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';
import 'package:path_sentinel/features/ui/pages/settings/settings_page_view_model.dart';
import 'package:path_sentinel/utils/format.dart';
import 'package:path_sentinel/utils/open_folder.dart';

const appVersion = '0.1.0';

class SettingsDrawer extends StatelessWidget {
  const SettingsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final model = sl.get<SettingsPageViewModel>();

    return Drawer(
      width: 420,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: model,
          builder: (context, child) {
            final info = model.dbInfo;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Paramètres', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      tooltip: 'Fermer',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _title('Apparence'),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'system', label: Text('Système')),
                      ButtonSegment(value: 'light', label: Text('Clair')),
                      ButtonSegment(value: 'dark', label: Text('Sombre')),
                    ],
                    selected: {model.settings.themeMode},
                    onSelectionChanged: (s) => model.setThemeMode(s.first),
                  ),
                ),
                const SizedBox(height: 28),
                _title('Synchronisation'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Synchroniser au démarrage'),
                  value: model.settings.syncOnStartup,
                  onChanged: model.setSyncOnStartup,
                ),
                Text(
                  'Dernière synchronisation : ${info.lastSync == null ? 'jamais' : formatDateTime(info.lastSync!)}',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 28),
                _title('Base locale'),
                Text('${info.signatureCount} signatures'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    info.path,
                    style: const TextStyle(fontFamilyFallback: AppTheme.monoFonts, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: info.path.isEmpty ? null : () => openContainingFolder(info.path),
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Ouvrir le dossier'),
                  ),
                ),
                const SizedBox(height: 28),
                _title('À propos'),
                Text('PathSentinel $appVersion', style: TextStyle(color: AppColors.textMuted)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
  );
}