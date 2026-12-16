import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_sentinel/features/ui/core/themes/default.dart';
import 'package:path_sentinel/main.dart';

import 'helpers/app_harness.dart';

/// Parcours complet de l'application avec de faux services (ni SQLite ni Supabase).
void main() {
  late Harness h;

  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() async => h = await registerFakes());
  tearDown(() => AppColors.apply(Brightness.light));

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PathSentinelApp());
    await tester.pumpAndSettle();
  }

  testWidgets('démarrage : page d\'analyse affichée', (tester) async {
    await launch(tester);
    expect(find.text('Installation folder analysis'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('analyse → compteur de l\'historique → ligne dans l\'historique', (tester) async {
    await launch(tester);

    await tester.enterText(find.byType(TextField), r'C:\Program Files\VLC');
    await tester.tap(find.text('Run analysis'));
    await tester.pumpAndSettle();
    expect(find.text('CRITICAL'), findsOneWidget);
    expect(find.text('CVE-2099-00001'), findsOneWidget);

    expect(find.textContaining('(1)'), findsWidgets); // compteur de l'onglet

    await tester.tap(find.textContaining('Histor').first);
    await tester.pumpAndSettle();
    expect(find.text('Scan history'), findsOneWidget);
    expect(find.text('Vulnerable'), findsOneWidget);
  });

  testWidgets('synchronisation : message de succès', (tester) async {
    await launch(tester);

    await tester.tap(find.byIcon(Icons.sync).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('2 signatures synchronized'), findsOneWidget);
  });

  testWidgets('synchronisation en échec : message d\'erreur', (tester) async {
    h.signatures.fail = true;
    await launch(tester);

    await tester.tap(find.byIcon(Icons.sync).first);
    await tester.pumpAndSettle();

    expect(find.text('Server unreachable'), findsOneWidget);
  });

  testWidgets('paramètres → thème sombre sans erreur', (tester) async {
    await launch(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(h.settingsModel.themeMode, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });
}
