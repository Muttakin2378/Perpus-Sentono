import 'package:flutter/material.dart';

import 'package:perpustakaan_kelompok/pages/anggota/anggota_page.dart';
import 'package:perpustakaan_kelompok/pages/buku/home_buku.dart';
import 'package:perpustakaan_kelompok/pages/petugas/petugas_page.dart';
import 'pages/transaksi/home.dart';
import 'pages/login.dart';
import 'database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.insertAdminIfEmpty();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perpustakaan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home:  LoginPage(),
    );
  }
}

class MenuUtama extends StatelessWidget {
  const MenuUtama({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Perpustakaan'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          menuButton(
            context,
            title: 'Data Anggota',
            icon: Icons.people,
            page: Home(),
          ),
          menuButton(
            context,
            title: 'Data Buku',
            icon: Icons.menu_book,
            page: HomeBuku(),
          ),
          menuButton(
            context,
            title: 'Data Petugas',
            icon: Icons.badge,
            page: PagePetugas(),
          ),
          menuButton(
            context,
            title: 'Peminjaman',
            icon: Icons.badge,
            page: HomeTrx(),
          ),
          // menuButton(
          //   context,
          //   title: 'Transaksi Peminjaman',
          //   icon: Icons.swap_horiz,
          //   page: TransaksiPage(),
          // ),
        ],
      ),
    );
  }

  Widget menuButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget page,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }
}
