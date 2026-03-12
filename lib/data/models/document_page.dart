class DocumentPage {
  final String id;
  final String documentId;
  final int pageIndex;
  final String originalImagePath;
  final String? processedImagePath;
  final String filterType;
  final String? signaturePath;
  final double? signatureX;
  final double? signatureY;
  final double? signatureWidth;
  final double? signatureHeight;

  DocumentPage({
    required this.id,
    required this.documentId,
    required this.pageIndex,
    required this.originalImagePath,
    this.processedImagePath,
    this.filterType = 'original',
    this.signaturePath,
    this.signatureX,
    this.signatureY,
    this.signatureWidth,
    this.signatureHeight,
  });

  String get displayImagePath => processedImagePath ?? originalImagePath;

  factory DocumentPage.fromMap(Map<String, dynamic> map) => DocumentPage(
        id: map['id'] as String,
        documentId: map['document_id'] as String,
        pageIndex: map['page_index'] as int,
        originalImagePath: map['original_image_path'] as String,
        processedImagePath: map['processed_image_path'] as String?,
        filterType: map['filter_type'] as String? ?? 'original',
        signaturePath: map['signature_path'] as String?,
        signatureX: map['signature_x'] as double?,
        signatureY: map['signature_y'] as double?,
        signatureWidth: map['signature_width'] as double?,
        signatureHeight: map['signature_height'] as double?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'document_id': documentId,
        'page_index': pageIndex,
        'original_image_path': originalImagePath,
        'processed_image_path': processedImagePath,
        'filter_type': filterType,
        'signature_path': signaturePath,
        'signature_x': signatureX,
        'signature_y': signatureY,
        'signature_width': signatureWidth,
        'signature_height': signatureHeight,
      };

  DocumentPage copyWith({
    String? id,
    String? documentId,
    int? pageIndex,
    String? originalImagePath,
    String? processedImagePath,
    bool clearProcessed = false,
    String? filterType,
    String? signaturePath,
    bool clearSignature = false,
    double? signatureX,
    double? signatureY,
    double? signatureWidth,
    double? signatureHeight,
  }) =>
      DocumentPage(
        id: id ?? this.id,
        documentId: documentId ?? this.documentId,
        pageIndex: pageIndex ?? this.pageIndex,
        originalImagePath: originalImagePath ?? this.originalImagePath,
        processedImagePath:
            clearProcessed ? null : (processedImagePath ?? this.processedImagePath),
        filterType: filterType ?? this.filterType,
        signaturePath:
            clearSignature ? null : (signaturePath ?? this.signaturePath),
        signatureX: clearSignature ? null : (signatureX ?? this.signatureX),
        signatureY: clearSignature ? null : (signatureY ?? this.signatureY),
        signatureWidth:
            clearSignature ? null : (signatureWidth ?? this.signatureWidth),
        signatureHeight:
            clearSignature ? null : (signatureHeight ?? this.signatureHeight),
      );
}
