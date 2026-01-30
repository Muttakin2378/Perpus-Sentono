import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class DetailBukuPage extends StatefulWidget {
  final int transaksiId;

  const DetailBukuPage({Key? key, required this.transaksiId}) : super(key: key);

  @override
  State<DetailBukuPage> createState() => _DetailBukuPageState();
}

class _DetailBukuPageState extends State<DetailBukuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Buku Dipinjam")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper.instance.getDetailBuku(widget.transaksiId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          if (data.isEmpty) {
            return const Center(child: Text("Tidak ada buku"));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              final buku = data[i];
              return Card(
                child: ListTile(
                  title: Text(buku['judul']),
                  subtitle: Text(
                      "ID Buku: ${buku['buku_id']} | Jumlah: ${buku['jumlah']}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// EDIT
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _showEditDialog(buku);
                        },
                      ),

                      /// DELETE
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await DatabaseHelper.instance
                              .deleteDetailBuku(buku['id']);
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  ///  DIALOG EDIT
  void _showEditDialog(Map<String, dynamic> buku) {
    final bukuIdController =
        TextEditingController(text: buku['buku_id'].toString());
    final judulController = TextEditingController(text: buku['judul']);
    final jumlahController =
        TextEditingController(text: buku['jumlah'].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Buku"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: bukuIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "ID Buku"),
            ),
            TextField(
              controller: judulController,
              decoration: const InputDecoration(labelText: "Judul"),
            ),
            TextField(
              controller: jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Jumlah"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateDetailBuku(
                buku['id'],
                int.parse(bukuIdController.text),
                judulController.text,
                int.parse(jumlahController.text),
              );
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
