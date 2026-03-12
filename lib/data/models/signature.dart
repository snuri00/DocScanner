class Signature {
  final String id;
  final String imagePath;
  final DateTime createdAt;

  Signature({
    required this.id,
    required this.imagePath,
    required this.createdAt,
  });

  factory Signature.fromMap(Map<String, dynamic> map) => Signature(
        id: map['id'] as String,
        imagePath: map['image_path'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'image_path': imagePath,
        'created_at': createdAt.toIso8601String(),
      };
}
