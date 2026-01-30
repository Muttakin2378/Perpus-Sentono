import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/services.dart';
import 'package:perpustakaan_kelompok/models/anggota.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class FormAnggota extends StatefulWidget {
  final Anggota? anggota;
  const FormAnggota({Key? key, this.anggota}) : super(key: key);

  @override
  _FormAnggotaState createState() => _FormAnggotaState();
}

class _FormAnggotaState extends State<FormAnggota> {
  final _formKey = GlobalKey<FormState>();

  final noCtrl = TextEditingController();
  final namaCtrl = TextEditingController();
  final ttlCtrl = TextEditingController();
  final tglCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final hpCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final daftarCtrl = TextEditingController();

  String? selectedGender;
  String? selectedStatus;

  void showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.anggota != null) {
      final a = widget.anggota!;
      noCtrl.text = a.noAnggota;
      namaCtrl.text = a.nama;
      ttlCtrl.text = a.tempatLahir;
      tglCtrl.text = a.tanggalLahir;
      alamatCtrl.text = a.alamat;
      hpCtrl.text = a.noHp;
      emailCtrl.text = a.email;
      daftarCtrl.text = a.tanggalDaftar;
      selectedGender = a.jenisKelamin;
      selectedStatus = a.statusAnggota;
    }
  }

  Future<void> simpan() async {
    final anggota = Anggota(
      id: widget.anggota?.id,
      noAnggota: noCtrl.text,
      nama: namaCtrl.text,
      jenisKelamin: selectedGender!,
      tempatLahir: ttlCtrl.text,
      tanggalLahir: tglCtrl.text,
      alamat: alamatCtrl.text,
      noHp: hpCtrl.text,
      email: emailCtrl.text,
      statusAnggota: selectedStatus!,
      tanggalDaftar: daftarCtrl.text,
    );

    if (widget.anggota == null) {
      await DatabaseHelper.instance.insertAnggota(anggota);
      showToast('Data berhasil disimpan');
    } else {
      await DatabaseHelper.instance.updateAnggota(anggota);
      showToast('Data berhasil diperbarui');
    }

    Navigator.pop(context, true);
  }

  void konfirmasiSimpan() {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Yakin ingin menyimpan data anggota?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              simpan();
            },
            child: const Text('SIMPAN'),
          ),
        ],
      ),
    );
  }

  void konfirmasiHapus() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Data anggota akan dihapus. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DatabaseHelper.instance.deleteAnggota(widget.anggota!.id!);
              showToast('Data berhasil dihapus');
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  Future<void> pilihTanggal(TextEditingController c) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      c.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  Widget field(
    String label,
    TextEditingController c, {
    IconData? icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: const OutlineInputBorder(),
        ),
        validator: (v) => v!.isEmpty ? '$label wajib diisi' : null,
      ),
    );
  }

  Widget genderDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedGender,
      decoration: const InputDecoration(
        labelText: 'Jenis Kelamin',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
      ),
      items: ['laki-laki', 'perempuan']
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => selectedGender = v),
      validator: (v) => v == null ? 'Jenis kelamin wajib dipilih' : null,
    );
  }

  Widget statusDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedStatus,
      decoration: const InputDecoration(
        labelText: 'Status Anggota',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.verified_user),
      ),
      items: ['aktif', 'nonaktif']
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => selectedStatus = v),
      validator: (v) => v == null ? 'Status wajib dipilih' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.anggota == null ? 'Tambah Anggota' : 'Edit Anggota'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Hanya ubah field nomor
              field(
                'No Anggota',
                noCtrl,
                icon: Icons.badge,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              field('Nama', namaCtrl, icon: Icons.person),
              genderDropdown(),
              const SizedBox(height: 12),
              field('Tempat Lahir', ttlCtrl),
              field(
                'Tanggal Lahir',
                tglCtrl,
                readOnly: true,
                onTap: () => pilihTanggal(tglCtrl),
              ),
              field('Alamat', alamatCtrl),
              field(
                'No HP',
                hpCtrl,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              field('Email', emailCtrl),
              statusDropdown(),
              const SizedBox(height: 12),
              field(
                'Tanggal Daftar',
                daftarCtrl,
                readOnly: true,
                onTap: () => pilihTanggal(daftarCtrl),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: konfirmasiSimpan,
                child: const Text('SIMPAN'),
              ),
              if (widget.anggota != null)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: konfirmasiHapus,
                  child: const Text('HAPUS'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
