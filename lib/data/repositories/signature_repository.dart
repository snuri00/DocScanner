import '../database/database_helper.dart';
import '../models/signature.dart';

class SignatureRepository {
  Future<List<Signature>> getAllSignatures() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('signatures', orderBy: 'created_at DESC');
    return maps.map((m) => Signature.fromMap(m)).toList();
  }

  Future<void> insertSignature(Signature signature) async {
    final db = await DatabaseHelper.database;
    await db.insert('signatures', signature.toMap());
  }

  Future<void> deleteSignature(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('signatures', where: 'id = ?', whereArgs: [id]);
  }
}
