import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class KembalikanTransaksiPage extends StatelessWidget {
  final int transaksiId;
  final String tglJatuhTempo;

  const KembalikanTransaksiPage({
    Key? key,
    required this.transaksiId,
    required this.tglJatuhTempo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengembalian Buku')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: DatabaseHelper.instance.previewDenda(transaksiId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final hariTelat = data['hari_telat'] as int;
          final totalBuku = data['total_buku'] as int;
          final denda = data['denda'] as int;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hariTelat > 0 ? Icons.warning : Icons.check_circle,
                  size: 80,
                  color: hariTelat > 0 ? Colors.red : Colors.green,
                ),
                const SizedBox(height: 20),
                Text(
                  hariTelat > 0
                      ? 'Terlambat $hariTelat hari'
                      : 'Pengembalian tepat waktu',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  'Total Buku: $totalBuku',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  'Denda: Rp $denda',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.assignment_return),
                    label: const Text('Konfirmasi Pengembalian'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: () async {
                      await DatabaseHelper.instance
                          .kembalikanTransaksi(transaksiId);

                      Navigator.pop(context, true);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
