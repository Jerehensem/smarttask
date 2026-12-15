import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/workspace_theme.dart';
import 'widgets/responsive_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var initial = ThemeMode.system;
  try {
    final saved = await SharedPreferencesAsync().getString('workspace_theme');
    initial = ThemeMode.values.firstWhere((mode) => mode.name == saved,
        orElse: () => ThemeMode.system);
  } catch (_) {
    // App remains usable if platform storage is unavailable.
  }
  runApp(SmartTaskApp(initialMode: initial));
}

class SmartTaskApp extends StatefulWidget {
  final ThemeMode initialMode;
  const SmartTaskApp({super.key, this.initialMode = ThemeMode.system});
  @override
  State<SmartTaskApp> createState() => _SmartTaskAppState();
}

class _SmartTaskAppState extends State<SmartTaskApp> {
  late ThemeMode mode = widget.initialMode;
  Future<void> changeTheme(ThemeMode next) async {
    setState(() => mode = next);
    await SharedPreferencesAsync().setString('workspace_theme', next.name);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'UKMC Smart Task',
        debugShowCheckedModeBanner: false,
        theme: WorkspaceTheme.build(Brightness.light),
        darkTheme: WorkspaceTheme.build(Brightness.dark),
        themeMode: mode,
        themeAnimationDuration: const Duration(milliseconds: 240),
        home: ResponsiveShell(themeMode: mode, onThemeChanged: changeTheme),
      );
}
