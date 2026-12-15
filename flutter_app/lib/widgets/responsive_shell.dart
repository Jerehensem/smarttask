import 'package:material_ui/material_ui.dart';
import '../screens/dashboard_page.dart';
import '../screens/tasks_page.dart';
import '../screens/about_page.dart';
import '../screens/settings_page.dart';
import '../screens/calendar_page.dart';
import 'workspace_components.dart';

class ResponsiveShell extends StatefulWidget {
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode) onThemeChanged;
  const ResponsiveShell(
      {super.key, required this.themeMode, required this.onThemeChanged});
  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  int index = 0;
  bool collapsed = false;
  static const destinations = [
    NavigationDestination(
        icon: Icon(Icons.grid_view_outlined),
        selectedIcon: Icon(Icons.grid_view_rounded),
        label: 'Home'),
    NavigationDestination(
        icon: Icon(Icons.task_alt_outlined),
        selectedIcon: Icon(Icons.task_alt),
        label: 'Tasks'),
    NavigationDestination(
        icon: Icon(Icons.calendar_month_outlined),
        selectedIcon: Icon(Icons.calendar_month),
        label: 'Calendar'),
    NavigationDestination(
        icon: Icon(Icons.info_outline),
        selectedIcon: Icon(Icons.info),
        label: 'About'),
    NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Settings'),
  ];
  void select(int i) {
    if (i != index) setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final wide = bounds.maxWidth >= 800 && bounds.maxHeight >= 540;
        final extended = wide && !collapsed && bounds.maxWidth >= 1120;
        final pages = [
          DashboardPage(onOpenTasks: () => select(1)),
          const TasksPage(),
          CalendarPage(onOpenTasks: () => select(1)),
          const AboutPage(),
          SettingsPage(mode: widget.themeMode, onChanged: widget.onThemeChanged)
        ];
        final top = Padding(
            padding: EdgeInsets.fromLTRB(wide ? 24 : 14, 10, wide ? 24 : 14, 6),
            child: GlassPanel(
                blur: 14,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                borderRadius: BorderRadius.circular(22),
                child: Row(children: [
                  if (wide && bounds.maxWidth >= 1120)
                    IconButton(
                        tooltip: 'Ubah ukuran sidebar',
                        onPressed: () => setState(() => collapsed = !collapsed),
                        icon: const Icon(Icons.menu_open_rounded)),
                  if (!wide) ...[_mark(), const SizedBox(width: 10)],
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                        Text(
                            wide
                                ? 'Workspace / ${destinations[index].label}'
                                : 'Smart Task',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium),
                        if (!wide)
                          Text('UKMC', style: theme.textTheme.bodySmall),
                      ])),
                  if (wide && bounds.maxWidth >= 1120)
                    Text('Study workspace', style: theme.textTheme.bodySmall),
                  IconButton(
                      tooltip: 'Pengaturan tema',
                      onPressed: () => select(4),
                      icon: Icon(theme.brightness == Brightness.dark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined)),
                ])));
        final content = Column(children: [
          top,
          Expanded(
              child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            child: KeyedSubtree(key: ValueKey(index), child: pages[index]),
          ))
        ]);
        final rail = Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 0, 14),
            child: GlassPanel(
                blur: 16,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                    width: extended ? 210 : 76,
                    child: Column(children: [
                      Row(
                          mainAxisAlignment: extended
                              ? MainAxisAlignment.start
                              : MainAxisAlignment.center,
                          children: [
                            _mark(),
                            if (extended) ...[
                              const SizedBox(width: 10),
                              const Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text('Smart Task',
                                        style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800)),
                                    Text('UKMC', style: TextStyle(fontSize: 11))
                                  ]))
                            ],
                          ]),
                      const SizedBox(height: 18),
                      if (extended)
                        Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                            child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text('WORKSPACE',
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(letterSpacing: 1.6)))),
                      Expanded(
                          child: NavigationRail(
                              selectedIndex: index,
                              onDestinationSelected: select,
                              minWidth: 72,
                              minExtendedWidth: 208,
                              extended: extended,
                              labelType: NavigationRailLabelType.none,
                              destinations: destinations
                                  .map((d) => NavigationRailDestination(
                                      icon: d.icon,
                                      selectedIcon: d.selectedIcon,
                                      label: Text(d.label)))
                                  .toList())),
                      if (extended && bounds.maxHeight > 620)
                        Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: .10),
                                borderRadius: BorderRadius.circular(18)),
                            child: Row(children: [
                              Icon(Icons.school_outlined,
                                  color: scheme.primary, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text('Personal workspace',
                                      style: theme.textTheme.bodySmall))
                            ])),
                    ]))));
        return Scaffold(
            backgroundColor: Colors.transparent,
            body: GlassScaffoldBackground(
                child: SafeArea(
              child: wide
                  ? Row(children: [rail, Expanded(child: content)])
                  : Column(children: [
                      Expanded(child: content),
                      if (MediaQuery.viewInsetsOf(context).bottom == 0)
                        Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                            child: GlassPanel(
                                blur: 18,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 3, vertical: 2),
                                borderRadius: BorderRadius.circular(24),
                                child: NavigationBar(
                                    selectedIndex: index,
                                    destinations: destinations,
                                    onDestinationSelected: select))),
                    ]),
            )));
      });
  Widget _mark() => Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE3FFA4), Color(0xFF8DDCA4)])),
      child:
          const Icon(Icons.check_rounded, size: 26, color: Color(0xFF173B24)));
}
