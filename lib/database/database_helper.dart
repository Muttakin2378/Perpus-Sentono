import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:perpustakaan_kelompok/models/anggota.dart';
import 'package:perpustakaan_kelompok/models/buku.dart';
import 'package:perpustakaan_kelompok/models/petugas.dart';
import 'package:perpustakaan_kelompok/models/transaksi.dart';
import 'package:perpustakaan_kelompok/models/transaksiDetail.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // INIT DATABASE
  Future<Database> _initDatabase() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, 'perpustakaan.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // CREATE TABLE
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE anggota (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        no_anggota TEXT,
        nama TEXT,
        jenis_kelamin TEXT,
        tempat_lahir TEXT,
        tanggal_lahir TEXT,
        alamat TEXT,
        no_hp TEXT,
        email TEXT,
        status_anggota TEXT,
        tanggal_daftar TEXT
      )
    ''');

    await db.execute('''
  CREATE TABLE buku (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    judul TEXT,
    penulis TEXT,
    penerbit TEXT,
    tahun INTEGER,
    status TEXT
  )
''');

    await db.execute('''
  CREATE TABLE petugas(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT,
  jabatan TEXT,
  no_hp TEXT,
  username TEXT,
  password TEXT,
  status TEXT,
  alamat TEXT
)
''');

    ///Transaksi

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        anggota_id INTEGER,
        petugas_peminjaman_id INTEGER,
        petugas_pengembalian_id INTEGER,
        tgl_pinjam TEXT,
        tgl_jatuh_tempo TEXT,
        tgl_pengembalian TEXT,
        hari_telat INTEGER DEFAULT 0,
        denda INTEGER DEFAULT 0,
        status TEXT DEFAULT 'dipinjam'
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi_detail (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER,
        buku_id INTEGER,
        judul TEXT,
        jumlah INTEGER DEFAULT 1
      )
    ''');

    await db.insert('petugas', {
      'nama': 'takin',
      'jabatan': 'Staff',
      'no_hp': '081234567890',
      'username': 'admin',
      'password': 'admin123',
      'status': 'aktif',
      'alamat': 'Jl. Merdeka No. 1',
    });
  }

  // CRUD ANGGOTA

  Future<int> insertAnggota(Anggota anggota) async {
    final db = await database;
    return await db.insert('anggota', anggota.toMap());
  }

  Future<List<Anggota>> getAnggota() async {
    final db = await database;
    final result = await db.query('anggota', orderBy: 'nama ASC');
    return result.map((e) => Anggota.fromMap(e)).toList();
  }

  Future<int> updateAnggota(Anggota anggota) async {
    final db = await database;
    return await db.update(
      'anggota',
      anggota.toMap(),
      where: 'id = ?',
      whereArgs: [anggota.id],
    );
  }

  Future<int> deleteAnggota(int id) async {
    final db = await database;
    return await db.delete('anggota', where: 'id = ?', whereArgs: [id]);
  }

  // ================== CRUD BUKU ==================

  Future<int> insertBuku(Buku buku) async {
    final db = await database;
    return await db.insert('buku', buku.toMap());
  }

  Future<List<Buku>> getAllBuku() async {
    final db = await database;
    final result = await db.query('buku', orderBy: 'judul ASC');
    return result.map((e) => Buku.fromMap(e)).toList();
  }

  Future<int> updateBuku(Buku buku) async {
    final db = await database;
    return await db.update(
      'buku',
      buku.toMap(),
      where: 'id = ?',
      whereArgs: [buku.id],
    );
  }

  Future<int> deleteBuku(int id) async {
    final db = await database;
    return await db.delete('buku', where: 'id = ?', whereArgs: [id]);
  }

  // ================== CRUD PETUGAS ==================
  Future<int> insertPetugas(Petugas petugas) async {
    final db = await database;
    return await db.insert('petugas', petugas.toMap());
  }

  Future<List<Petugas>> getAllPetugas() async {
    final db = await database;
    final result = await db.query('petugas', orderBy: 'nama ASC');
    return result.map((e) => Petugas.fromMap(e)).toList();
  }

  Future<int> updatePetugas(Petugas petugas) async {
    final db = await database;
    return await db.update(
      'petugas',
      petugas.toMap(),
      where: 'id = ?',
      whereArgs: [petugas.id],
    );
  }

  Future<int> deletePetugas(int id) async {
    final db = await database;
    return await db.delete('petugas', where: 'id = ?', whereArgs: [id]);
  }

  // // CRUD TRANSAKSI

  Future<int> insertTransaksi(Transaksi t) async {
    final db = await database;
    return await db.insert('transaksi', t.toMap());
  }

  Future<void> insertDetailBuku(
    int transaksiId,
    int bukuId,
    String judul,
    int jumlah,
  ) async {
    final db = await database;
    await db.insert('transaksi_detail', {
      'transaksi_id': transaksiId,
      'buku_id': bukuId,
      'judul': judul,
      'jumlah': jumlah,
    });
  }

  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await database;
    final res = await db.query('transaksi', orderBy: 'id DESC');
    return res.map((e) => Transaksi.fromMap(e)).toList();
  }

  Future<void> kembalikanTransaksi(int transaksiId) async {
    final db = await database;

    final trx = await db.query(
      'transaksi',
      where: 'id = ?',
      whereArgs: [transaksiId],
    );

    if (trx.isEmpty) return;

    final tglTempo = DateTime.parse(trx.first['tgl_jatuh_tempo'] as String);
    final today = DateTime.now();

    int hariTelat = today.difference(tglTempo).inDays;
    if (hariTelat < 0) hariTelat = 0;

    // total buku
    final detail = await db.rawQuery(
      'SELECT SUM(jumlah) as total FROM transaksi_detail WHERE transaksi_id = ?',
      [transaksiId],
    );

    final totalBuku = (detail.first['total'] as num?)?.toInt() ?? 0;

    final denda = hariTelat * totalBuku * 1000;

    await db.update(
      'transaksi',
      {
        'tgl_pengembalian': today.toIso8601String(),
        'hari_telat': hariTelat,
        'denda': denda,
        'status': hariTelat > 0 ? 'terlambat' : 'dikembalikan',
      },
      where: 'id = ?',
      whereArgs: [transaksiId],
    );
  }

  Future<Map<String, dynamic>> previewDenda(int transaksiId) async {
    final db = await database;

    final trx = await db.query(
      'transaksi',
      where: 'id = ?',
      whereArgs: [transaksiId],
    );

    if (trx.isEmpty) return {};

    final tempo = DateTime.parse(trx.first['tgl_jatuh_tempo'] as String);

    final today = DateTime.now();
    int hariTelat = today.difference(tempo).inDays;
    if (hariTelat < 0) hariTelat = 0;

    final detail = await db.rawQuery(
      'SELECT SUM(jumlah) as total FROM transaksi_detail WHERE transaksi_id = ?',
      [transaksiId],
    );

    int totalBuku = (detail.first['total'] as num?)?.toInt() ?? 0;
    int denda = hariTelat * totalBuku * 1000;

    return {
      'hari_telat': hariTelat,
      'total_buku': totalBuku,
      'denda': denda,
    };
  }

  Future<void> updateTransaksi(
    int id,
    int anggotaId,
    int petugasId,
    String tglJatuhTempo,
  ) async {
    final db = await database;

    await db.update(
      'transaksi',
      {
        'anggota_id': anggotaId,
        'petugas_peminjaman_id': petugasId,
        'tgl_jatuh_tempo': tglJatuhTempo,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTransaksi(int id) async {
    final db = await database;

    // hapus detail dulu
    await db.delete(
      'transaksi_detail',
      where: 'transaksi_id = ?',
      whereArgs: [id],
    );

    // hapus transaksi
    await db.delete(
      'transaksi',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateDetailBuku(
    int id,
    int bukuId,
    String judul,
    int jumlah,
  ) async {
    final db = await database;
    await db.update(
      'transaksi_detail',
      {
        'buku_id': bukuId,
        'judul': judul,
        'jumlah': jumlah,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getDetailBuku(int transaksiId) async {
    final db = await database;
    return await db.query(
      'transaksi_detail',
      where: 'transaksi_id = ?',
      whereArgs: [transaksiId],
    );
  }

  Future<void> deleteDetailBuku(int id) async {
    final db = await database;
    await db.delete(
      'transaksi_detail',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Login
  Future<Petugas?> login(String username, String password) async {
    Database db = await database;

    var result = await db.query(
      'petugas',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Petugas.fromMap(result.first);
    }
    return null;
  }

  Future<void> insertAdminIfEmpty() async {
    Database db = await database;

    var result = await db.query('petugas');

    if (result.isEmpty) {
      await db.insert('petugas', {
        'nama': 'Admin',
        'username': 'admin',
        'password': '12345',
        'status': 'aktif',
      });
      print("ADMIN BERHASIL DITAMBAHKAN");
    } else {
      print("ADMIN SUDAH ADA");
    }
  }
}
