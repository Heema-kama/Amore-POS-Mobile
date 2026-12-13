import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../utils/password_helper.dart';

class DatabaseHelper {
  // Singleton: seluruh aplikasi memakai satu koneksi yang sama
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  // Tabel pengeluaran (dipakai oleh _onCreate dan _onUpgrade)
  static const _sqlPengeluaran = '''
    CREATE TABLE expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tanggal TEXT NOT NULL,
      kategori TEXT NOT NULL,
      keterangan TEXT,
      jumlah INTEGER NOT NULL,
      user_id INTEGER NOT NULL,
      FOREIGN KEY (user_id) REFERENCES users(id)
    )
  ''';

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pos_amore.db');

    return openDatabase(
      path,
      version: 3,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Aktifkan foreign key (di SQLite default-nya mati)
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Database lama ditambah kolom atau tabel baru sesuai versinya
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN recovery_hash TEXT');
      await db.update('users', {
        'recovery_hash':
            PasswordHelper.hashKode(PasswordHelper.kodePemulihanAwal),
      });
    }
    if (oldVersion < 3) {
      await db.execute(_sqlPengeluaran);
    }
  }

  // Dijalankan SEKALI, saat file database pertama kali dibuat
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        recovery_hash TEXT,
        nama TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE menus (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        nama TEXT NOT NULL,
        harga_jual INTEGER NOT NULL,
        harga_modal INTEGER DEFAULT 0,
        foto TEXT,
        stok_porsi INTEGER NOT NULL DEFAULT 0,
        stok_maks INTEGER NOT NULL DEFAULT 0,
        batas_minimum INTEGER NOT NULL DEFAULT 15,
        is_active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE stock_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        menu_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        jumlah_tambah INTEGER NOT NULL,
        stok_sebelum INTEGER NOT NULL,
        stok_sesudah INTEGER NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (menu_id) REFERENCES menus(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode TEXT NOT NULL UNIQUE,
        user_id INTEGER NOT NULL,
        tanggal TEXT DEFAULT CURRENT_TIMESTAMP,
        tipe_pesanan TEXT DEFAULT 'Makan di Tempat',
        metode_bayar TEXT DEFAULT 'Tunai',
        total INTEGER NOT NULL,
        uang_diterima INTEGER NOT NULL,
        kembalian INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        menu_id INTEGER NOT NULL,
        nama_menu TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        harga_modal INTEGER DEFAULT 0,
        qty INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE CASCADE,
        FOREIGN KEY (menu_id) REFERENCES menus(id)
      )
    ''');

    await db.execute(_sqlPengeluaran);
  }
}