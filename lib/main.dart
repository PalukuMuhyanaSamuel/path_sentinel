import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/config/service_locator.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';
import 'package:path_sentinel/features/ui/core/widgets/app_header.dart';
import 'package:path_sentinel/features/ui/pages/scan_page/scan_page.dart';

void main() {
  setupServiceLocator(); // indispensable avant d'afficher ScanPage
  runApp(const PathSentinelApp());
}

class PathSentinelApp extends StatelessWidget {
  const PathSentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PathSentinel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _Preview(),
    );
  }
}

/// La page Historique reste provisoire.
class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            selectedIndex: _index,
            onTabSelected: (index) => setState(() => _index = index),
            historyCount: 6,
            lastSync: '12/12/2026 at 22:30',
            onSync: () {},
            onSettings: () {},
          ),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: const [
                ScanPage(),
                Center(child: Text('Page Historique')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}