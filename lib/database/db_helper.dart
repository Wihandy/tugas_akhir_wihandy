import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaksi.dart';

class DbHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  initDb() async {
    String path = join(await getDatabasesPath(), 'kasku_db.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE transaksi(id INTEGER PRIMARY KEY AUTOINCREMENT, judul TEXT, jumlah TEXT, tanggal TEXT)",
        );
      },
    );
  }

  Future<int> insertTransaksi(Transaksi t) async {
    var dbClient = await db;
    return await dbClient.insert('transaksi', t.toMap());
  }

  Future<List<Transaksi>> getTransaksi() async {
    var dbClient = await db;
    List<Map<String, dynamic>> maps = await dbClient.query(
      'transaksi',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => Transaksi.fromMap(maps[i]));
  }

  Future<int> updateTransaksi(Transaksi t) async {
    var dbClient = await db;
    return await dbClient.update(
      'transaksi',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> deleteTransaksi(int id) async {
    var dbClient = await db;
    return await dbClient.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }
}
