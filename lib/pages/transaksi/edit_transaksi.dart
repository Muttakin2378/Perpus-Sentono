import 'package:flutter/material.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';
import '../../models/transaksi.dart';

class EditTransaksiPage extends StatefulWidget {
  final Transaksi transaksi;

  const EditTransaksiPage({
    Key? key,
    required this.transaksi,
  }) : super(key: key);

  @override
  State<EditTransaksiPage> createState() => _EditTransaksiPageState();
}

class _EditTransaksiPageState extends State<EditTransaksiPage> {
  late TextEditingController anggotaController;
  late TextEditingController petugasController;
  late TextEditingController tglTempoController;

  final _formKey = GlobalKey<FormState>();

  /// DATE PICKER
  Future<void> _pickDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(controller.text),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = picked.toIso8601String().substring(0, 10);
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();

    anggotaController =
        TextEditingController(text: widget.transaksi.anggotaId.toString());

    petugasController = TextEditingController(
        text: widget.transaksi.petugasPeminjamanId.toString());

    tglTempoController =
        TextEditingController(text: widget.transaksi.tglJatuhTempo);
  }

  @override
  void dispose() {
    anggotaController.dispose();
    petugasController.dispose();
    tglTempoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaksi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data Transaksi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              /// ID ANGGOTA
              TextFormField(
                controller: anggotaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'ID Anggota',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'ID Anggota wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              /// PETUGAS
              TextFormField(
                controller: petugasController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Petugas Peminjaman',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Petugas wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              /// TANGGAL TEMPO
              TextFormField(
                controller: tglTempoController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Jatuh Tempo',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Tanggal tempo wajib diisi' : null,
                onTap: () => _pickDate(context, tglTempoController),
              ),

              const SizedBox(height: 30),

              /// SIMPAN
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;

                    await DatabaseHelper.instance.updateTransaksi(
                      widget.transaksi.id!,
                      int.parse(anggotaController.text),
                      int.parse(petugasController.text),
                      tglTempoController.text,
                    );

                    Navigator.pop(context, true);
                  },
                  child: const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
