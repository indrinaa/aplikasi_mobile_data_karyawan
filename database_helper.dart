import 'package:package_saya/karyawan.dart';
import 'package:path/path.dart'; // untuk menggabungkan path folder + nama file
import 'package:sqflite/sqflite.dart'; // package database SQLite

// Class pembantu untuk semua operasi database (Create, Read, Update, Delete).
class DatabaseHelper {
  // Singleton: hanya ada satu objek DatabaseHelper di seluruh aplikasi,
  // dipanggil lewat DatabaseHelper.instance.
  static final instance = DatabaseHelper._();
  DatabaseHelper._(); // constructor private agar tidak bisa dibuat dari luar

  Database? _db; // menyimpan koneksi database yang sudah dibuka

  // Mengambil koneksi database.
  // Jika belum pernah dibuka (_db masih null), database dibuka/dibuat dulu.
  Future<Database> get db async {
    return _db ??= await openDatabase(
      // File baru (karyawan.db) agar tidak bentrok dengan items.db lama.
      join(await getDatabasesPath(), 'karyawan.db'),
      version: 1,
      // onCreate hanya dijalankan sekali, saat file database pertama kali dibuat.
      onCreate: (db, version) => db.execute('''
        CREATE TABLE karyawan (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT NOT NULL,
          jabatan TEXT,
          departemen TEXT,
          gaji INTEGER,
          no_hp TEXT,
          email TEXT
        )
      '''),
    );
  }

  // READ: mengambil data karyawan, diubah menjadi List<Karyawan>.
  // Jika keyword diisi, data difilter berdasarkan nama/jabatan/departemen.
  // Memakai parameter (?) + whereArgs agar aman dari SQL Injection.
  Future<List<Karyawan>> readAll({String keyword = ''}) async {
    final database = await db;
    final key = keyword.trim();
    final rows = key.isEmpty
        ? await database.query('karyawan', orderBy: 'nama COLLATE NOCASE')
        : await database.query(
            'karyawan',
            where: 'nama LIKE ? OR jabatan LIKE ? OR departemen LIKE ?',
            whereArgs: ['%$key%', '%$key%', '%$key%'],
            orderBy: 'nama COLLATE NOCASE',
          );
    return rows.map(Karyawan.fromMap).toList();
  }

  // CREATE: menambahkan karyawan baru ke tabel.
  Future<void> create(Karyawan k) async =>
      (await db).insert('karyawan', k.toMap());

  // UPDATE: mengubah data karyawan berdasarkan id-nya.
  Future<void> update(Karyawan k) async => (await db).update(
    'karyawan',
    k.toMap(),
    where: 'id = ?', // tanda ? diganti dengan nilai di whereArgs
    whereArgs: [k.id],
  );

  // DELETE: menghapus karyawan berdasarkan id.
  Future<void> delete(int id) async =>
      (await db).delete('karyawan', where: 'id = ?', whereArgs: [id]);
}
