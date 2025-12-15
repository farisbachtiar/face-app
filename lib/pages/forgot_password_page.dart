import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Warna utama pink seperti pada daftar
    const pinkColor = Color(0xFFDD2E7F);

    return Scaffold(
      backgroundColor: Colors.white,
      // SafeArea digunakan untuk menghindari notch/bar status
      //
      // PERUBAHAN 1:
      // Kita bungkus body dengan 'Builder' agar kita mendapatkan 'context' baru
      // yang berada DI BAWAH Scaffold. Kita sebut 'scaffoldContext'.
      body: Builder(
        builder: (BuildContext scaffoldContext) {
          return SafeArea(
            // Bungkus dengan ListView agar layar bisa discroll jika konten terlalu panjang
            child: ListView(
              // Padding hanya vertikal, padding horizontal diterapkan di dalam Column di bawah
              padding: const EdgeInsets.symmetric(vertical: 40),
              children: [
                // ROW UNTUK TOMBOL KEMBALI
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      // 1. Fungsi Tombol Back: pop() akan kembali ke halaman sebelumnya
                      onPressed: () {
                        // PERBAIKAN: Tambahkan pengecekan 'canPop'
                        // untuk menghindari error jika ini halaman pertama
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                
                // CONTAINER UTAMA (konten di bawah tombol back)
                Padding(
                  // Terapkan padding horizontal untuk semua konten lainnya
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Logo dan nama aplikasi
                      SizedBox(
                        height: 130,
                        child: Column(
                          children: [
                            // Hati-hati: path aset harus benar, atau ganti dengan placeholder jika aset tidak ada
                            // ERROR ANDA ADA DI SINI (lihat terminal di screenshot)
                            Image.asset(
                              'assets/logo_main.jpeg',
                              height: 80,
                              fit: BoxFit.contain,
                              // Gunakan errorBuilder untuk menangani error aset,
                              // sesuai dengan pesan error di screenshot Anda
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  height: 80,
                                  child: Center(
                                    child: Text(
                                      'MyHairStyle', 
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'MyHeadStyle',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Judul halaman
                      const Text(
                        'Lupa Password',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.left,
                      ),

                      const SizedBox(height: 24),

                      // Label dan input untuk email
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Masukan Email',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          hintText: 'Email',
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.blue),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.blue),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: pinkColor, width: 2),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 32),

                      // Tombol Kirim
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          //
                          // PERUBAHAN 2: INI ADALAH FUNGSI YANG ANDA MINTA
                          //
                       onPressed: () {
                            // 1. Cek apakah field email kosong
                            if (emailController.text.isEmpty) {
                              // 2. Jika kosong, tampilkan notifikasi "Gagal"
                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Silahkan isi email terlebih dahulu!!'),
                                  backgroundColor: Colors.red, // Warna merah untuk gagal
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              // 3. Jika tidak kosong, jalankan logika kirim email
                              //    dan tampilkan notifikasi "Berhasil"
                              
                              // (Tempatkan logika pengiriman email Anda di sini)

                              ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                                const SnackBar(
                                  content: Text('Berhasil mengirimkan email'),
                                  backgroundColor: Colors.green, // Warna hijau untuk sukses
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pinkColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Kirim',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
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