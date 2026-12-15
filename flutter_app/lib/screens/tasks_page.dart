import 'package:material_ui/material_ui.dart';
import '../models/task_item.dart';
import '../services/task_api_service.dart';
import '../services/task_auto_sync.dart';
import '../widgets/workspace_components.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  List<TaskItem> tasks = [];
  bool busy = false;
  String? error;
  bool syncWarning = false;
  bool _polling = false;
  int _revision = 0;
  late final TaskAutoSync _autoSync = TaskAutoSync(_poll);

  Future<void> _poll() async {
    if (!mounted || _polling || busy) return;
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

  String filter = 'Semua';
  String priorityFilter = 'Semua';
  String query = '';
  String sort = 'Terbaru';
  String view = 'Gallery';
  @override
  void initState() {
    super.initState();
    load();
    _autoSync.start();
  }

  Future<void> load() async {
    if (busy || !mounted) return;
    _revision++;
    setState(() {
      busy = true;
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
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> mutate(Future<void> Function() action) async {
    if (busy || !mounted) return;
    _revision++;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      final result = await TaskApiService.fetchTasks();
      if (mounted)
        setState(() {
          tasks = result;
          syncWarning = false;
        });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> edit([TaskItem? task]) async {
    if (busy || !mounted) return;
    final result = await showDialog<Map<String, dynamic>>(
        context: context, builder: (_) => _TaskDialog(task: task));
    if (result == null || !mounted) return;
    await mutate(() => task == null
        ? TaskApiService.createTask(result)
        : TaskApiService.updateTask(task.id, result));
  }

  Future<void> remove(TaskItem task) async {
    if (busy || !mounted) return;
    final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Hapus tugas?'),
                content: Text(task.title),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Batal')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Hapus'))
                ]));
    if (yes == true && mounted)
      await mutate(() => TaskApiService.deleteTask(task.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = query.trim().toLowerCase();
    final visible = tasks
        .where((t) =>
            (filter == 'Semua' || (filter == 'Selesai' ? t.done : !t.done)) &&
            (priorityFilter == 'Semua' || t.priority == priorityFilter) &&
            (t.title.toLowerCase().contains(q) ||
                t.note.toLowerCase().contains(q)))
        .toList();
    if (sort == 'Deadline') {
      visible.sort((a, b) => (a.deadline ?? DateTime(9999))
          .compareTo(b.deadline ?? DateTime(9999)));
    } else if (sort == 'Priority') {
      const rank = {'High': 0, 'Medium': 1, 'Low': 2};
      visible.sort(
          (a, b) => (rank[a.priority] ?? 3).compareTo(rank[b.priority] ?? 3));
    } else {
      visible.sort((a, b) => b.id.compareTo(a.id));
    }
    return Scaffold(
        backgroundColor: Colors.transparent,
        body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: RefreshIndicator(
                    onRefresh: load,
                    child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                            MediaQuery.sizeOf(context).width >= 1000 ? 28 : 16,
                            16,
                            MediaQuery.sizeOf(context).width >= 1000 ? 28 : 16,
                            28),
                        children: [
                          WorkspaceHeading(
                              eyebrow: 'PRODUCTIVITY',
                              title: 'Tugas saya',
                              subtitle:
                                  'Kelola prioritas dan deadline dalam satu ruang.',
                              action: IconButton(
                                  onPressed: busy ? null : load,
                                  tooltip: 'Refresh',
                                  icon: const Icon(Icons.refresh, size: 20))),
                          const SizedBox(height: 22),
                          LayoutBuilder(builder: (context, c) {
                            final search = TextField(
                                onChanged: (v) => setState(() => query = v),
                                decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.search, size: 21),
                                    hintText: 'Cari judul atau catatan…'));
                            final add = FilledButton.icon(
                                onPressed: busy ? null : () => edit(),
                                icon: const Icon(Icons.add, size: 19),
                                label: const Text('Tugas baru'));
                            return c.maxWidth >= 560
                                ? Row(children: [
                                    Expanded(child: search),
                                    const SizedBox(width: 12),
                                    add
                                  ])
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                        search,
                                        const SizedBox(height: 10),
                                        add
                                      ]);
                          }),
                          const SizedBox(height: 14),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            for (final f in ['Semua', 'Belum', 'Selesai'])
                              ChoiceChip(
                                  label: Text(f),
                                  selected: filter == f,
                                  onSelected: (_) => setState(() => filter = f))
                          ]),
                          const SizedBox(height: 12),
                          LayoutBuilder(builder: (context, c) {
                            final tabs = Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(14)),
                                child:
                                    Wrap(spacing: 2, runSpacing: 2, children: [
                                  for (final item in [
                                    (Icons.table_rows_outlined, 'Table'),
                                    (Icons.view_kanban_outlined, 'Board'),
                                    (Icons.grid_view, 'Gallery')
                                  ])
                                    Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            onTap: () =>
                                                setState(() => view = item.$2),
                                            child: AnimatedContainer(
                                                duration: const Duration(
                                                    milliseconds: 160),
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: c.maxWidth < 340
                                                        ? 7
                                                        : 12,
                                                    vertical: 10),
                                                decoration: BoxDecoration(
                                                    color: view == item.$2
                                                        ? theme
                                                            .colorScheme.surface
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(item.$1,
                                                          size: 17,
                                                          color: view == item.$2
                                                              ? theme
                                                                  .colorScheme
                                                                  .primary
                                                              : theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant),
                                                      const SizedBox(width: 5),
                                                      Text(item.$2,
                                                          style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight: view ==
                                                                      item.$2
                                                                  ? FontWeight
                                                                      .w700
                                                                  : FontWeight
                                                                      .normal))
                                                    ]))))
                                ]));
                            final filters =
                                Wrap(spacing: 8, runSpacing: 8, children: [
                              _menu(
                                  'Prioritas: $priorityFilter',
                                  ['Semua', 'High', 'Medium', 'Low'],
                                  (v) => setState(() => priorityFilter = v)),
                              _menu(
                                  'Urut: $sort',
                                  ['Terbaru', 'Deadline', 'Priority'],
                                  (v) => setState(() => sort = v)),
                            ]);
                            return c.maxWidth >= 820
                                ? Row(children: [tabs, const Spacer(), filters])
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        tabs,
                                        const SizedBox(height: 10),
                                        filters
                                      ]);
                          }),
                          const SizedBox(height: 22),
                          Row(children: [
                            Expanded(
                                child: Text('${visible.length} tugas',
                                    style: theme.textTheme.titleMedium)),
                            WorkspaceTag(
                                label:
                                    '${tasks.where((t) => t.done).length}/${tasks.length} selesai',
                                color: priorityColor(context, 'Low'))
                          ]),
                          const SizedBox(height: 10),
                          if (syncWarning)
                            Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                    'Koneksi terputus. Menyambungkan kembali…',
                                    style: TextStyle(
                                        color: theme.colorScheme.error))),
                          if (busy) const LinearProgressIndicator(minHeight: 2),
                          if (error != null)
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Text(error!,
                                    style: TextStyle(
                                        color: theme.colorScheme.error))),
                          if (visible.isEmpty && !busy && error == null)
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 28),
                                child: Column(children: [
                                  Icon(Icons.inbox_outlined,
                                      size: 36,
                                      color:
                                          theme.colorScheme.onSurfaceVariant),
                                  const SizedBox(height: 8),
                                  Text(tasks.isEmpty
                                      ? 'Belum ada tugas'
                                      : 'Tidak ada hasil'),
                                  TextButton.icon(
                                      onPressed: () => edit(),
                                      icon: const Icon(Icons.add),
                                      label: const Text('Tugas baru')),
                                ])),
                          if (visible.isNotEmpty)
                            LayoutBuilder(builder: (context, c) {
                              if (view == 'Table')
                                return c.maxWidth >= 690
                                    ? table(visible)
                                    : Column(children: [
                                        for (final task in visible)
                                          mobileRow(task)
                                      ]);
                              if (view == 'Board') {
                                final columns = [
                                  boardColumn('Belum',
                                      visible.where((t) => !t.done).toList()),
                                  boardColumn('Selesai',
                                      visible.where((t) => t.done).toList())
                                ];
                                return c.maxWidth >= 650
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                            Expanded(child: columns[0]),
                                            const SizedBox(width: 12),
                                            Expanded(child: columns[1])
                                          ])
                                    : Column(children: [
                                        columns[0],
                                        const SizedBox(height: 12),
                                        columns[1]
                                      ]);
                              }
                              final two =
                                  MediaQuery.sizeOf(context).width >= 1000 &&
                                      c.maxWidth >= 650;
                              final w =
                                  two ? (c.maxWidth - 12) / 2 : c.maxWidth;
                              return Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    for (final task in visible)
                                      SizedBox(width: w, child: card(task))
                                  ]);
                            }),
                          const SizedBox(height: 12),
                        ])))));
  }

  Widget statusTag(TaskItem t) => WorkspaceTag(
      label: t.done ? 'Selesai' : 'Belum',
      icon: Icons.circle,
      color: t.done
          ? priorityColor(context, 'Low')
          : Theme.of(context).colorScheme.onSurfaceVariant);
  Widget table(List<TaskItem> items) => GlassPanel(
      padding: const EdgeInsets.all(12),
      child: Table(
          columnWidths: const {
            0: FlexColumnWidth(3),
            1: FixedColumnWidth(110),
            2: FixedColumnWidth(95),
            3: FixedColumnWidth(126),
            4: FixedColumnWidth(48)
          },
          border: TableBorder(
              horizontalInside: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant),
              bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant)),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(children: [
              for (final x in [
                'Nama tugas',
                'Status',
                'Prioritas',
                'Deadline',
                ''
              ])
                Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(x,
                        style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)))
            ]),
            for (final t in items)
              TableRow(children: [
                InkWell(
                    onTap: busy ? null : () => edit(t),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        child: Row(children: [
                          Checkbox(
                              value: t.done,
                              onChanged: busy
                                  ? null
                                  : (v) => mutate(() =>
                                      TaskApiService.updateTask(
                                          t.id, {'done': v ?? false}))),
                          const Icon(Icons.description_outlined, size: 17),
                          const SizedBox(width: 7),
                          Expanded(
                              child: Text(t.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)))
                        ]))),
                Padding(padding: const EdgeInsets.all(8), child: statusTag(t)),
                Padding(
                    padding: const EdgeInsets.all(8),
                    child: WorkspaceTag(
                        label: t.priority,
                        color: priorityColor(context, t.priority))),
                Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                        t.deadline == null
                            ? '—'
                            : TaskItem.dateString(t.deadline!),
                        style: const TextStyle(fontSize: 12))),
                taskMenu(t),
              ]),
          ]));
  Widget taskMenu(TaskItem t) => PopupMenuButton<String>(
      enabled: !busy,
      tooltip: 'Opsi tugas',
      onSelected: (v) {
        if (v == 'edit') {
          edit(t);
        } else {
          remove(t);
        }
      },
      itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Buka / edit')),
            PopupMenuItem(value: 'delete', child: Text('Hapus'))
          ]);
  Widget mobileRow(TaskItem t) => Column(children: [
        ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: busy ? null : () => edit(t),
            leading: Checkbox(
                value: t.done,
                onChanged: busy
                    ? null
                    : (v) => mutate(() =>
                        TaskApiService.updateTask(t.id, {'done': v ?? false}))),
            title: Text(t.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Wrap(spacing: 6, runSpacing: 4, children: [
              statusTag(t),
              WorkspaceTag(
                  label: t.priority, color: priorityColor(context, t.priority)),
              if (t.deadline != null) Text(TaskItem.dateString(t.deadline!))
            ]),
            trailing: taskMenu(t)),
        const Divider(height: 1)
      ]);
  Widget boardColumn(String label, List<TaskItem> items) => GlassPanel(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          WorkspaceTag(
              label: label,
              color: label == 'Selesai' ? priorityColor(context, 'Low') : null),
          const SizedBox(width: 8),
          Text('${items.length}'),
          const Spacer()
        ]),
        const SizedBox(height: 10),
        for (final task in items)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: card(task)),
        if (items.isEmpty)
          const Padding(
              padding: EdgeInsets.all(10), child: Text('Belum ada tugas')),
      ]));
  Widget _menu(String title, List<String> choices,
          ValueChanged<String> onSelected) =>
      PopupMenuButton<String>(
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final choice in choices)
            PopupMenuItem(value: choice, child: Text(choice))
        ],
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
                border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context)
                    .colorScheme
                    .surface
                    .withValues(alpha: .72)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(title),
              const SizedBox(width: 8),
              const Icon(Icons.expand_more, size: 18)
            ])),
      );
  Widget card(TaskItem task) {
    final theme = Theme.of(context);
    final overdue = !task.done &&
        task.deadline != null &&
        task.deadline!.isBefore(DateUtils.dateOnly(DateTime.now()));
    return GlassPanel(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 26,
                height: 5,
                decoration: BoxDecoration(
                    color: priorityColor(context, task.priority),
                    borderRadius: BorderRadius.circular(5))),
            const Spacer(),
            WorkspaceTag(
                label: task.priority,
                color: priorityColor(context, task.priority))
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Checkbox(
                value: task.done,
                onChanged: busy
                    ? null
                    : (v) => mutate(() => TaskApiService.updateTask(
                        task.id, {'done': v ?? false}))),
            Expanded(
                child: InkWell(
                    onTap: busy ? null : () => edit(task),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Text(task.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration: task.done
                                    ? TextDecoration.lineThrough
                                    : null))))),
            PopupMenuButton<String>(
                enabled: !busy,
                tooltip: 'Opsi tugas',
                onSelected: (v) {
                  if (v == 'edit') {
                    edit(task);
                  } else {
                    remove(task);
                  }
                },
                itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus'))
                    ])
          ]),
          if (task.note.isNotEmpty)
            Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: Text(task.note,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                WorkspaceTag(
                    label: task.done ? 'Selesai' : 'Belum',
                    icon: task.done
                        ? Icons.check_circle_outline
                        : Icons.schedule),
                WorkspaceTag(
                    label: task.deadline == null
                        ? 'Tanpa deadline'
                        : TaskItem.dateString(task.deadline!),
                    icon: Icons.calendar_today_outlined,
                    color: overdue ? theme.colorScheme.error : null),
                if (overdue)
                  WorkspaceTag(
                      label: 'Terlambat', color: theme.colorScheme.error),
              ])),
        ]));
  }
}

