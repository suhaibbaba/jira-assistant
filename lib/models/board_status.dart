/// A status a ticket can have, as Jira's board defines it.
class BoardStatus {
  final String name;

  /// Jira's own grouping: "new", "indeterminate" (in progress) or "done".
  final String category;

  const BoardStatus(this.name, this.category);

  factory BoardStatus.fromJira(Map<String, dynamic> j) => BoardStatus(
        (j['name'] ?? '').toString(),
        (j['statusCategory']?['key'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {'name': name, 'category': category};

  factory BoardStatus.fromJson(Map<String, dynamic> j) =>
      BoardStatus(j['name'] ?? '', j['category'] ?? '');
}

/// A move Jira's workflow allows for one ticket right now.
class StatusTransition {
  final String id;
  final BoardStatus to;

  /// Jira asks for more input for this move, so it has to be done there.
  final bool needsJira;

  const StatusTransition(
      {required this.id, required this.to, this.needsJira = false});

  factory StatusTransition.fromJira(Map<String, dynamic> j) {
    final fields = (j['fields'] as Map? ?? {}).values.whereType<Map>();
    return StatusTransition(
      id: j['id'].toString(),
      to: BoardStatus.fromJira(j['to'] as Map<String, dynamic>),
      needsJira: fields
          .any((f) => f['required'] == true && f['hasDefaultValue'] != true),
    );
  }
}
