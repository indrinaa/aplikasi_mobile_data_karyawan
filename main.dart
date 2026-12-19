import 'package:flutter/material.dart';
import 'package:package_saya/crud_karyawan.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Karyawan',
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const CrudKaryawan(), // langsung membuka halaman CRUD
      debugShowCheckedModeBanner: false,
    );
  }
}
