import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/models/petugas.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';
import 'form_petugas.dart';

class PagePetugas extends StatefulWidget {
  const PagePetugas({Key? key}) : super(key: key);

  @override
  _PagePetugasState createState() => _PagePetugasState();
}

class _PagePetugasState extends State<PagePetugas> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Petugas')),
      body: FutureBuilder<List<Petugas>>(
        future: DatabaseHelper.instance.getAllPetugas(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('Data kosong'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, i) {
              final p = snapshot.data![i];
              return Card(
                child: ListTile(
                  title: Text(p.nama),
                  subtitle: Text(p.jabatan),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final res = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FormPetugas(petugas: p),
                        ),
                      );
                      if (res == true) setState(() {});
                    },
                  ),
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
            MaterialPageRoute(builder: (_) => const FormPetugas()),
          );
          if (res == true) setState(() {});
        },
      ),
    );
  }
}
