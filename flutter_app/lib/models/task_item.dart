class TaskItem {
  final int id;
  final String title, note, priority;
  final DateTime? deadline;
  final bool done;
  const TaskItem(
      {required this.id,
      required this.title,
      required this.note,
      required this.priority,
      required this.deadline,
      required this.done});
  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
      id: int.parse(json['id'].toString()),
      title: json['title']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Medium',
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? ''),
      done: json['done'] == true || json['done'].toString() == '1');
  static String dateString(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
