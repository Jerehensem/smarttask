import 'package:flutter_test/flutter_test.dart';
import 'package:smarttask/models/task_item.dart';

void main() {
  test('Parse MySQL JSON', () {
    final item = TaskItem.fromJson({
      'id': '3',
      'title': 'Demo',
      'note': null,
      'priority': 'High',
      'deadline': '2026-12-20',
      'done': '1'
    });
    expect(item.id, 3);
    expect(item.done, true);
    expect(item.note, '');
    expect(item.priority, 'High');
    expect(TaskItem.dateString(item.deadline!), '2026-12-20');
  });
  test('Null deadline and incomplete status', () {
    final item = TaskItem.fromJson(
        {'id': 1, 'title': 'Demo', 'done': 0, 'deadline': null});
    expect(item.deadline, isNull);
    expect(item.done, false);
    expect(item.priority, 'Medium');
  });
}
