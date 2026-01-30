class TransaksiDetail {
  int? id;
  int transaksiId;
  int bukuId;
  int jumlah;

  TransaksiDetail({
    this.id,
    required this.transaksiId,
    required this.bukuId,
    this.jumlah = 1,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'transaksi_id': transaksiId,
        'buku_id': bukuId,
        'jumlah': jumlah,
      };
}
