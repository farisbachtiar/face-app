import 'dart:ui';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'original_page.dart';
import 'gaya_rambut_page.dart';
import 'warna_page.dart';
import 'kacamata_page.dart';
import 'topi_page.dart';

class EditPage extends StatefulWidget {
  final Uint8List? capturedImage; // Terima image dari CameraPage
  final String? faceShape; // ADDED: Terima bentuk wajah dari analysis
  
  const EditPage({super.key, this.capturedImage, this.faceShape});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> with SingleTickerProviderStateMixin {
  bool _showChat = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int? hoveredIndex;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    
    // Show face shape info jika ada
    if (widget.faceShape != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showFaceShapeInfo();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSave(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Perubahan berhasil disimpan!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  // Tampilkan info bentuk wajah
  void _showFaceShapeInfo() {
    final shapeNames = {
      'oval': 'Oval',
      'round': 'Bulat',
      'square': 'Kotak',
      'heart': 'Hati',
      'oblong': 'Panjang',
      'diamond': 'Diamond',
    };

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info, color: Colors.deepPurple),
            SizedBox(width: 10),
            Text('Bentuk Wajah'),
          ],
        ),
        content: Text(
          'Bentuk wajah kamu: ${shapeNames[widget.faceShape] ?? widget.faceShape}\n\n'
          'Coba menu Gaya Rambut untuk lihat rekomendasi yang cocok!',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = [
      {'title': 'Original', 'icon': Icons.face, 'page': const OriginalPage()},
      {'title': 'Gaya Rambut', 'icon': Icons.content_cut, 'page': const GayaRambutPage()},
      {'title': 'Warna', 'icon': Icons.color_lens, 'page': const WarnaPage()},
      {'title': 'Kacamata', 'icon': Icons.remove_red_eye, 'page': const KacamataPage()},
      {'title': 'Topi', 'icon': Icons.checkroom, 'page': const TopiPage()},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4E8FF),
      appBar: AppBar(
        title: const Text(
          "Edit Wajah",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF8E24AA),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () => _handleSave(context),
            child: const Text(
              "SIMPAN",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: Stack(
        children: [
          _buildMainContent(context, menus),

          // 🌈 Chat Window
          if (_showChat)
            Positioned(
              bottom: 90,
              right: 20,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: _buildChatWindow(),
              ),
            ),

          // 💬 Tombol AI mengambang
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
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.5),
                      blurRadius: 18,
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

  // 🔹 Bagian utama dengan efek hover halus
  Widget _buildMainContent(BuildContext context, List<Map<String, Object>> menus) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 🌟 Preview wajah - UPDATED: Show captured image atau fallback ke asset
        Container(
          margin: const EdgeInsets.all(25),
          height: 240,
          width: 240,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.25),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: const LinearGradient(
              colors: [Color(0xFFE1BEE7), Color(0xFFD1C4E9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: widget.capturedImage != null
                ? Image.memory(
                    widget.capturedImage!,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    "assets/sample muka.jpeg",
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        const SizedBox(height: 20),

        // 🔹 Menu efek hover lembut
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: menus.length,
            itemBuilder: (context, index) {
              final item = menus[index];
              final isHovered = hoveredIndex == index;

              return MouseRegion(
                onEnter: (_) => setState(() => hoveredIndex = index),
                onExit: (_) => setState(() => hoveredIndex = null),
                child: GestureDetector(
                  onTap: () => _openPage(context, item['page'] as Widget),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    child: AnimatedScale(
                      scale: isHovered ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        width: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: isHovered
                              ? [
                                  BoxShadow(
                                    color: Colors.purpleAccent.withOpacity(0.4),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 33,
                              backgroundColor: isHovered
                                  ? Colors.deepPurple
                                  : Colors.purpleAccent,
                              child: Icon(
                                item['icon'] as IconData,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['title'] as String,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: isHovered
                                    ? Colors.deepPurple
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 🌐 Chat window AI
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
                Colors.purpleAccent.withOpacity(0.25)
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
                "💬 EditStyle AI",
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
                    "Halo! Saya asisten AI siap bantu kamu edit wajah 😄",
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
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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