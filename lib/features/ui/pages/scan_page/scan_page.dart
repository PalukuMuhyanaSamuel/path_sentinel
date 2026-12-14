import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/config/service_locator.dart';
import 'package:path_sentinel/features/domain/entities/scan_report.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';
import 'package:path_sentinel/features/ui/core/widgets/verdict_card.dart';
import 'package:path_sentinel/features/ui/pages/scan_page/scan_page_view_model.dart';
import 'package:path_sentinel/utils/result.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {

  final pathCtrl = TextEditingController();
  final model = sl.get<ScanPageViewModel>();

  @override
  void initState() {
    super.initState();
    model.addListener(_listener);
  }

  @override
  void dispose() {
    model.removeListener(_listener);
    pathCtrl.dispose();
    super.dispose();
  }

  void _listener() {
    final result = model.result;
    if (!mounted || result is! Error) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.reason)));
  }

  Future<void> _pickFolder() async {
    final path = await FilePicker.platform.getDirectoryPath();
    if (path != null && mounted) {
      pathCtrl.text = path;
    }
  }

  void _scan() {
    final path = pathCtrl.text.trim();
    if (path.isNotEmpty) model.scan(path: path);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, child) {
        final result = model.result;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _form(),
                  const SizedBox(height: 24),
                  if (result is Success<ScanReport>) VerdictCard(report: result.value!),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _form() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Analyse d\'un dossier d\'installation',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: pathCtrl,
                  style: const TextStyle(fontFamilyFallback: AppTheme.monoFonts),
                  decoration: const InputDecoration(
                    hintText: 'Chemin du dossier',
                    prefixIcon: Icon(Icons.folder_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _pickFolder,
                icon: const Icon(Icons.folder_open),
                label: const Text('Choisir un dossier'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: model.running ? null : _scan,
              icon: const Icon(Icons.shield_outlined),
              label: Text(model.running ? 'Analyse en cours…' : 'Lancer l\'analyse'),
            ),
          ),
        ],
      ),
    );
  }
}
