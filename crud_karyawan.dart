import 'package:flutter/material.dart';
import 'package:package_saya/database_helper.dart';
import 'package:package_saya/karyawan.dart';

// Pilihan departemen untuk dropdown.
const daftarDepartemen = ['HRD', 'Keuangan', 'IT', 'Pemasaran', 'Operasional'];

// Format angka menjadi rupiah, mis. 5000000 -> "Rp 5.000.000".
String rupiah(int nilai) {
  final teks = nilai.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => '.',
  );
  return 'Rp $teks';
}

// Halaman CRUD: menambah, menampilkan, mengubah, dan menghapus data karyawan.
// Memakai StatefulWidget karena tampilannya berubah saat data berubah.
class CrudKaryawan extends StatefulWidget {
  const CrudKaryawan({super.key});

  @override
  State<CrudKaryawan> createState() => _CrudKaryawanState();
}

class _CrudKaryawanState extends State<CrudKaryawan> {
  final cariController = TextEditingController();
  List<Karyawan> karyawan = []; // daftar karyawan yang tampil di layar
  bool loading = true;

  // initState dijalankan sekali saat halaman pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    loadData(); // langsung ambil data dari database
  }

  @override
  void dispose() {
    cariController.dispose();
    super.dispose();
  }

  void pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  // READ: mengambil data dari database lalu memperbarui tampilan.
  Future<void> loadData() async {
    try {
      final data = await DatabaseHelper.instance.readAll(
        keyword: cariController.text,
      );
      if (!mounted) return;
      setState(() {
        karyawan = data; // setState membuat layar digambar ulang
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      pesan('Gagal memuat data: $e');
    }
  }

  // Membuka form (bottom sheet). data == null -> mode tambah, ada isi -> mode edit.
  Future<void> bukaForm({Karyawan? data}) async {
    final hasil = await showModalBottomSheet<Karyawan>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FormKaryawan(data: data),
    );
    if (hasil == null) return; // form dibatalkan

    // CREATE jika id null, UPDATE jika id terisi.
    try {
      if (hasil.id == null) {
        await DatabaseHelper.instance.create(hasil);
        pesan('Karyawan ${hasil.nama} berhasil ditambahkan');
      } else {
        await DatabaseHelper.instance.update(hasil);
        pesan('Data ${hasil.nama} berhasil diperbarui');
      }
    } catch (e) {
      pesan('Gagal menyimpan data: $e');
    }
    loadData(); // muat ulang daftar agar data terbaru tampil
  }

  // DELETE: konfirmasi dulu, baru hapus berdasarkan id.
  Future<void> hapus(Karyawan k) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus karyawan?'),
        content: Text('Data "${k.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await DatabaseHelper.instance.delete(k.id!);
      pesan('${k.nama} dihapus');
    } catch (e) {
      pesan('Gagal menghapus data: $e');
    }
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    final totalGaji = karyawan.fold<int>(0, (jumlah, k) => jumlah + k.gaji);

    return Scaffold(
      appBar: AppBar(title: const Text('Data Karyawan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          // Kolom pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: cariController,
              onChanged: (_) => loadData(),
              decoration: InputDecoration(
                hintText: 'Cari nama / jabatan / departemen',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: cariController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          cariController.clear();
                          loadData();
                        },
                      ),
              ),
            ),
          ),
          // Ringkasan
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ${karyawan.length} karyawan'),
                Text('Total gaji: ${rupiah(totalGaji)}'),
              ],
            ),
          ),
          // Daftar karyawan
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : karyawan.isEmpty
                ? const Center(child: Text('Belum ada data karyawan'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: karyawan.length,
                    itemBuilder: (context, i) {
                      final k = karyawan[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(k.nama[0].toUpperCase()),
                          ),
                          title: Text(k.nama),
                          subtitle: Text(
                            '${k.jabatan} • ${k.departemen}\n'
                            '${rupiah(k.gaji)}\n'
                            '${k.noHp}${k.email.isEmpty ? '' : ' • ${k.email}'}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit),
                                onPressed: () => bukaForm(data: k),
                              ),
                              IconButton(
                                tooltip: 'Hapus',
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                                onPressed: () => hapus(k),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Form tambah/edit karyawan. Mengembalikan objek Karyawan lewat Navigator.pop.
class FormKaryawan extends StatefulWidget {
  final Karyawan? data; // null = tambah, berisi = edit
  const FormKaryawan({super.key, this.data});

  @override
  State<FormKaryawan> createState() => _FormKaryawanState();
}

class _FormKaryawanState extends State<FormKaryawan> {
  final formKey = GlobalKey<FormState>();
  late final namaC = TextEditingController(text: widget.data?.nama);
  late final jabatanC = TextEditingController(text: widget.data?.jabatan);
  late final gajiC = TextEditingController(
    text: widget.data?.gaji.toString(),
  );
  late final noHpC = TextEditingController(text: widget.data?.noHp);
  late final emailC = TextEditingController(text: widget.data?.email);
  late String departemen = widget.data?.departemen ?? daftarDepartemen.first;

  @override
  void dispose() {
    namaC.dispose();
    jabatanC.dispose();
    gajiC.dispose();
    noHpC.dispose();
    emailC.dispose();
    super.dispose();
  }

  void simpan() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Karyawan(
        id: widget.data?.id, // id lama dipertahankan saat edit
        nama: namaC.text.trim(),
        jabatan: jabatanC.text.trim(),
        departemen: departemen,
        gaji: int.parse(gajiC.text.trim()),
        noHp: noHpC.text.trim(),
        email: emailC.text.trim(),
      ),
    );
  }

  String? wajib(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final edit = widget.data != null;
    return Padding(
      // Naikkan form saat keyboard muncul.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                edit ? 'Edit Karyawan' : 'Tambah Karyawan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: namaC,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) => wajib(v, 'Nama'),
              ),
              TextFormField(
                controller: jabatanC,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Jabatan'),
                validator: (v) => wajib(v, 'Jabatan'),
              ),
              DropdownButtonFormField<String>(
                initialValue: departemen,
                decoration: const InputDecoration(labelText: 'Departemen'),
                items: daftarDepartemen
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => departemen = v!),
              ),
              TextFormField(
                controller: gajiC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Gaji (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: (v) {
                  final salah = wajib(v, 'Gaji');
                  if (salah != null) return salah;
                  final angka = int.tryParse(v!.trim());
                  if (angka == null || angka < 0) return 'Gaji harus angka';
                  return null;
                },
              ),
              TextFormField(
                controller: noHpC,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. HP'),
                validator: (v) {
                  final salah = wajib(v, 'No. HP');
                  if (salah != null) return salah;
                  if (!RegExp(r'^\+?\d{8,15}$').hasMatch(v!.trim())) {
                    return 'No. HP tidak valid (8-15 digit)';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: emailC,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (opsional)',
                ),
                validator: (v) {
                  final e = v?.trim() ?? '';
                  if (e.isNotEmpty && !RegExp(r'^\S+@\S+\.\S+$').hasMatch(e)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: simpan,
                icon: Icon(edit ? Icons.save : Icons.add),
                label: Text(edit ? 'Update' : 'Tambah'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
