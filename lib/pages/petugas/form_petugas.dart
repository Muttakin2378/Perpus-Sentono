import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:perpustakaan_kelompok/models/petugas.dart';
import 'package:perpustakaan_kelompok/database/database_helper.dart';

class FormPetugas extends StatefulWidget {
  final Petugas? petugas;

  const FormPetugas({Key? key, this.petugas}) : super(key: key);

  @override
  _FormPetugasState createState() => _FormPetugasState();
}

class _FormPetugasState extends State<FormPetugas> {
  TextEditingController namaController = TextEditingController();
  TextEditingController alamatController = TextEditingController();
  TextEditingController jabatanController = TextEditingController();
  TextEditingController noHpController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.petugas != null) {
      namaController.text = widget.petugas!.nama;
      alamatController.text = widget.petugas!.alamat;
      jabatanController.text = widget.petugas!.jabatan;
      noHpController.text = widget.petugas!.noHp;
      usernameController.text = widget.petugas!.username;
      passwordController.text = widget.petugas!.password;
      statusController.text = widget.petugas!.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.petugas == null ? "Tambah Petugas" : "Edit Petugas"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _inputField(
              controller: namaController,
              label: 'Nama',
              icon: Icons.person,
            ),
            _inputField(
              controller: usernameController,
              label: 'Username',
              icon: Icons.account_circle,
            ),
            _inputField(
              controller: passwordController,
              label: 'Password',
              icon: Icons.lock,
              obscure: true,
            ),
            _inputField(
              controller: jabatanController,
              label: 'Jabatan',
              icon: Icons.work,
            ),
            _inputField(
              controller: noHpController,
              label: 'No HP',
              icon: Icons.phone,
              keyboard: TextInputType.phone,
            ),
            _inputField(
              controller: alamatController,
              label: 'Alamat',
              icon: Icons.home,
            ),
            _inputField(
              controller: statusController,
              label: 'Status',
              icon: Icons.verified_user,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Simpan'),
                onPressed: () async {
                  if (!_isFormValid()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Semua field wajib diisi'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  Petugas petugas = Petugas(
                    id: widget.petugas?.id,
                    nama: namaController.text,
                    alamat: alamatController.text,
                    jabatan: jabatanController.text,
                    noHp: noHpController.text,
                    username: usernameController.text,
                    password: passwordController.text,
                    status: statusController.text,
                  );

                  if (widget.petugas == null) {
                    await DatabaseHelper.instance.insertPetugas(petugas);
                  } else {
                    await DatabaseHelper.instance.updatePetugas(petugas);
                  }

                  // Kirim true agar PagePetugas refresh
                  Navigator.pop(context, true);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= VALIDASI FORM =================
  bool _isFormValid() {
    return namaController.text.trim().isNotEmpty &&
        alamatController.text.trim().isNotEmpty &&
        jabatanController.text.trim().isNotEmpty &&
        noHpController.text.trim().isNotEmpty &&
        usernameController.text.trim().isNotEmpty &&
        passwordController.text.trim().isNotEmpty &&
        statusController.text.trim().isNotEmpty;
  }

  // ================= INPUT FIELD =================
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
