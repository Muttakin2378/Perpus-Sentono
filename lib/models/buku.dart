class Buku {
  final int? id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahun;
  final String status;

  Buku({
    this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahun,
    required this.status,
  });

  factory Buku.fromMap(Map<String, dynamic> map) {
    return Buku(
      id: map['id'],
      judul: map['judul'],
      penulis: map['penulis'],
      penerbit: map['penerbit'],
      tahun: map['tahun'],
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'penerbit': penerbit,
      'tahun': tahun,
      'status': status,
    };
  }
}
