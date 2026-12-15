import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/task_item.dart';

class TaskApiService {
  TaskApiService._();
  static Uri endpoint([int? id]) {
    final base = AppConfig.apiBaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final url = Uri.tryParse(base);
    if (url == null ||
        !['http', 'https'].contains(url.scheme) ||
        url.host.isEmpty) {
      throw Exception(
          'API belum dikonfigurasi. Jalankan dengan --dart-define=API_BASE_URL=https://domain/ukmc_api');
    }
    final uri = Uri.parse('$base/tasks.php');
    return id == null ? uri : uri.replace(queryParameters: {'id': '$id'});
  }

  static const headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  };
  static Map<String, dynamic> checked(http.Response response, int status) {
    dynamic body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw Exception(
          'Respons API bukan JSON (HTTP ${response.statusCode}). Periksa URL dan hosting.');
    }
    if (response.statusCode != status ||
        body is! Map<String, dynamic> ||
        body['success'] != true) {
      throw Exception(body is Map
          ? (body['message'] ?? 'HTTP ${response.statusCode}')
          : 'HTTP ${response.statusCode}');
    }
    return body;
  }

  static Future<List<TaskItem>> fetchTasks() async {
    // Unique GET URL avoids stale HTTP/browser cache; PHP ignores _sync.
    final uri = endpoint().replace(queryParameters: {
      '_sync': DateTime.now().microsecondsSinceEpoch.toString(),
    });
    final r = await http.get(uri).timeout(const Duration(seconds: 20));
    final body = checked(r, 200);
    return (body['data'] as List)
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> createTask(Map<String, dynamic> data) async {
    checked(
        await http
            .post(endpoint(), headers: headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 20)),
        201);
  }

  static Future<void> updateTask(int id, Map<String, dynamic> data) async {
    checked(
        await http
            .patch(endpoint(id), headers: headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 20)),
        200);
  }

  static Future<void> deleteTask(int id) async {
    checked(
        await http.delete(endpoint(id)).timeout(const Duration(seconds: 20)),
        200);
  }
}
