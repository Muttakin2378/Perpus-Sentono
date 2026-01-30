import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';
import 'package:perpustakaan_kelompok/models/buku.dart';
import 'form_buku.dart';

class HomeBuku extends StatefulWidget {
  @override
  State<HomeBuku> createState() => _HomeBukuState();
}

class _HomeBukuState extends State<HomeBuku> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Buku'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Buku>>(
        future: DatabaseHelper.instance.getAllBuku(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data Kosong'));
          }

          final data = snapshot.data!;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              final b = data[i];
              return ListTile(
                title: Text(b.judul),
                subtitle: Text(
                  '${b.penulis} | ${b.penerbit}\n'
                  'Tahun: ${b.tahun} • Status: ${b.status}',
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final res = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FormBuku(buku: b),
                          ),
                        );
                        if (res == true) setState(() {});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await DatabaseHelper.instance.deleteBuku(b.id!);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FormBuku()),
          );
          if (res == true) setState(() {});
        },
      ),
    );
  }
}
