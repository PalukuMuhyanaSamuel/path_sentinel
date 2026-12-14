import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';

class AppHeader extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final int historyCount;
  final String lastSync;
  final bool isSyncing;
  final VoidCallback onSync;
  final VoidCallback onSettings;

  const AppHeader({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.historyCount,
    required this.lastSync,
    required this.onSync,
    required this.onSettings,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 1050;
    final stackedTabs = width < 860;
    final veryCompact = width < 640;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 28,
        vertical: 8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: stackedTabs
          ? Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _brand(showSubtitle: !veryCompact),
              const Spacer(),
              _actions(compact: true, veryCompact: veryCompact),
            ],
          ),
          const SizedBox(height: 10),
          _tabs(fullWidth: true, compact: true),
        ],
      )
          : Row(
        children: [
          _brand(showSubtitle: !compact),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: _tabs(fullWidth: false, compact: compact),
            ),
          ),
          const SizedBox(width: 12),
          _actions(compact: compact, veryCompact: false),
        ],
      ),
    );
  }

  Widget _brand({required bool showSubtitle}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.verified_user_outlined, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'PathSentinel',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (showSubtitle)
              Text(
                'Audit of local installation files',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(color: AppColors.textMuted),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tabs({required bool fullWidth, required bool compact}) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(4),
      decoration: _box(AppColors.surfaceMuted),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (fullWidth) ...[
            Expanded(child: _tab(0, Icons.radar, 'Analysis', compact: compact)),
            const SizedBox(width: 6),
            Expanded(
              child: _tab(1, Icons.history, 'Historical ($historyCount)', compact: compact),
            ),
          ] else ...[
            _tab(0, Icons.radar, 'Analysis', compact: compact),
            _tab(1, Icons.history, 'Historical ($historyCount)', compact: compact),
          ],
        ],
      ),
    );
  }

  Widget _tab(int index, IconData icon, String label, {required bool compact}) {
    final selected = index == selectedIndex;
    final color = selected ? AppColors.primary : AppColors.textMuted;

    return TextButton.icon(
      onPressed: () => onTabSelected(index),
      icon: Icon(icon, size: 20, color: color),
      label: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
      style: TextButton.styleFrom(
        foregroundColor: selected ? AppColors.text : AppColors.textMuted,
        backgroundColor: selected ? AppColors.surface : Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 20,
          vertical: compact ? 12 : 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _actions({required bool compact, required bool veryCompact}) {
    final syncIndicator = isSyncing
        ? const SizedBox.square(
      dimension: 16,
      child: CircularProgressIndicator(strokeWidth: 2),
    )
        : const Icon(Icons.sync);

    final Widget syncButton = compact
        ? IconButton(
      onPressed: isSyncing ? null : onSync,
      tooltip: 'Synchronize\nLast sync : $lastSync',
      icon: syncIndicator,
    )
        : OutlinedButton.icon(
      onPressed: isSyncing ? null : onSync,
      icon: syncIndicator,
      label: const Text(
        'Synchronize',
        maxLines: 1,
        softWrap: false,
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!veryCompact) ...[
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 16,
                vertical: 10,
              ),
              decoration: _box(AppColors.surfaceMuted),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.circle, size: 10, color: AppColors.online),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "Last sync : $lastSync",
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        // Affiche le tooltip détaillé uniquement quand l'écran est réduit
        compact
            ? Tooltip(
          message: 'Synchronize\nLast sync : $lastSync',
          child: syncButton,
        )
            : syncButton,
        const SizedBox(width: 6),
        IconButton(
          onPressed: onSettings,
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }

  BoxDecoration _box(Color color) => BoxDecoration(
    color: color,
    border: Border.all(color: AppColors.border),
    borderRadius: BorderRadius.circular(10),
  );
}