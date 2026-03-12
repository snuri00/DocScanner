import '../database/database_helper.dart';
import '../models/folder.dart';

class FolderRepository {
  Future<List<Folder>> getAllFolders() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('folders', orderBy: 'created_at DESC');
    return maps.map((m) => Folder.fromMap(m)).toList();
  }

  Future<Folder?> getFolder(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'folders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Folder.fromMap(maps.first);
  }

  Future<void> insertFolder(Folder folder) async {
    final db = await DatabaseHelper.database;
    await db.insert('folders', folder.toMap());
  }

  Future<void> updateFolder(Folder folder) async {
    final db = await DatabaseHelper.database;
    await db.update(
      'folders',
      folder.toMap(),
      where: 'id = ?',
      whereArgs: [folder.id],
    );
  }

  Future<void> deleteFolder(String id) async {
    final db = await DatabaseHelper.database;
    await db.update(
      'documents',
      {'folder_id': null},
      where: 'folder_id = ?',
      whereArgs: [id],
    );
    await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getDocumentCount(String folderId) async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM documents WHERE folder_id = ?',
      [folderId],
    );
    return result.first['count'] as int;
  }
}
