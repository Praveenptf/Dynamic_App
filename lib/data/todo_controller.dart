import 'dart:async';
import 'package:flutter/material.dart';
import 'todo_entry.dart';
import 'todo_repository.dart';

class TodoController extends ChangeNotifier {
  TodoController(this.repository);

  final TodoRepository repository;
  final List<TodoEntry> _items = [];
  Timer? _timer;
  bool _started = false;
  bool _loading = true;
  String _status = 'Loading local cache';
  DateTime? _lastSync;

  List<TodoEntry> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String get status => _status;
  DateTime? get lastSync => _lastSync;
  int get pendingCount => _items.where((item) => !item.synced).length;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _loading = true;
    _items
      ..clear()
      ..addAll(repository.readCache());
    notifyListeners();
    await refreshRemote();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => syncPending());
  }

  Future<void> refreshRemote() async {
    _loading = true;
    notifyListeners();
    try {
      final remote = await repository.fetchRemote();
      final pending = _items.where((item) => !item.synced).toList();
      final merged = <String, TodoEntry>{};
      for (final item in remote) {
        merged[item.syncKey] = item;
      }
      for (final item in pending) {
        merged[item.syncKey] = item;
      }
      _items
        ..clear()
        ..addAll(
          merged.values.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
      await repository.saveAll(_items);
      _status = 'Loaded remote data';
      _lastSync = DateTime.now();
    } catch (_) {
      _status = _items.isEmpty
          ? 'Offline, using empty cache'
          : 'Offline, using local cache';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> addTodo(String title) async {
    final item = TodoEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      done: false,
      synced: false,
      createdAt: DateTime.now(),
    );
    _items.insert(0, item);
    await repository.saveAll(_items);
    _status = 'Saved locally';
    notifyListeners();
    await syncPending();
  }

  Future<void> toggleDone(TodoEntry item, bool value) async {
    final index = _items.indexWhere((entry) => entry.id == item.id);
    if (index == -1) return;
    _items[index] = item.copyWith(done: value, synced: false);
    await repository.saveAll(_items);
    _status = 'Updated locally';
    notifyListeners();
    await syncPending();
  }

  Future<void> syncPending() async {
    final dirty = _items.where((item) => !item.synced).toList();
    if (dirty.isEmpty) return;

    try {
      for (var index = 0; index < _items.length; index++) {
        final current = _items[index];
        if (!current.synced) {
          _items[index] = await repository.syncItem(current);
          await repository.saveAll(_items);
        }
      }
      _status = 'Synced with server';
      _lastSync = DateTime.now();
      notifyListeners();
    } catch (_) {
      _status = 'Offline, ${dirty.length} item(s) waiting';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
