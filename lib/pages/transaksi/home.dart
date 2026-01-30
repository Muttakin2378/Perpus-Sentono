import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';
import '../../models/transaksi.dart';
import 'input_transaksi.dart';
import 'edit_transaksi.dart';
import 'kembalikan_transaksi.dart';
import 'detail_buku_page.dart';

class HomeTrx extends StatefulWidget {
  const HomeTrx({Key? key}) : super(key: key);

  @override
  State<HomeTrx> createState() => _HomeState();
}

class _HomeState extends State<HomeTrx> {
  String filterStatus = 'semua';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Peminjaman'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          //  FILTER
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: filterStatus,
              decoration: const InputDecoration(
                labelText: 'Filter Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'semua', child: Text('Semua')),
                DropdownMenuItem(value: 'dipinjam', child: Text('Dipinjam')),
                DropdownMenuItem(
                    value: 'dikembalikan', child: Text('Dikembalikan')),
                DropdownMenuItem(value: 'terlambat', child: Text('Terlambat')),
              ],
              onChanged: (value) {
                setState(() => filterStatus = value!);
              },
            ),
          ),

          //  LIST
          Expanded(
            child: FutureBuilder<List<Transaksi>>(
              future: DatabaseHelper.instance.getAllTransaksi(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.data!.isEmpty) {
                  return const Center(child: Text('Belum ada transaksi'));
                }

                final data = snapshot.data!
                    .where((trx) =>
                        filterStatus == 'semua' || trx.status == filterStatus)
                    .toList();

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final trx = data[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //  HEADER
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Transaksi #${trx.id}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Chip(
                                  label: Text(trx.status ?? ''),
                                  backgroundColor: trx.status == 'dipinjam'
                                      ? Colors.orange.shade100
                                      : trx.status == 'terlambat'
                                          ? Colors.red.shade100
                                          : Colors.green.shade100,
                                ),
                              ],
                            ),

                            const SizedBox(height: 6),
                            Text('Anggota ID : ${trx.anggotaId}'),
                            Text('Pinjam     : ${trx.tglPinjam}'),
                            Text('Jatuh Tempo: ${trx.tglJatuhTempo}'),

                            const SizedBox(height: 8),

                            //  BUKU
                            FutureBuilder<List<Map<String, dynamic>>>(
                              future: DatabaseHelper.instance
                                  .getDetailBuku(trx.id!),
                              builder: (context, snap) {
                                if (!snap.hasData) {
                                  return const Text('Buku: loading...');
                                }

                                if (snap.data!.isEmpty) {
                                  return const Text('Buku: -');
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Buku Dipinjam:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    ...snap.data!.map((buku) => Text(
                                          '• ${buku['judul']} x${buku['jumlah']}',
                                          style: const TextStyle(fontSize: 13),
                                        )),
                                  ],
                                );
                              },
                            ),

                            const Divider(height: 20),

                            //  BUTTON
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.menu_book),
                                  tooltip: 'Detail Buku',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailBukuPage(
                                            transaksiId: trx.id!),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.assignment_return),
                                  tooltip: 'Kembalikan',
                                  color: Colors.green,
                                  onPressed: trx.status != 'dipinjam'
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  KembalikanTransaksiPage(
                                                transaksiId: trx.id!,
                                                tglJatuhTempo:
                                                    trx.tglJatuhTempo!,
                                              ),
                                            ),
                                          ).then((_) => setState(() {}));
                                        },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  tooltip: 'Edit',
                                  color: Colors.orange,
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditTransaksiPage(transaksi: trx),
                                      ),
                                    ).then((_) => setState(() {}));
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  tooltip: 'Hapus',
                                  color: Colors.red,
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Hapus Transaksi'),
                                        content: const Text(
                                            'Yakin ingin menghapus transaksi ini?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Batal'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Hapus'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await DatabaseHelper.instance
                                          .deleteTransaksi(trx.id!);
                                      setState(() {});
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      //  FAB
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InputTransaksi()),
          ).then((_) => setState(() {}));
        },
      ),
    );
  }
}
