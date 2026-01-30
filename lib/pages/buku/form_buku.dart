import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/models/buku.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class FormBuku extends StatefulWidget {
  final Buku? buku;
  const FormBuku({this.buku});

  @override
  State<FormBuku> createState() => _FormBukuState();
}

class _FormBukuState extends State<FormBuku> {
  final judul = TextEditingController();
  final penulis = TextEditingController();
  final penerbit = TextEditingController();
  final tahun = TextEditingController();
  final status = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.buku != null) {
      judul.text = widget.buku!.judul;
      penulis.text = widget.buku!.penulis;
      penerbit.text = widget.buku!.penerbit;
      tahun.text = widget.buku!.tahun.toString();
      status.text = widget.buku!.status;
    }
  }

  void simpan() async {
    if (judul.text.isEmpty ||
        penulis.text.isEmpty ||
        penerbit.text.isEmpty ||
        tahun.text.isEmpty ||
        status.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }

    final buku = Buku(
      id: widget.buku?.id,
      judul: judul.text,
      penulis: penulis.text,
      penerbit: penerbit.text,
      tahun: int.parse(tahun.text),
      status: status.text,
    );

    if (widget.buku == null) {
      await DatabaseHelper.instance.insertBuku(buku);
    } else {
      await DatabaseHelper.instance.updateBuku(buku);
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.buku == null ? 'Tambah Buku' : 'Edit Buku'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
                controller: judul,
                decoration: const InputDecoration(labelText: 'Judul')),
            TextField(
                controller: penulis,
                decoration: const InputDecoration(labelText: 'Penulis')),
            TextField(
                controller: penerbit,
                decoration: const InputDecoration(labelText: 'Penerbit')),
            TextField(
              controller: tahun,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tahun'),
            ),
            TextField(
                controller: status,
                decoration: const InputDecoration(labelText: 'Status')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: simpan, child: const Text('SIMPAN')),
          ],
        ),
      ),
    );
  }
}
