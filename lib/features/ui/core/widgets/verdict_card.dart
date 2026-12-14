import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';

class VerdictCard extends StatelessWidget {
  final ScanReport report;

  const VerdictCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final severity = report.severity;
    final colors = severity == null
        ? (background: AppColors.surfaceMuted, foreground: AppColors.text)
        : Theme.of(context).extension<SeverityColors>()!.of(severity);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.foreground.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.foreground, height: 1.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              severity == null ? 'Aucune correspondance' : '$severity · ${report.cve}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              report.software ?? 'Aucune signature connue ne correspond à ce dossier.',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            if (severity != null) ...[
              const Divider(height: 32),
              Text(report.description ?? ''),
              const SizedBox(height: 12),
              Text('Remédiation : ${report.remediation}'),
            ],
          ],
        ),
      ),
    );
  }
}
