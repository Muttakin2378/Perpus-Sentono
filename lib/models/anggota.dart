// import 'package:perpustakaan_kelompok/models/anggota.dart';

class Anggota {
  final int? id;
  final String noAnggota;
  final String nama;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String alamat;
  final String noHp;
  final String email;
  final String statusAnggota;
  final String tanggalDaftar;

  Anggota({
    this.id,
    required this.noAnggota,
    required this.nama,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.alamat,
    required this.noHp,
    required this.email,
    required this.statusAnggota,
    required this.tanggalDaftar,
  });

  factory Anggota.fromMap(Map<String, dynamic> map) {
    return Anggota(
      id: map['id'],
      noAnggota: map['no_anggota'],
      nama: map['nama'],
      jenisKelamin: map['jenis_kelamin'],
      tempatLahir: map['tempat_lahir'],
      tanggalLahir: map['tanggal_lahir'],
      alamat: map['alamat'],
      noHp: map['no_hp'],
      email: map['email'],
      statusAnggota: map['status_anggota'],
      tanggalDaftar: map['tanggal_daftar'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'no_anggota': noAnggota,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
      'tempat_lahir': tempatLahir,
      'tanggal_lahir': tanggalLahir,
      'alamat': alamat,
      'no_hp': noHp,
      'email': email,
      'status_anggota': statusAnggota,
      'tanggal_daftar': tanggalDaftar,
    };
  }
}
