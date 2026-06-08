import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'todo_entry.dart';

class TodoRepository {
  TodoRepository(this.box);

  final Box box;
  static const String api = 'https://jsonplaceholder.typicode.com/todos';

  List<TodoEntry> readCache() {
    final items = box.values
        .whereType<Map>()
        .map((value) => TodoEntry.fromMap(Map<String, dynamic>.from(value)))
        .toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> saveAll(List<TodoEntry> items) async {
    await box.clear();
    for (final item in items) {
      await box.put(item.id, item.toMap());
    }
  }

  Future<List<TodoEntry>> fetchRemote({int limit = 8}) async {
    final response = await http
        .get(Uri.parse('$api?_limit=$limit'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception('Remote fetch failed');
    }

    final data = jsonDecode(response.body) as List;
    return data.cast<Map<String, dynamic>>().map(TodoEntry.fromRemote).toList();
  }

  Future<TodoEntry> syncItem(TodoEntry item) async {
    final uri = item.remoteId == null
        ? Uri.parse(api)
        : Uri.parse('$api/${item.remoteId}');
    final body = jsonEncode({
      'title': item.title,
      'completed': item.done,
      'userId': 1,
    });

    final response = item.remoteId == null
        ? await http.post(uri, headers: _headers, body: body)
        : await http.patch(uri, headers: _headers, body: body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Sync failed');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    return item.copyWith(
      synced: true,
      remoteId: data['id'] as int? ?? item.remoteId,
    );
  }

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };
}
