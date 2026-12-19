// Model data "Karyawan".
// Class ini mewakili satu baris data di tabel 'karyawan' pada database.
class Karyawan {
  final int? id; // id unik dari database (null saat data baru)
  final String nama; // nama lengkap karyawan
  final String jabatan; // jabatan, mis. "Staff IT"
  final String departemen; // departemen, mis. "IT", "HRD"
  final int gaji; // gaji pokok per bulan (rupiah)
  final String noHp; // nomor HP karyawan
  final String email; // email karyawan (boleh kosong)

  // Constructor: id boleh kosong, field lain wajib diisi.
  Karyawan({
    this.id,
    required this.nama,
    required this.jabatan,
    required this.departemen,
    required this.gaji,
    required this.noHp,
    required this.email,
  });

  // Mengubah objek Karyawan menjadi Map agar bisa disimpan ke database.
  // Key pada Map harus sama dengan nama kolom di tabel.
  Map<String, dynamic> toMap() => {
    'id': id,
    'nama': nama,
    'jabatan': jabatan,
    'departemen': departemen,
    'gaji': gaji,
    'no_hp': noHp,
    'email': email,
  };

  // Membuat objek Karyawan dari Map hasil query database.
  factory Karyawan.fromMap(Map<String, dynamic> map) => Karyawan(
    id: map['id'] as int?,
    nama: map['nama'] as String,
    jabatan: map['jabatan'] as String,
    departemen: map['departemen'] as String,
    gaji: map['gaji'] as int,
    noHp: map['no_hp'] as String,
    email: (map['email'] as String?) ?? '',
  );
}
