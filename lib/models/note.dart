class Note {
  const Note({
    required this.id,
    required this.title,
    this.body = '',
    this.tags = const [],
    this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final List<String> tags;
  final DateTime? updatedAt;

  Note copyWith({String? title, String? body, List<String>? tags}) => Note(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    tags: tags ?? this.tags,
    updatedAt: DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'tags': tags,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    body: (json['body'] as String?) ?? '',
    tags: ((json['tags'] as List?) ?? const []).cast<String>(),
    updatedAt: json['updatedAt'] == null
        ? null
        : DateTime.parse(json['updatedAt'] as String),
  );

  @override
  String toString() => 'Note($id, $title)';
}
