class Transaksi {
  final int? id;
  final int? anggotaId;
  final int? petugasPeminjamanId;
  final int? petugasPengembalianId;
  final String? tglPinjam;
  final String? tglJatuhTempo;
  final String? tglPengembalian;
  final int? hariTelat;
  final int? denda;
  final String? status;

  Transaksi({
    this.id,
    this.anggotaId,
    this.petugasPeminjamanId,
    this.petugasPengembalianId,
    this.tglPinjam,
    this.tglJatuhTempo,
    this.tglPengembalian,
    this.hariTelat,
    this.denda,
    this.status,
  });

  factory Transaksi.fromMap(Map<String, dynamic> json) => Transaksi(
        id: json['id'],
        anggotaId: json['anggota_id'],
        petugasPeminjamanId: json['petugas_peminjaman_id'],
        petugasPengembalianId: json['petugas_pengembalian_id'],
        tglPinjam: json['tgl_pinjam'],
        tglJatuhTempo: json['tgl_jatuh_tempo'],
        tglPengembalian: json['tgl_pengembalian'],
        hariTelat: json['hari_telat'],
        denda: json['denda'],
        status: json['status'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'anggota_id': anggotaId,
        'petugas_peminjaman_id': petugasPeminjamanId,
        'petugas_pengembalian_id': petugasPengembalianId,
        'tgl_pinjam': tglPinjam,
        'tgl_jatuh_tempo': tglJatuhTempo,
        'tgl_pengembalian': tglPengembalian,
        'hari_telat': hariTelat,
        'denda': denda,
        'status': status,
      };
}
