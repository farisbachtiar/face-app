import 'package:flutter/material.dart';
// tetap bisa dipakai
import 'pages/login_page.dart';         // halaman login yg sesuai contoh saya
// import halaman lain jika perlu
import 'pages/home_page.dart';
void main() {
  runApp(const FaceAppUI());
}

class FaceAppUI extends StatelessWidget {
  const FaceAppUI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyHairStyle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: Colors.purple,
        useMaterial3: true,
        // tema global seperti di contoh sebelumnya
      ),
      home: const LoginPage(),  // halaman awal bisa diatur di sini
    );
  }
}