class _TaskDialog extends StatefulWidget {
  final TaskItem? task;
  const _TaskDialog({this.task});
  @override
  State<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<_TaskDialog> {
  final key = GlobalKey<FormState>();
  late final TextEditingController title, note;
  late String priority;
  DateTime? deadline;
  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.task?.title);
    note = TextEditingController(text: widget.task?.note);
    priority = widget.task?.priority ?? 'Medium';
    deadline = widget.task?.deadline;
  }

  @override
  void dispose() {
    title.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          title: Text(widget.task == null ? 'Tambah tugas' : 'Detail tugas'),
          content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                  child: Form(
                      key: key,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        TextFormField(
                            controller: title,
                            maxLength: 255,
                            decoration:
                                const InputDecoration(labelText: 'Judul tugas'),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Judul wajib diisi'
                                : null),
                        const SizedBox(height: 10),
                        TextFormField(
                            controller: note,
                            maxLines: 3,
                            maxLength: 4000,
                            decoration:
                                const InputDecoration(labelText: 'Catatan')),
                        const SizedBox(height: 10),
                        const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Priority')),
                        Wrap(spacing: 8, children: [
                          for (final p in ['Low', 'Medium', 'High'])
                            ChoiceChip(
                                label: Text(p),
                                selected: priority == p,
                                onSelected: (_) => setState(() => priority = p))
                        ]),
                        const SizedBox(height: 8),
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.calendar_today),
                            title: Text(deadline == null
                                ? 'Pilih deadline'
                                : TaskItem.dateString(deadline!)),
                            trailing: deadline == null
                                ? null
                                : IconButton(
                                    onPressed: () =>
                                        setState(() => deadline = null),
                                    icon: const Icon(Icons.clear)),
                            onTap: () async {
                              final date = await showDatePicker(
                                  context: context,
                                  initialDate: deadline ?? DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime(2100));
                              if (date != null && mounted)
                                setState(() => deadline = date);
                            }),
                      ])))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () {
                  if (key.currentState!.validate())
                    Navigator.pop(context, {
                      'title': title.text.trim(),
                      'note': note.text.trim(),
                      'priority': priority,
                      'deadline': deadline == null
                          ? null
                          : TaskItem.dateString(deadline!)
                    });
                },
                child: const Text('Simpan'))
          ]);
}
