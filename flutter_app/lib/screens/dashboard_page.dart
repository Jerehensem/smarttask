import 'package:material_ui/material_ui.dart';
import '../models/task_item.dart';
import '../services/task_api_service.dart';
import '../services/task_auto_sync.dart';
import '../widgets/workspace_components.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback onOpenTasks;
  const DashboardPage({super.key, required this.onOpenTasks});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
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

  @override
  void initState() {
    super.initState();
    refresh();
    _autoSync.start();
  }

  Future<void> refresh() async {
    if (!mounted || loading && _revision > 0) return;
    _revision++;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await TaskApiService.fetchTasks();
      if (mounted)
        setState(() {
          tasks = result;
          syncWarning = false;
        });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateUtils.dateOnly(DateTime.now());
    final done = tasks.where((t) => t.done).length;
    final pending = tasks.length - done;
    final overdue = tasks
        .where(
            (t) => !t.done && t.deadline != null && t.deadline!.isBefore(today))
        .length;
    final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
    final upcoming = tasks.where((t) => !t.done && t.deadline != null).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    final ready = !loading && error == null;
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu'
    ];
    const months = [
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
    final date =
        '${weekdays[today.weekday - 1]}, ${today.day} ${months[today.month - 1]}';
    return LayoutBuilder(builder: (context, outer) {
      final pad = outer.maxWidth >= 760 ? 28.0 : 16.0;
      return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1460),
            child: RefreshIndicator(
              onRefresh: () async {
                if (!loading) await refresh();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(pad, 16, pad, 24),
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(date, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 5),
                          Text('Hari yang produktif.',
                              style: theme.textTheme.headlineLarge),
                          const SizedBox(height: 5),
                          Text('Mulai dari satu tugas.',
                              style: TextStyle(color: scheme.onSurfaceVariant)),
                        ])),
                    IconButton(
                        tooltip: 'Muat ulang',
                        onPressed: loading ? null : refresh,
                        icon: const Icon(Icons.refresh_rounded)),
                  ]),
                  const SizedBox(height: 18),
                  if (syncWarning)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text('Koneksi terputus. Menyambungkan kembali…',
                            style: TextStyle(color: scheme.error))),
                  if (loading)
                    const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(minHeight: 2)),
                  if (error != null)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassPanel(
                            child: ListTile(
                                title: const Text('Data belum dapat dimuat'),
                                subtitle: Text(error!),
                                trailing: IconButton(
                                    onPressed: refresh,
                                    icon: const Icon(Icons.refresh))))),
                  LayoutBuilder(builder: (context, box) {
                    final hero = _hero(progress, pending, ready);
                    final week = _week(today, ready);
                    return box.maxWidth >= 980
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Expanded(flex: 6, child: hero),
                                const SizedBox(width: 14),
                                Expanded(flex: 4, child: week),
                              ])
                        : Column(
                            children: [hero, const SizedBox(height: 14), week]);
                  }),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(
                        child: Text('Ringkasan',
                            style: theme.textTheme.titleLarge)),
                    TextButton(
                        onPressed: widget.onOpenTasks,
                        child: const Text('Lihat tugas'))
                  ]),
                  const SizedBox(height: 8),
                  LayoutBuilder(builder: (context, box) {
                    final columns = MediaQuery.sizeOf(context).width >= 1000 &&
                            box.maxWidth >= 660
                        ? 4
                        : (box.maxWidth >= 270 ? 2 : 1);
                    final width = (box.maxWidth - (columns - 1) * 10) / columns;
                    return Wrap(spacing: 10, runSpacing: 10, children: [
                      for (final metric in [
                        (
                          Icons.layers_outlined,
                          'Total tugas',
                          tasks.length,
                          const Color(0xFF698CB6)
                        ),
                        (
                          Icons.schedule_rounded,
                          'Belum selesai',
                          pending,
                          const Color(0xFFB68A38)
                        ),
                        (
                          Icons.check_circle_outline,
                          'Selesai',
                          done,
                          const Color(0xFF4D9669)
                        ),
                        (
                          Icons.flag_outlined,
                          'Terlambat',
                          overdue,
                          const Color(0xFFC66268)
                        )
                      ])
                        SizedBox(
                            width: width,
                            child: _stat(metric.$1, metric.$2, metric.$3,
                                metric.$4, ready)),
                    ]);
                  }),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, box) {
                    final agenda = _panel(
                        'Agenda berikutnya',
                        'Deadline tugas yang belum selesai',
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!ready)
                                const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 14),
                                    child: Text('Data belum tersedia.')),
                              if (ready && upcoming.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 18),
                                    child: Text('Belum ada deadline.')),
                              if (ready)
                                for (final task in upcoming.take(5))
                                  InkWell(
                                      onTap: widget.onOpenTasks,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Row(children: [
                                            Container(
                                                width: 44,
                                                height: 46,
                                                decoration: BoxDecoration(
                                                    color: scheme.primary
                                                        .withValues(alpha: .10),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14)),
                                                child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                          '${task.deadline!.day}',
                                                          style: theme.textTheme
                                                              .titleMedium),
                                                      Text(
                                                          months[task.deadline!
                                                                      .month -
                                                                  1]
                                                              .substring(0, 3),
                                                          style: theme.textTheme
                                                              .bodySmall)
                                                    ])),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                  Text(task.title,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme.textTheme
                                                          .titleMedium),
                                                  Text(
                                                      task.deadline!
                                                              .isBefore(today)
                                                          ? 'Terlambat'
                                                          : TaskItem.dateString(
                                                              task.deadline!),
                                                      style: theme
                                                          .textTheme.bodySmall)
                                                ])),
                                            const SizedBox(width: 6),
                                            Icon(Icons.circle,
                                                size: 9,
                                                color: priorityColor(
                                                    context, task.priority)),
                                          ]))),
                              Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                      onPressed: widget.onOpenTasks,
                                      icon: const Icon(
                                          Icons.arrow_outward_rounded,
                                          size: 17),
                                      label: const Text('Semua tugas'))),
                            ]));
                    final priority = _panel(
                        'Prioritas',
                        'Distribusi seluruh tugas',
                        Column(children: [
                          for (final p in ['High', 'Medium', 'Low'])
                            Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: _priority(p, ready)),
                        ]));
                    return box.maxWidth >= 730
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Expanded(flex: 6, child: agenda),
                                const SizedBox(width: 14),
                                Expanded(flex: 4, child: priority)
                              ])
                        : Column(children: [
                            agenda,
                            const SizedBox(height: 14),
                            priority
                          ]);
                  }),
                ],
              ),
            ),
          ));
    });
  }

  Widget _hero(double progress, int pending, bool ready) {
    final noMotion = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: DecoratedBox(
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF142E20),
                    Color(0xFF214831),
                    Color(0xFF10251D)
                  ]),
              border: Border.all(color: const Color(0x557FAD80)),
              borderRadius: BorderRadius.circular(28)),
          child: Stack(children: [
            const Positioned.fill(
                child:
                    IgnorePointer(child: CustomPaint(painter: _HeroOrbit()))),
            Padding(
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(builder: (context, box) {
                  final ring = TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: ready ? progress : 0.0),
                      duration: noMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => SizedBox(
                          width: 102,
                          height: 102,
                          child: Stack(alignment: Alignment.center, children: [
                            SizedBox.expand(
                                child: CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 8,
                                    strokeCap: StrokeCap.round,
                                    backgroundColor: const Color(0xFF557258),
                                    color: const Color(0xFFD7FF90))),
                            Column(mainAxisSize: MainAxisSize.min, children: [
                              Text(ready ? '${(value * 100).round()}%' : '—',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800)),
                              const Text('Selesai',
                                  style: TextStyle(
                                      color: Color(0xFFBDD5B7), fontSize: 11))
                            ]),
                          ])));
                  final copy = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('FOCUS / OVERVIEW',
                            style: TextStyle(
                                color: Color(0xFFD7FF90),
                                fontSize: 10,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Text(
                            ready && pending == 0
                                ? 'Semua beres.'
                                : 'Make it\ncount.',
                            style: TextStyle(
                                fontSize: box.maxWidth >= 440 ? 39 : 29,
                                height: 1.03,
                                letterSpacing: -1.3,
                                color: Colors.white,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        Text(
                            ready
                                ? '$pending tugas menunggu.'
                                : 'Pantau progresmu.',
                            style: const TextStyle(
                                color: Color(0xFFD3E6D4), fontSize: 13)),
                        const SizedBox(height: 16),
                        FilledButton(
                            onPressed: widget.onOpenTasks,
                            style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFD7FF90),
                                foregroundColor: const Color(0xFF142E20),
                                minimumSize: const Size(0, 42)),
                            child: const Text('Buka tugas')),
                      ]);
                  return box.maxWidth >= 238
                      ? Row(children: [
                          Expanded(child: copy),
                          const SizedBox(width: 12),
                          ring
                        ])
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [copy, const SizedBox(height: 18), ring]);
                })),
          ]),
        ));
  }

  Widget _week(DateTime today, bool ready) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final days = List.generate(
        7, (i) => DateTime(today.year, today.month, today.day + i));
    final counts = days
        .map((day) => tasks
            .where((t) => !t.done && DateUtils.isSameDay(t.deadline, day))
            .length)
        .toList();
    final max = counts.fold<int>(1, (a, b) => a > b ? a : b);
    final sum = counts.fold<int>(0, (a, b) => a + b);
    return GlassPanel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Text('7 hari ke depan', style: theme.textTheme.titleMedium)),
        Icon(Icons.calendar_today_outlined,
            color: scheme.onSurfaceVariant, size: 18)
      ]),
      const SizedBox(height: 5),
      Text(ready ? '$sum tugas dengan deadline' : 'Data belum tersedia',
          style: theme.textTheme.bodySmall),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < 7; i++)
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(children: [
                    Text(ready ? '${counts[i]}' : '—',
                        style: theme.textTheme.labelSmall),
                    const SizedBox(height: 5),
                    SizedBox(
                        height: 85,
                        child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 450),
                              curve: Curves.easeOutCubic,
                              height: ready && counts[i] > 0
                                  ? (12 + 73 * counts[i] / max).toDouble()
                                  : 4.0,
                              width: 24,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: counts[i] > 0 && ready
                                          ? [
                                              const Color(0xFF427B4E),
                                              const Color(0xFFA5D76B)
                                            ]
                                          : [
                                              scheme.outlineVariant,
                                              scheme.outlineVariant
                                            ])),
                            ))),
                    const SizedBox(height: 8),
                    Text(labels[days[i].weekday - 1],
                        style: theme.textTheme.labelSmall),
                  ]))),
      ]),
    ]));
  }

  Widget _stat(
      IconData icon, String label, int value, Color color, bool ready) {
    final theme = Theme.of(context);
    final tint = theme.brightness == Brightness.dark
        ? Color.lerp(color, Colors.white, .35)!
        : color;
    return GlassPanel(
        padding: const EdgeInsets.all(14),
        borderRadius: BorderRadius.circular(21),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: tint.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: tint, size: 19)),
          const SizedBox(height: 8),
          AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Text(ready ? '$value' : '—',
                  key: ValueKey(ready ? value : -1),
                  style: theme.textTheme.headlineMedium)),
          Text(label, style: theme.textTheme.bodySmall),
        ]));
  }

  Widget _panel(String title, String subtitle, Widget child) => GlassPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 5),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        child,
      ]));
  Widget _priority(String p, bool ready) {
    final n = tasks.where((t) => t.priority == p).length;
    final color = priorityColor(context, p);
    return Column(children: [
      Row(children: [
        Text(p, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        const Spacer(),
        Text(ready ? '$n tugas' : '—')
      ]),
      const SizedBox(height: 8),
      TweenAnimationBuilder<double>(
          tween: Tween<double>(
              end: ready && tasks.isNotEmpty ? n / tasks.length : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 500),
          builder: (context, value, child) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  color: color,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest))),
    ]);
  }
}

/// Subtle vector ornament; no remote image or asset required.
class _HeroOrbit extends CustomPainter {
  const _HeroOrbit();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .87, size.height * .20);
    final radius = size.shortestSide * .65;
    final glow = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0x536FAD49), Color(0x006FAD49)])
              .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, glow);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      line.color = const Color(0x28D4F7A4);
      canvas.drawCircle(center, radius * (.36 + i * .14), line);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroOrbit oldDelegate) => false;
}
