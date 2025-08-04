import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'expenses.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE saldo (
            id INTEGER PRIMARY KEY,
            jumlah REAL
          )
        ''');
        await db.execute('''
          CREATE TABLE transaksi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_barang TEXT,
            harga REAL,
            tanggal TEXT
          )
        ''');
        await db.insert('saldo', {'id': 1, 'jumlah': 500000});
      },
    );
  }

  Future<double> getSaldo() async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query('saldo');
    return result.isNotEmpty ? result.first['jumlah'] : 0.0;
  }

  Future<void> tambahTransaksi(String namaBarang, double harga) async {
    final db = await database;
    await db.insert('transaksi', {
      'nama_barang': namaBarang,
      'harga': harga,
      'tanggal': DateTime.now().toString(),
    });
    await db.execute('UPDATE saldo SET jumlah = jumlah - ?', [harga]);
  }
  Future<void> tambahSaldo(double jumlah) async {
  final db = await database;
  double saldoSekarang = await getSaldo();
  double saldoBaru = saldoSekarang + jumlah;

  await db.update(
    'saldo',
    {'jumlah': saldoBaru},
    where: 'id = ?',
    whereArgs: [1], // Anggap saldo ada di row pertama
  );
}

  Future<void> updateSaldo(double saldoBaru) async {
  final db = await database;
  await db.update(
    'saldo',
    {'jumlah': saldoBaru},
    where: 'id = ?',
    whereArgs: [1], // Pastikan ID saldo selalu 1 atau sesuai dengan implementasi tabel saldo
  );
}


  Future<List<Map<String, dynamic>>> getTransaksi() async {
    final db = await database;
    return await db.query('transaksi', orderBy: 'id DESC');
  }

  Future<void> hapusTransaksi(int id, double harga) async {
    final db = await database;
    await db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
    await db.execute('UPDATE saldo SET jumlah = jumlah + ?', [harga]);
  }
}
