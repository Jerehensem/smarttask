import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../config/app_config.dart';
import '../widgets/workspace_components.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(20), children: [
        const WorkspaceHeading(
            title: 'Multi-Platform Checklist',
            subtitle: 'Satu codebase, dua platform, satu sumber data.'),
        const SizedBox(height: 16),
        WorkspaceTag(
            label: kIsWeb ? 'Platform aktif: Web' : 'Platform aktif: Android',
            icon: Icons.devices),
        const SizedBox(height: 16),
        for (final item in const [
          (Icons.android, 'Android APK', 'SDK 36, touch-first UI'),
          (Icons.language, 'Flutter Web', 'Responsive layout dan build/web'),
          (Icons.sync, 'Data Sinkron', 'REST API dan database MySQL yang sama'),
          (Icons.extension, 'Platform Specific', 'kIsWeb dan capability check'),
        ])
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                  child: ListTile(
                      leading: Icon(item.$1),
                      title: Text(item.$2),
                      subtitle: Text(item.$3)))),
        const SizedBox(height: 16),
        const Text('API base URL'),
        SelectableText(AppConfig.apiBaseUrl.isEmpty
            ? 'Belum diatur'
            : AppConfig.apiBaseUrl),
        const SizedBox(height: 20),
        const Text('Pemrograman Basis Mobile • Pertemuan 15'),
        const Text('Jeremia Sandy Pratama | 2313005'),
      ]);
}
