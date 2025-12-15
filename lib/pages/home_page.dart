import 'dart:ui';
import 'package:flutter/material.dart';
import 'camera_page.dart';
import 'login_page.dart';
import 'pilih_gambar_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  bool _showChat = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleLogout(BuildContext context) async {
    // Tutup dialog konfirmasi terlebih dahulu
    if (Navigator.canPop(context)) {
      Navigator.pop(context); 
    }
    
    print('Pengguna berhasil Logout dan sesi dihapus.');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  // --- FUNGSI BARU: Konfirmasi Logout ---
  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            "Konfirmasi Logout",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple),
          ),
          content: const Text(
            "Apakah Anda yakin ingin keluar dari akun ini?",
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Tutup dialog
              },
              child: const Text(
                "Tidak",
                style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _handleLogout(context), // Panggil fungsi logout
              child: const Text("Ya, Logout", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
  // ------------------------------------

  void _showCloudDialog(BuildContext context, {required bool fromCamera}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Pemrosesan Foto Cloud",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        content: const Text(
          "Setiap foto akan dienkripsi dan disimpan sementara di server cloud untuk pemrosesan gambar.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Batalkan",
              style: TextStyle(
                color: Colors.deepPurple,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
            onPressed: () {
              Navigator.pop(context);
              if (fromCamera) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CameraPage()));
              } else {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PilihGambarPage()));
              }
            },
            child: const Text("Setuju", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "MyHeadStyle",
          style: TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            // --- PANGGIL FUNGSI KONFIRMASI BARU DI SINI ---
            onPressed: () => _showLogoutConfirmationDialog(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          _buildMainContent(context),

          // 🌈 Chat Window muncul dengan efek animasi
          if (_showChat)
            Positioned(
              bottom: 90,
              right: 20,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: _buildChatWindow(),
              ),
            ),

          // 💬 Tombol chatbot mengambang
          Positioned(
            bottom: 20,
            right: 20,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _showChat = !_showChat;
                  if (_showChat) {
                    _controller.forward(from: 0);
                  } else {
                    _controller.reverse();
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: _showChat
                        ? [Colors.deepPurpleAccent, Colors.purple]
                        : [Colors.purpleAccent, Colors.deepPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.smart_toy_outlined,
                    color: Colors.white, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🌟 Logo efek menyala bundar
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFFB388FF),
                    Color(0xFF7E57C2),
                    Color(0xFF311B92),
                  ],
                  radius: 0.8,
                  center: Alignment(0.0, 0.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withOpacity(0.7),
                    blurRadius: 25,
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.purpleAccent.withOpacity(0.4),
                    blurRadius: 50,
                    spreadRadius: 30,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: ClipOval(
                child: Image.asset(
                  "assets/logo_main.jpeg",
                  height: 170,
                  width: 170,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person,
                          size: 160, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 35),

            const Text(
              "Pilih Sumber Gambar",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 45),

            Wrap(
              spacing: 25,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                _buildModernButton(
                  context,
                  icon: Icons.camera_alt_outlined,
                  label: "Kamera",
                  color1: const Color(0xFF7E57C2),
                  color2: const Color(0xFF9575CD),
                  onTap: () => _showCloudDialog(context, fromCamera: true),
                ),
                _buildModernButton(
                  context,
                  icon: Icons.photo_outlined,
                  label: "Galeri",
                  color1: const Color(0xFFAB47BC),
                  color2: const Color(0xFFCE93D8),
                  onTap: () => _showCloudDialog(context, fromCamera: false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color1,
    required Color color2,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 150,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color1, color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color1.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(3, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🌐 Widget jendela chat transparan modern
  Widget _buildChatWindow() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 280,
          height: 350,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.6),
                Colors.purpleAccent.withOpacity(0.2)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
          ),
          child: Column(
            children: [
              const Text(
                "💬 MyHeadStyle AI",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const Divider(color: Colors.white54),
              const Expanded(
                child: Center(
                  child: Text(
                    "Halo! Saya asisten AI siap bantu kamu 😄\nTanyakan apapun seputar edit wajah!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black87, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: InputDecoration(
                  hintText: "Ketik pesan...",
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.7),
                  suffixIcon: const Icon(Icons.send, color: Colors.deepPurple),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide:
                        BorderSide(color: Colors.purple.withOpacity(0.3)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}