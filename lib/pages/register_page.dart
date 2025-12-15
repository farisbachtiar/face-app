import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController passwordConfirmController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  // PERUBAHAN 1: Menerima BuildContext dari Builder
  void _showNotification(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // PERUBAHAN 2: Fungsi untuk menangani logika pendaftaran dan validasi
  void _handleRegistration(BuildContext scaffoldContext) {
    FocusScope.of(scaffoldContext).unfocus(); // Sembunyikan keyboard

    final email = emailController.text;
    final password = passwordController.text;
    final confirmPassword = passwordConfirmController.text;

    const pinkColor = Color(0xFF9C27B0);
    const errorColor = Colors.red;

    // VALIDASI 1: Cek apakah ada field yang kosong
    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showNotification(
        scaffoldContext,
        'Gagal: Semua field wajib diisi.',
        errorColor,
      );
      return;
    }

    // VALIDASI 2: Cek apakah password match
    if (password != confirmPassword) {
      _showNotification(
        scaffoldContext,
        'Gagal: Password dan Konfirmasi Password tidak cocok.',
        errorColor,
      );
      return;
    }

    // --- JIKA SEMUA VALIDASI BERHASIL, JALANKAN LOGIKA DAFTAR ---
    
    // (Tempatkan logika pendaftaran backend/API Anda di sini)

    // Tampilkan pesan sukses
    _showNotification(
      scaffoldContext,
      'Pendaftaran berhasil! 🎉',
      pinkColor, // Menggunakan warna ungu/pink untuk sukses
    );

    // 🔹 FITUR TAMBAHAN: Kembali ke halaman login setelah beberapa detik
    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.canPop(scaffoldContext)) {
        Navigator.pop(scaffoldContext); // Kembali ke halaman login
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const pinkColor = Color(0xFF9C27B0); // Warna ungu modern
    const bgColor = Color(0xFFF9F6FB);

    return Scaffold(
      backgroundColor: bgColor,
      // PERUBAHAN 3: Bungkus body dengan Builder
      body: Builder(
        builder: (BuildContext scaffoldContext) {
          return SafeArea(
            child: Column(
              children: [
                // Tombol kembali
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 16.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ),

                // Konten utama
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        // Logo dan judul
                        Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.purple.withOpacity(0.3),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  // PERBAIKAN: Asumsi path aset Anda adalah 'assets/logo_main.jpeg'
                                  'assets/logo_main.jpeg', 
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox(
                                      height: 80,
                                      width: 80,
                                      child: Center(
                                        child: Text('Logo (Error)', style: TextStyle(fontSize: 14, color: Colors.red)),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'MyHeadStyle',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Daftar Akun',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Kotak form modern
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Input Email
                              const Text('Masukkan Email',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: emailController,
                                decoration: InputDecoration(
                                  hintText: 'Email',
                                  prefixIcon: const Icon(Icons.email_outlined, color: pinkColor),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: pinkColor, width: 2),
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 16),
                              // Input Password
                              const Text('Masukkan Password',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline, color: pinkColor),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: pinkColor, width: 2),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),
                              // Input Konfirmasi Password
                              const Text('Masukkan kembali Password',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: passwordConfirmController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  hintText: 'Konfirmasi Password',
                                  prefixIcon: const Icon(Icons.lock_reset, color: pinkColor),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: pinkColor, width: 2),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),
                              // Tombol Daftar
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  // PERUBAHAN 4: Memanggil fungsi validasi
                                  onPressed: () => _handleRegistration(scaffoldContext),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: pinkColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    shadowColor: Colors.purpleAccent.withOpacity(0.4),
                                    elevation: 6,
                                  ),
                                  child: const Text(
                                    'Daftar',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
