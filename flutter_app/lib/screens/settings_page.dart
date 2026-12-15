import 'package:material_ui/material_ui.dart';
import '../widgets/workspace_components.dart';

class SettingsPage extends StatefulWidget {
  final ThemeMode mode;
  final Future<void> Function(ThemeMode) onChanged;
  const SettingsPage({super.key, required this.mode, required this.onChanged});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool saving = false;
  Future<void> choose(ThemeMode mode) async {
    if (saving || mode == widget.mode) return;
    setState(() => saving = true);
    try {
      await widget.onChanged(mode);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Tema berubah, tetapi preferensi gagal disimpan.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const WorkspaceHeading(
                title: 'Pengaturan',
                subtitle: 'Personalisasi ruang kerja sesuai kenyamananmu.'),
            const SizedBox(height: 30),
            Text('Tampilan',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Tema tersimpan pada perangkat atau browser ini.'),
            const SizedBox(height: 16),
            for (final item in const [
              (
                ThemeMode.light,
                Icons.light_mode_outlined,
                'Light mode',
                'Tampilan terang dan bersih.'
              ),
              (
                ThemeMode.dark,
                Icons.dark_mode_outlined,
                'Dark mode',
                'Tampilan gelap untuk fokus malam hari.'
              ),
              (
                ThemeMode.system,
                Icons.devices_outlined,
                'System default',
                'Mengikuti pengaturan perangkat.'
              ),
            ])
              Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassPanel(
                      padding: const EdgeInsets.all(5),
                      child: ListTile(
                        enabled: !saving,
                        onTap: () => choose(item.$1),
                        leading: Icon(item.$2),
                        title: Text(item.$3),
                        subtitle: Text(item.$4),
                        trailing: Icon(
                            widget.mode == item.$1
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: widget.mode == item.$1
                                ? Theme.of(context).colorScheme.primary
                                : null),
                      ))),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            const Text('UKMC Smart Task • 8.0'),
            const Text('Preferensi tema tidak mengubah data tugas di server.'),
          ])));
}
