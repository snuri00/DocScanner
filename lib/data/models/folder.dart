class Folder {
  final String id;
  final String name;
  final DateTime createdAt;

  Folder({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory Folder.fromMap(Map<String, dynamic> map) => Folder(
        id: map['id'] as String,
        name: map['name'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
      };

  Folder copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
  }) =>
      Folder(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
}
