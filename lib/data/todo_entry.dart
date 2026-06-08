class TodoEntry {
  TodoEntry({
    required this.id,
    required this.title,
    required this.done,
    required this.synced,
    required this.createdAt,
    this.remoteId,
  });

  final String id;
  final String title;
  final bool done;
  final bool synced;
  final DateTime createdAt;
  final int? remoteId;

  String get syncKey => remoteId?.toString() ?? id;

  TodoEntry copyWith({
    String? id,
    String? title,
    bool? done,
    bool? synced,
    DateTime? createdAt,
    int? remoteId,
  }) {
    return TodoEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
      remoteId: remoteId ?? this.remoteId,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'done': done,
        'synced': synced,
        'createdAt': createdAt.toIso8601String(),
        'remoteId': remoteId,
      };

  factory TodoEntry.fromMap(Map<String, dynamic> map) {
    return TodoEntry(
      id: map['id'] as String,
      title: map['title'] as String,
      done: map['done'] as bool? ?? false,
      synced: map['synced'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      remoteId: map['remoteId'] as int?,
    );
  }

  factory TodoEntry.fromRemote(Map<String, dynamic> map) {
    return TodoEntry(
      id: 'remote_${map['id']}',
      title: map['title'] as String? ?? '',
      done: map['completed'] as bool? ?? false,
      synced: true,
      createdAt: DateTime.now(),
      remoteId: map['id'] as int?,
    );
  }
}
