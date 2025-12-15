import 'package:flutter/material.dart';

class GayaRambutPage extends StatefulWidget {
  const GayaRambutPage({super.key});

  @override
  State<GayaRambutPage> createState() => _GayaRambutPageState();
}

class _GayaRambutPageState extends State<GayaRambutPage> {
  String? selectedStyle;

  final styles = [
    {'title': 'Mohawk', 'icon': Icons.face_retouching_natural},
    {'title': 'Mullet', 'icon': Icons.face_retouching_natural},
    {'title': 'Wolf Cut', 'icon': Icons.face_retouching_natural},
    {'title': 'Buzz Cut', 'icon': Icons.face_retouching_natural},
    {'title': 'Pompadour', 'icon': Icons.face_retouching_natural},
  ];

  void _simpanPilihan() {
    if (selectedStyle != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gaya rambut '$selectedStyle' berhasil disimpan!"),
          backgroundColor: Colors.purple.shade400,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      Future.delayed(const Duration(milliseconds: 800), () {
        Navigator.pop(context);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Pilih gaya rambut terlebih dahulu!"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4E8FF),
      appBar: AppBar(
        title: const Text(
          "Gaya Rambut",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF8E24AA),
        elevation: 8,
        shadowColor: Colors.deepPurple.withOpacity(0.5),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: GestureDetector(
                onTap: _simpanPilihan,
                child: const Text(
                  "SIMPAN",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 🌟 Preview gambar wajah
          Container(
            margin: const EdgeInsets.all(25),
            height: 240,
            width: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                colors: [Color(0xFFE1BEE7), Color(0xFFCE93D8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    "assets/sample muka.jpeg", // ganti sesuai file wajah kamu
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.purple.withOpacity(0.15),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 🟣 Daftar gaya rambut (horizontal)
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: styles.length,
              itemBuilder: (context, index) {
                final item = styles[index];
                final isSelected = selectedStyle == item['title'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedStyle = item['title'] as String;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${item['title']} dipilih"),
                        backgroundColor: Colors.purple.shade300,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 90,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? Colors.purple.shade100 : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: isSelected
                                  ? [Colors.purple, Colors.deepPurpleAccent]
                                  : [const Color(0xFFAB47BC), const Color(0xFFBA68C8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(3, 6),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 33,
                            backgroundColor: Colors.transparent,
                            child: Icon(
                              item['icon'] as IconData,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? Colors.purple : Colors.black87,
                          ),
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
