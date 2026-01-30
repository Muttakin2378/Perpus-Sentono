import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/pages/anggota/form_anggota.dart';
import 'package:perpustakaan_kelompok/models/anggota.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Color statusColor(String status) {
    return status == 'aktif' ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Data Anggota'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Anggota>>(
        future: DatabaseHelper.instance.getAnggota(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'Data masih kosong',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final data = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.only(bottom: 80),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final a = data[i];

              return Card(
                elevation: 3,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    a.nama,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.badge, size: 16),
                          SizedBox(width: 6),
                          Text('No Anggota : ${a.noAnggota}'),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.phone, size: 16),
                          SizedBox(width: 6),
                          Text(a.noHp),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_user,
                            size: 16,
                            color: statusColor(a.statusAnggota),
                          ),
                          SizedBox(width: 6),
                          Text(
                            a.statusAnggota.toUpperCase(),
                            style: TextStyle(
                              color: statusColor(a.statusAnggota),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.edit, color: Colors.blueGrey),
                  onTap: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormAnggota(anggota: a),
                      ),
                    );
                    if (res == true) setState(() {});
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FormAnggota()),
          );
          if (res == true) setState(() {});
        },
      ),
    );
  }
}
