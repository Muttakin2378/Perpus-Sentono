class Petugas {
  final int? id;
  final String nama;
  final String jabatan;
  final String noHp;
  final String username;
  final String password;
  final String status;
  final String alamat;

  Petugas({
    this.id,
    required this.nama,
    required this.jabatan,
    required this.noHp,
    required this.username,
    required this.password,
    required this.status,
    required this.alamat,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'jabatan': jabatan,
      'no_hp': noHp,
      'username': username,
      'password': password,
      'status': status,
      'alamat': alamat,
    };
  }

  factory Petugas.fromMap(Map<String, dynamic> map) {
    return Petugas(
      id: map['id'],
      nama: map['nama'],
      jabatan: map['jabatan'],
      noHp: map['no_hp'],
      username: map['username'],
      password: map['password'],
      status: map['status'],
      alamat: map['alamat'],
    );
  }
}
