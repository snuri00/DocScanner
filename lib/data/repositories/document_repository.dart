import '../database/database_helper.dart';
import '../models/document.dart';
import '../models/document_page.dart';

class DocumentRepository {
  Future<List<Document>> getAllDocuments() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('documents', orderBy: 'updated_at DESC');
    return maps.map((m) => Document.fromMap(m)).toList();
  }

  Future<List<Document>> getDocumentsByFolder(String folderId) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'documents',
      where: 'folder_id = ?',
      whereArgs: [folderId],
      orderBy: 'updated_at DESC',
    );
    return maps.map((m) => Document.fromMap(m)).toList();
  }

  Future<List<Document>> getDocumentsWithoutFolder() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'documents',
      where: 'folder_id IS NULL',
      orderBy: 'updated_at DESC',
    );
    return maps.map((m) => Document.fromMap(m)).toList();
  }

  Future<Document?> getDocument(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'documents',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Document.fromMap(maps.first);
  }

  Future<void> insertDocument(Document doc) async {
    final db = await DatabaseHelper.database;
    await db.insert('documents', doc.toMap());
  }

  Future<void> updateDocument(Document doc) async {
    final db = await DatabaseHelper.database;
    await db.update(
      'documents',
      doc.toMap(),
      where: 'id = ?',
      whereArgs: [doc.id],
    );
  }

  Future<void> deleteDocument(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('document_pages', where: 'document_id = ?', whereArgs: [id]);
    await db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Document>> searchDocuments(String query) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'documents',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'updated_at DESC',
    );
    return maps.map((m) => Document.fromMap(m)).toList();
  }

  Future<List<DocumentPage>> getPages(String documentId) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'document_pages',
      where: 'document_id = ?',
      whereArgs: [documentId],
      orderBy: 'page_index ASC',
    );
    return maps.map((m) => DocumentPage.fromMap(m)).toList();
  }

  Future<void> insertPage(DocumentPage page) async {
    final db = await DatabaseHelper.database;
    await db.insert('document_pages', page.toMap());
  }

  Future<void> updatePage(DocumentPage page) async {
    final db = await DatabaseHelper.database;
    await db.update(
      'document_pages',
      page.toMap(),
      where: 'id = ?',
      whereArgs: [page.id],
    );
  }

  Future<void> deletePage(String pageId) async {
    final db = await DatabaseHelper.database;
    await db.delete('document_pages', where: 'id = ?', whereArgs: [pageId]);
  }

  Future<void> reorderPages(List<DocumentPage> pages) async {
    final db = await DatabaseHelper.database;
    final batch = db.batch();
    for (var i = 0; i < pages.length; i++) {
      batch.update(
        'document_pages',
        {'page_index': i},
        where: 'id = ?',
        whereArgs: [pages[i].id],
      );
    }
    await batch.commit();
  }
}
