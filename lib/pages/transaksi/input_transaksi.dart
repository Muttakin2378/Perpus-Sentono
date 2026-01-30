import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';
import '../../models/transaksi.dart';

class InputTransaksi extends StatefulWidget {
  const InputTransaksi({super.key});

  @override
  State<InputTransaksi> createState() => _InputTransaksiState();
}

class _InputTransaksiState extends State<InputTransaksi> {
  final _formKey = GlobalKey<FormState>();

  Map<String, dynamic>? selectedAnggota;
  Map<String, dynamic>? selectedPetugas;
  Map<String, dynamic>? selectedBuku;
  final tglPinjamController = TextEditingController();
  final tglTempoController = TextEditingController();
  final jumlahController = TextEditingController();

  List<Map<String, dynamic>> daftarBuku = [];
  List<Map<String, dynamic>> anggotaList = [];
  List<Map<String, dynamic>> petugasList = [];
  List<Map<String, dynamic>> bukuList = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    tglPinjamController.dispose();
    tglTempoController.dispose();
    jumlahController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final anggota = await DatabaseHelper.instance.getAnggota();
    final petugas = await DatabaseHelper.instance.getAllPetugas();
    final buku = await DatabaseHelper.instance.getAllBuku();

    setState(() {
      anggotaList = anggota.map((a) => {'id': a.id, 'nama': a.nama}).toList();
      petugasList = petugas.map((p) => {'id': p.id, 'nama': p.nama}).toList();
      bukuList = buku.map((b) => {'id': b.id, 'judul': b.judul}).toList();
    });
  }

  Future<void> _pickDate(BuildContext context, TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = picked.toIso8601String().substring(0, 10);
    }
  }

  void _tambahBuku() {
    if (selectedBuku == null || jumlahController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih buku dan masukkan jumlah')),
      );
      return;
    }

    final jumlah = int.tryParse(jumlahController.text);
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah harus lebih dari 0')),
      );
      return;
    }

    final isExist = daftarBuku.any((b) => b['buku_id'] == selectedBuku!['id']);
    if (isExist) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Buku sudah ditambahkan'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      daftarBuku.add({
        'buku_id': selectedBuku!['id'],
        'judul': selectedBuku!['judul'],
        'jumlah': jumlah,
      });
      selectedBuku = null;
      jumlahController.clear();
    });
  }

  Future<void> _simpanTransaksi() async {
    if (!_formKey.currentState!.validate()) return;
    if (daftarBuku.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal harus ada 1 buku yang dipinjam'), backgroundColor: Colors.red),
      );
      return;
    }

    final transaksiId = await DatabaseHelper.instance.insertTransaksi(
      Transaksi(
        anggotaId: selectedAnggota!['id'],
        petugasPeminjamanId: selectedPetugas!['id'],
        tglPinjam: tglPinjamController.text,
        tglJatuhTempo: tglTempoController.text,
        status: 'dipinjam',
      ),
    );

    for (var buku in daftarBuku) {
      await DatabaseHelper.instance.insertDetailBuku(
        transaksiId,
        buku['buku_id'],
        buku['judul'],
        buku['jumlah'],
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Data Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Dropdown Anggota
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(labelText: 'Anggota', border: OutlineInputBorder()),
              value: selectedAnggota,
              items: anggotaList.map((a) => DropdownMenuItem<Map<String, dynamic>>(value: a, child: Text(a['nama']))).toList(),
              onChanged: (val) => setState(() => selectedAnggota = val),
              validator: (v) => v == null ? 'Pilih anggota' : null,
            ),
            const SizedBox(height: 10),

            // Dropdown Petugas
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(labelText: 'Petugas', border: OutlineInputBorder()),
              value: selectedPetugas,
              items: petugasList.map((p) => DropdownMenuItem<Map<String, dynamic>>(value: p, child: Text(p['nama']))).toList(),
              onChanged: (val) => setState(() => selectedPetugas = val),
              validator: (v) => v == null ? 'Pilih petugas' : null,
            ),
            const SizedBox(height: 10),

            // Tanggal Pinjam
            TextFormField(
              controller: tglPinjamController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Tanggal Pinjam', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
              validator: (v) => v == null || v.isEmpty ? 'Tanggal pinjam wajib diisi' : null,
              onTap: () => _pickDate(context, tglPinjamController),
            ),
            const SizedBox(height: 10),

            // Tanggal Tempo
            TextFormField(
              controller: tglTempoController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Tanggal Jatuh Tempo', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
              validator: (v) => v == null || v.isEmpty ? 'Tanggal tempo wajib diisi' : null,
              onTap: () => _pickDate(context, tglTempoController),
            ),
            const Divider(height: 32),

            // Detail Buku
            const Text('Detail Buku', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Dropdown Buku
            DropdownButtonFormField<Map<String, dynamic>>(
              decoration: const InputDecoration(labelText: 'Buku', border: OutlineInputBorder()),
              value: selectedBuku,
              items: bukuList.map((b) => DropdownMenuItem<Map<String, dynamic>>(value: b, child: Text(b['judul']))).toList(),
              onChanged: (val) => setState(() => selectedBuku = val),
            ),
            const SizedBox(height: 10),

            // Jumlah
            TextFormField(
              controller: jumlahController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(icon: const Icon(Icons.add), label: const Text('Tambah Buku'), onPressed: _tambahBuku),
            const SizedBox(height: 16),

            // List Buku
            if (daftarBuku.isNotEmpty)
              ...daftarBuku.asMap().entries.map((entry) {
                final index = entry.key;
                final buku = entry.value;
                return Card(
                  child: ListTile(
                    title: Text(buku['judul']),
                    subtitle: Text('Jumlah: ${buku['jumlah']}'),
                    trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => setState(() => daftarBuku.removeAt(index))),
                  ),
                );
              }),
            const SizedBox(height: 24),

            // Simpan
            SizedBox(width: double.infinity, child: ElevatedButton(child: const Text('Simpan Transaksi'), onPressed: _simpanTransaksi)),
          ]),
        ),
      ),
    );
  }
}
