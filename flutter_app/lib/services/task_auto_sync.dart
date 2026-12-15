import 'dart:async';
import 'package:flutter/widgets.dart';
import '../models/task_item.dart';

/// Poll only while the page exists and the application is visible.
class TaskAutoSync with WidgetsBindingObserver {
  TaskAutoSync(this.refresh);

  final Future<void> Function() refresh;
  static const interval = Duration(seconds: 3);
  Timer? _timer;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || _visible(state)) _schedule();
  }

  bool _visible(AppLifecycleState state) =>
      state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => unawaited(refresh()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_started) return;
    _timer?.cancel();
    _timer = null;
    if (_visible(state)) {
      unawaited(refresh());
      _schedule();
    }
  }

  void dispose() {
    if (!_started) return;
    _started = false;
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
  }
}

/// The API returns the full snapshot, including deletions and status updates.
bool sameTaskSnapshot(List<TaskItem> a, List<TaskItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.id != y.id ||
        x.title != y.title ||
        x.note != y.note ||
        x.priority != y.priority ||
        x.deadline != y.deadline ||
        x.done != y.done) return false;
  }
  return true;
}
