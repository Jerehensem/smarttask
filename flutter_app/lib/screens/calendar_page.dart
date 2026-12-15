import 'package:material_ui/material_ui.dart';
import '../models/task_item.dart';
import '../services/task_api_service.dart';
import '../services/task_auto_sync.dart';
import '../widgets/workspace_components.dart';

class CalendarPage extends StatefulWidget {
  final VoidCallback onOpenTasks;
  const CalendarPage({super.key, required this.onOpenTasks});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selected = DateUtils.dateOnly(DateTime.now());
  late DateTime month = DateTime(selected.year, selected.month);
  List<TaskItem> tasks = [];
  bool loading = true;
  String? error;
  bool syncWarning = false;
  bool _polling = false;
  int _revision = 0;
  late final TaskAutoSync _autoSync = TaskAutoSync(_poll);

  Future<void> _poll() async {
    if (!mounted || _polling || loading) return;
    _polling = true;
    final revision = _revision;
    try {
      final result = await TaskApiService.fetchTasks();
      if (!mounted || revision != _revision) return;
      if (!sameTaskSnapshot(tasks, result) || syncWarning || error != null) {
        setState(() {
          tasks = result;
          syncWarning = false;
          error = null;
        });
      }
    } catch (_) {
      if (mounted && revision == _revision && !syncWarning) {
        setState(() => syncWarning = true);
      }
    } finally {
      _polling = false;
    }
  }

  @override
  void dispose() {
    _autoSync.dispose();
    super.dispose();
  }

  static const names = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];
  @override
  void initState() {
    super.initState();
    load();
    _autoSync.start();
  }

  Future<void> load() async {
    if (!mounted) return;
    _revision++;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await TaskApiService.fetchTasks();
      if (mounted)
        setState(() {
          tasks = data;
          syncWarning = false;
        });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  List<TaskItem> onDay(DateTime date) =>
      tasks.where((t) => DateUtils.isSameDay(t.deadline, date)).toList();
  void move(int offset) => setState(() {
        month = DateTime(month.year, month.month + offset);
        selected = month;
      });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = month.weekday - 1;
    final days = onDay(selected);
    final calendar = GlassPanel(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Expanded(
                child: Text('${names[month.month - 1]} ${month.year}',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700))),
            IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => move(-1),
                icon: const Icon(Icons.chevron_left)),
            IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => move(1),
                icon: const Icon(Icons.chevron_right))
          ]),
          TextButton(
              onPressed: () => setState(() {
                    selected = DateUtils.dateOnly(DateTime.now());
                    month = DateTime(selected.year, selected.month);
                  }),
              child: const Text('Hari ini')),
          Row(children: [
            for (final d in ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
              Expanded(
                  child:
                      Center(child: Text(d, style: theme.textTheme.labelSmall)))
          ]),
          const SizedBox(height: 8),
          for (var week = 0; week < (offset + count + 6) ~/ 7; week++)
            Row(children: [
              for (var day = 0; day < 7; day++)
                Expanded(child: dayCell(week * 7 + day - offset + 1, count))
            ]),
          const SizedBox(height: 12),
          Text('Titik menandai tanggal dengan tugas.',
              style: theme.textTheme.bodySmall),
        ]));
    final agenda = GlassPanel(
        padding: const EdgeInsets.all(18),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Agenda • ${TaskItem.dateString(selected)}',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (syncWarning)
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Koneksi terputus. Menyambungkan kembali…',
                    style: TextStyle(color: c.error))),
          if (loading) const LinearProgressIndicator(),
          if (error != null) ...[
            Text(error!, style: TextStyle(color: c.error)),
            TextButton(onPressed: load, child: const Text('Coba lagi'))
          ],
          if (!loading && error == null && days.isEmpty)
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 22),
                child: Text('Tidak ada deadline pada tanggal ini.')),
          for (final t in days)
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                    t.done ? Icons.check_circle_outline : Icons.schedule,
                    color: priorityColor(context, t.priority)),
                title: Text(t.title),
                subtitle: Text(
                    '${t.priority} • ${t.done ? "Selesai" : "Belum selesai"}')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
              onPressed: widget.onOpenTasks,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Kelola tugas')),
        ]));
    return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
                padding: EdgeInsets.all(
                    MediaQuery.sizeOf(context).width >= 1000 ? 28 : 16),
                children: [
                  WorkspaceHeading(
                      title: 'Kalender',
                      subtitle: 'Rencanakan deadline dan lihat agenda harian.',
                      action: IconButton(
                          onPressed: loading ? null : load,
                          tooltip: 'Refresh kalender',
                          icon: const Icon(Icons.refresh))),
                  const SizedBox(height: 22),
                  LayoutBuilder(
                      builder: (context, box) => box.maxWidth >= 760
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                  Expanded(flex: 3, child: calendar),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 2, child: agenda)
                                ])
                          : Column(children: [
                              calendar,
                              const SizedBox(height: 16),
                              agenda
                            ])),
                ])));
  }

  Widget dayCell(int n, int count) {
    if (n < 1 || n > count) return const SizedBox(height: 46);
    final date = DateTime(month.year, month.month, n);
    final active = DateUtils.isSameDay(date, selected);
    final scheme = Theme.of(context).colorScheme;
    final has = onDay(date).isNotEmpty;
    return Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
            color: active ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => selected = date),
                child: SizedBox(
                    height: 42,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$n',
                              style: TextStyle(
                                  color: active
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                  fontWeight: active
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                          const SizedBox(height: 3),
                          Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: has
                                      ? (active
                                          ? scheme.onPrimary
                                          : scheme.primary)
                                      : Colors.transparent))
                        ])))));
  }
}
