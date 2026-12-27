/// Helper SQLite untuk penyimpanan lokal katalog film dan daftar lokasi (Modul 11 & 14).
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/models/lokasi_place.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'mymovielist.db';
  static const int _dbVersion = 1;
  static const String tableFilms = 'films';
  static const String tableLokasi = 'lokasi_bioskop';

  Database? _database;

  /// Membuka atau mengembalikan instance basis data SQLite.
  Future<Database> db() async {
    if (_database != null) return _database!;
    final String dbPath = await getDatabasesPath();
    final String fullPath = p.join(dbPath, _dbName);

    _database = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (Database database, int version) async {
        await createTable(database);
      },
    );
    return _database!;
  }

  /// Membuat tabel `films` dan `lokasi_bioskop`, lalu mengisi data awal katalog film.
  Future<void> createTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $tableFilms (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        genre TEXT NOT NULL,
        rating REAL NOT NULL,
        tgl_tonton TEXT NOT NULL,
        catatan TEXT,
        poster_path TEXT,
        lokasi_alamat TEXT,
        lokasi_lat REAL,
        lokasi_lng REAL
      )
    ''');

    await database.execute('''
      CREATE TABLE IF NOT EXISTS $tableLokasi (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Seed data awal aplikasi UTS saat database pertama kali dibuat.
    final List<Film> seedFilms = [
      Film(
        id: 'film-1',
        judul: 'Interstellar',
        genre: 'Sci-Fi',
        rating: 9.5,
        tglTonton: DateTime(2026, 10, 12),
        catatan: 'Visual luar angkasa dan musik Hans Zimmer sangat epik.',
      ),
      Film(
        id: 'film-2',
        judul: 'The Dark Knight',
        genre: 'Action',
        rating: 9.0,
        tglTonton: DateTime(2026, 10, 18),
        catatan: 'Akting Joker legendaris dengan alur cerita penuh ketegangan.',
      ),
      Film(
        id: 'film-3',
        judul: 'Parasite',
        genre: 'Drama',
        rating: 8.5,
        tglTonton: DateTime(2026, 10, 25),
        catatan: 'Kritik sosial yang tajam dengan plot twist tak terduga.',
      ),
      Film(
        id: 'film-4',
        judul: 'Agak Laen',
        genre: 'Comedy',
        rating: 8.0,
        tglTonton: DateTime(2026, 11, 2),
        catatan: 'Komedi segar tentang rumah hantu yang penuh kekacauan.',
      ),
      Film(
        id: 'film-5',
        judul: 'A Quiet Place',
        genre: 'Horror',
        rating: 8.0,
        tglTonton: DateTime(2026, 11, 10),
        catatan: 'Ketegangan luar biasa dengan dialog yang sangat minimal.',
      ),
    ];

    for (final film in seedFilms) {
      await database.insert(
        tableFilms,
        film.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  /// Menambahkan satu data [Film] ke tabel `films`.
  Future<int> addItem(Film film) async {
    final Database database = await db();
    return database.insert(
      tableFilms,
      film.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Membaca seluruh data film dari tabel `films`.
  Future<List<Film>> readItem() async {
    final Database database = await db();
    final List<Map<String, dynamic>> rows = await database.query(
      tableFilms,
      orderBy: 'tgl_tonton DESC',
    );
    return rows.map(Film.fromMap).toList();
  }

  /// Memperbarui satu data [Film] berdasarkan `id`.
  Future<int> updateItem(Film film) async {
    final Database database = await db();
    return database.update(
      tableFilms,
      film.toMap(),
      where: 'id = ?',
      whereArgs: [film.id],
    );
  }

  /// Menghapus satu data film berdasarkan `id`.
  Future<int> deleteItem(String id) async {
    final Database database = await db();
    return database.delete(
      tableFilms,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Operasi Lokasi Bioskop / Tempat Nonton (Modul 14) ---

  /// Menambahkan lokasi baru ke tabel `lokasi_bioskop`.
  Future<int> addLocation(LokasiPlace place) async {
    final Database database = await db();
    return database.insert(
      tableLokasi,
      place.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Membaca seluruh lokasi tersimpan dari tabel `lokasi_bioskop`.
  Future<List<LokasiPlace>> readLocations() async {
    final Database database = await db();
    final List<Map<String, dynamic>> rows = await database.query(
      tableLokasi,
      orderBy: 'created_at DESC',
    );
    return rows.map(LokasiPlace.fromMap).toList();
  }

  /// Menghapus lokasi berdasarkan `id`.
  Future<int> deleteLocation(String id) async {
    final Database database = await db();
    return database.delete(
      tableLokasi,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
