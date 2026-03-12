class Document {
  final String id;
  final String name;
  final String? folderId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int pageCount;
  final String? thumbnailPath;
  final String? pdfPath;

  Document({
    required this.id,
    required this.name,
    this.folderId,
    required this.createdAt,
    required this.updatedAt,
    this.pageCount = 0,
    this.thumbnailPath,
    this.pdfPath,
  });

  factory Document.fromMap(Map<String, dynamic> map) => Document(
        id: map['id'] as String,
        name: map['name'] as String,
        folderId: map['folder_id'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
        pageCount: map['page_count'] as int? ?? 0,
        thumbnailPath: map['thumbnail_path'] as String?,
        pdfPath: map['pdf_path'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'folder_id': folderId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'page_count': pageCount,
        'thumbnail_path': thumbnailPath,
        'pdf_path': pdfPath,
      };

  Document copyWith({
    String? id,
    String? name,
    String? folderId,
    bool clearFolder = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? pageCount,
    String? thumbnailPath,
    String? pdfPath,
  }) =>
      Document(
        id: id ?? this.id,
        name: name ?? this.name,
        folderId: clearFolder ? null : (folderId ?? this.folderId),
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        pageCount: pageCount ?? this.pageCount,
        thumbnailPath: thumbnailPath ?? this.thumbnailPath,
        pdfPath: pdfPath ?? this.pdfPath,
      );
}
