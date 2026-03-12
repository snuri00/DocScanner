import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/document.dart';
import '../data/models/document_page.dart';
import '../data/repositories/document_repository.dart';
import '../services/file_management_service.dart';
import '../services/pdf_service.dart';
import '../core/utils/image_utils.dart';
import 'package:uuid/uuid.dart';

final documentRepositoryProvider = Provider((ref) => DocumentRepository());
final fileManagementServiceProvider = Provider((ref) => FileManagementService());
final pdfServiceProvider = Provider((ref) => PdfService());

final documentsProvider = FutureProvider<List<Document>>((ref) async {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getAllDocuments();
});

final documentProvider = FutureProvider.family<Document?, String>((ref, id) async {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getDocument(id);
});

final documentsByFolderProvider =
    FutureProvider.family<List<Document>, String>((ref, folderId) async {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getDocumentsByFolder(folderId);
});

final documentPagesProvider =
    FutureProvider.family<List<DocumentPage>, String>((ref, documentId) async {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getPages(documentId);
});

final searchDocumentsProvider =
    FutureProvider.family<List<Document>, String>((ref, query) async {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.searchDocuments(query);
});

class DocumentNotifier extends StateNotifier<AsyncValue<void>> {
  final DocumentRepository _repo;
  final FileManagementService _fileService;
  final PdfService _pdfService;
  final Ref _ref;

  DocumentNotifier(this._repo, this._fileService, this._pdfService, this._ref)
      : super(const AsyncValue.data(null));

  Future<Document> createDocument(String name, List<String> imagePaths,
      {String? folderId}) async {
    state = const AsyncValue.loading();
    try {
      const uuid = Uuid();
      final docId = uuid.v4();
      final now = DateTime.now();

      final doc = Document(
        id: docId,
        name: name,
        folderId: folderId,
        createdAt: now,
        updatedAt: now,
        pageCount: imagePaths.length,
      );

      await _repo.insertDocument(doc);

      for (var i = 0; i < imagePaths.length; i++) {
        final savedPath = await _fileService.saveScannedImage(
          imagePaths[i],
          docId,
          i,
        );

        final pageId = uuid.v4();
        final page = DocumentPage(
          id: pageId,
          documentId: docId,
          pageIndex: i,
          originalImagePath: savedPath,
        );
        await _repo.insertPage(page);
      }

      if (imagePaths.isNotEmpty) {
        final thumbnailPath = await _fileService.saveThumbnail(
          imagePaths.first,
          docId,
        );
        final updatedDoc = doc.copyWith(thumbnailPath: thumbnailPath);
        await _repo.updateDocument(updatedDoc);
      }

      _ref.invalidate(documentsProvider);
      state = const AsyncValue.data(null);
      return doc;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteDocument(String id) async {
    await _repo.deleteDocument(id);
    await _fileService.deleteDocument(id);
    _ref.invalidate(documentsProvider);
  }

  Future<void> renameDocument(String id, String newName) async {
    final doc = await _repo.getDocument(id);
    if (doc == null) return;
    await _repo.updateDocument(
      doc.copyWith(name: newName, updatedAt: DateTime.now()),
    );
    _ref.invalidate(documentsProvider);
  }

  Future<void> moveToFolder(String docId, String? folderId) async {
    final doc = await _repo.getDocument(docId);
    if (doc == null) return;
    final oldFolderId = doc.folderId;
    await _repo.updateDocument(
      doc.copyWith(
        folderId: folderId,
        clearFolder: folderId == null,
        updatedAt: DateTime.now(),
      ),
    );
    _ref.invalidate(documentsProvider);
    if (folderId != null) {
      _ref.invalidate(documentsByFolderProvider(folderId));
    }
    if (oldFolderId != null) {
      _ref.invalidate(documentsByFolderProvider(oldFolderId));
    }
  }

  Future<void> addPage(String documentId, String imagePath) async {
    final pages = await _repo.getPages(documentId);
    const uuid = Uuid();
    final page = DocumentPage(
      id: uuid.v4(),
      documentId: documentId,
      pageIndex: pages.length,
      originalImagePath: imagePath,
    );

    final savedPath = await _fileService.saveScannedImage(
      imagePath,
      documentId,
      pages.length,
    );

    await _repo.insertPage(page.copyWith(originalImagePath: savedPath));

    final doc = await _repo.getDocument(documentId);
    if (doc != null) {
      await _repo.updateDocument(
        doc.copyWith(
          pageCount: pages.length + 1,
          updatedAt: DateTime.now(),
        ),
      );
    }

    _ref.invalidate(documentPagesProvider(documentId));
    _ref.invalidate(documentsProvider);
  }

  Future<void> deletePage(String documentId, String pageId) async {
    await _repo.deletePage(pageId);
    final pages = await _repo.getPages(documentId);
    await _repo.reorderPages(pages);

    final doc = await _repo.getDocument(documentId);
    if (doc != null) {
      await _repo.updateDocument(
        doc.copyWith(pageCount: pages.length, updatedAt: DateTime.now()),
      );
    }

    _ref.invalidate(documentPagesProvider(documentId));
    _ref.invalidate(documentsProvider);
  }

  Future<void> reorderPages(String documentId, List<DocumentPage> pages) async {
    await _repo.reorderPages(pages);
    _ref.invalidate(documentPagesProvider(documentId));
  }

  Future<void> applyFilter(
    DocumentPage page,
    FilterType filterType,
    String outputDir,
  ) async {
    final processedPath = await ImageUtils.applyFilter(
      page.originalImagePath,
      filterType,
      outputDir,
    );

    await _repo.updatePage(page.copyWith(
      processedImagePath: filterType == FilterType.original ? null : processedPath,
      clearProcessed: filterType == FilterType.original,
      filterType: filterType.name,
    ));

    _ref.invalidate(documentPagesProvider(page.documentId));
  }

  Future<void> addSignatureToPage(
    DocumentPage page, {
    required String signaturePath,
    required double x,
    required double y,
    required double width,
    required double height,
  }) async {
    await _repo.updatePage(page.copyWith(
      signaturePath: signaturePath,
      signatureX: x,
      signatureY: y,
      signatureWidth: width,
      signatureHeight: height,
    ));
    _ref.invalidate(documentPagesProvider(page.documentId));
  }

  Future<String> generatePdf(String documentId) async {
    final pages = await _repo.getPages(documentId);
    final pageData = pages.map((p) => {
      'imagePath': p.displayImagePath,
      'signaturePath': p.signaturePath,
      'signatureX': p.signatureX,
      'signatureY': p.signatureY,
      'signatureWidth': p.signatureWidth,
      'signatureHeight': p.signatureHeight,
    }).toList();

    final pdfPath = await _pdfService.generatePdfWithSignatures(
      pageData,
      documentId,
    );

    final doc = await _repo.getDocument(documentId);
    if (doc != null) {
      await _repo.updateDocument(doc.copyWith(pdfPath: pdfPath));
    }

    _ref.invalidate(documentProvider(documentId));
    return pdfPath;
  }
}

final documentNotifierProvider =
    StateNotifierProvider<DocumentNotifier, AsyncValue<void>>((ref) {
  return DocumentNotifier(
    ref.watch(documentRepositoryProvider),
    ref.watch(fileManagementServiceProvider),
    ref.watch(pdfServiceProvider),
    ref,
  );
});
