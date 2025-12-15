import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'edit_page.dart';

class FaceAnalysisPage extends StatefulWidget {
  final Uint8List capturedImage;

  const FaceAnalysisPage({super.key, required this.capturedImage});

  @override
  State<FaceAnalysisPage> createState() => _FaceAnalysisPageState();
}

class _FaceAnalysisPageState extends State<FaceAnalysisPage> {
  String? selectedFaceShape;
  String selectedGender = 'male'; // Default gender
  bool isAnalyzing = false;
  Map<String, dynamic>? aiResult;

  // Bentuk wajah dengan ilustrasi
  final faceShapes = {
    'oval': {'name': 'Oval', 'icon': '🥚', 'desc': 'Panjang > lebar, seimbang'},
    'round': {'name': 'Bulat', 'icon': '⚪', 'desc': 'Panjang ≈ lebar, pipi penuh'},
    'square': {'name': 'Kotak', 'icon': '◼️', 'desc': 'Rahang tegas, dahi lebar'},
    'heart': {'name': 'Hati', 'icon': '❤️', 'desc': 'Dahi lebar, dagu runcing'},
    'oblong': {'name': 'Panjang', 'icon': '📏', 'desc': 'Wajah memanjang'},
    'diamond': {'name': 'Diamond', 'icon': '💎', 'desc': 'Tulang pipi tinggi'},
  };

  // Rekomendasi gaya rambut untuk LAKI-LAKI
  final maleRecommendations = {
    'oval': [
      '✨ Hampir semua gaya cocok!',
      '🔥 Undercut',
      '💫 Pompadour',
      '✂️ Side Part',
      '🎯 Crew Cut',
      '🌟 Quiff'
    ],
    'round': [
      '⬆️ Quiff (volume di atas)',
      '🔀 Side Swept',
      '📐 High Fade',
      '✨ Angular Fringe',
      '❌ Hindari: Bowl cut'
    ],
    'square': [
      '🎨 Textured Crop',
      '✂️ Side Part',
      '💫 Messy Quiff',
      '📏 Medium Length',
      '❌ Hindari: Buzz cut'
    ],
    'heart': [
      '🔀 Side Fringe',
      '📏 Medium Length',
      '✂️ Layered Cut',
      '🌊 Soft Waves',
      '❌ Hindari: Slicked back'
    ],
    'oblong': [
      '✨ Fringe/Bang',
      '✂️ Side Part',
      '⬆️ Short Sides Long Top',
      '🎨 Layered',
      '❌ Hindari: Long straight'
    ],
    'diamond': [
      '🔀 Side Swept',
      '💫 Textured Quiff',
      '✨ Fringe',
      '🎯 Medium Volume',
      '❌ Hindari: Very short sides'
    ],
  };

  // Rekomendasi gaya rambut untuk PEREMPUAN
  final femaleRecommendations = {
    'oval': [
      '✨ Hampir semua gaya cocok!',
      '💇‍♀️ Long Layers',
      '🌊 Beach Waves',
      '✂️ Bob Cut',
      '💫 Pixie Cut',
      '🎀 Ponytail tinggi/rendah'
    ],
    'round': [
      '📏 Long Straight (memanjangkan)',
      '✨ Side-Swept Bangs',
      '💇‍♀️ Layered Lob',
      '🌊 Loose Waves',
      '❌ Hindari: Blunt bangs'
    ],
    'square': [
      '🌊 Soft Waves',
      '✂️ Long Bob (Lob)',
      '✨ Side Part',
      '💇‍♀️ Layered Cut',
      '❌ Hindari: Blunt straight'
    ],
    'heart': [
      '✂️ Chin-Length Bob',
      '🌊 Side-Swept Layers',
      '💇‍♀️ Long Layers',
      '✨ Wispy Bangs',
      '❌ Hindari: Short crop'
    ],
    'oblong': [
      '✨ Blunt Bangs',
      '🌊 Shoulder-Length Waves',
      '💇‍♀️ Layered Bob',
      '✂️ Side Bangs',
      '❌ Hindari: Very long straight'
    ],
    'diamond': [
      '✨ Side-Swept Fringe',
      '🌊 Soft Curls',
      '💇‍♀️ Chin-Length Bob',
      '✂️ Layered Cut',
      '❌ Hindari: Slicked back'
    ],
  };

  // AI Detection dengan Face++
  Future<void> detectFaceWithAI() async {
    setState(() => isAnalyzing = true);

    try {
      // GANTI dengan API key kamu dari https://console.faceplusplus.com/
      const apiKey = 'YdpgmOWTdhbDW6l54gSQHi3ARV9kSxAq';
      const apiSecret = 'taxC7hLaiZJSfBCu5YtoCQU32w0BUIIA';

      String base64Image = base64Encode(widget.capturedImage);

      final response = await http.post(
        Uri.parse('https://api-us.faceplusplus.com/facepp/v3/detect'),
        body: {
          'api_key': apiKey,
          'api_secret': apiSecret,
          'image_base64': base64Image,
          'return_attributes': 'gender,age,facequality',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['faces'] != null && data['faces'].isNotEmpty) {
          setState(() {
            aiResult = data['faces'][0];
            selectedFaceShape = _estimateFaceShape(data['faces'][0]);
            
            // Auto detect gender jika ada
            if (data['faces'][0]['attributes']?['gender'] != null) {
              final genderData = data['faces'][0]['attributes']['gender'];
              selectedGender = genderData['value'].toLowerCase();
            }
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Analisis AI berhasil!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          throw Exception('Wajah tidak terdeteksi');
        }
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error AI detection: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ AI detection gagal: ${e.toString()}'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Pilih Manual',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      setState(() => isAnalyzing = false);
    }
  }

  String _estimateFaceShape(Map<String, dynamic> faceData) {
    return 'oval'; // Default
  }

  void _proceedToEdit() {
    if (selectedFaceShape != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => EditPage(
            capturedImage: widget.capturedImage,
            faceShape: selectedFaceShape,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Pilih bentuk wajah dulu!'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  // Get rekomendasi berdasarkan gender
  List<String> _getRecommendations() {
    if (selectedFaceShape == null) return [];
    
    if (selectedGender == 'female') {
      return femaleRecommendations[selectedFaceShape] ?? [];
    } else {
      return maleRecommendations[selectedFaceShape] ?? [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Analisis Wajah',
          style: TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Preview foto
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  widget.capturedImage,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // PILIH GENDER
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '👤 Jenis Kelamin:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selectedGender = 'male'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedGender == 'male'
                                  ? Colors.blue
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedGender == 'male'
                                    ? Colors.blue
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.male,
                                  color: selectedGender == 'male'
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Laki-laki',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: selectedGender == 'male'
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selectedGender = 'female'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedGender == 'female'
                                  ? Colors.pink
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedGender == 'female'
                                    ? Colors.pink
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.female,
                                  color: selectedGender == 'female'
                                      ? Colors.white
                                      : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Perempuan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: selectedGender == 'female'
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Tombol AI Detection
            ElevatedButton.icon(
              onPressed: isAnalyzing ? null : detectFaceWithAI,
              icon: isAnalyzing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.auto_awesome, size: 24),
              label: Text(
                isAnalyzing ? 'Menganalisis...' : '🤖 Deteksi Otomatis (AI)',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 10),

            // Header manual selection
            const Text(
              '✋ Atau Pilih Manual:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 15),

            // Grid pilihan bentuk wajah
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: faceShapes.length,
              itemBuilder: (context, index) {
                final key = faceShapes.keys.elementAt(index);
                final shape = faceShapes[key]!;
                final isSelected = selectedFaceShape == key;

                return GestureDetector(
                  onTap: () => setState(() => selectedFaceShape = key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.deepPurple
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? Colors.deepPurple
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: Colors.deepPurple.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          shape['icon'] as String,
                          style: const TextStyle(fontSize: 40),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          shape['name'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shape['desc'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected
                                ? Colors.white70
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            // Rekomendasi jika sudah pilih
            if (selectedFaceShape != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: selectedGender == 'female'
                        ? [Colors.pink.shade50, Colors.purple.shade50]
                        : [Colors.blue.shade50, Colors.cyan.shade50],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selectedGender == 'female'
                        ? Colors.pink.shade200
                        : Colors.blue.shade200,
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb,
                          color: selectedGender == 'female'
                              ? Colors.pink
                              : Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rekomendasi ${selectedGender == 'female' ? 'Perempuan' : 'Laki-laki'} - ${faceShapes[selectedFaceShape]!['name']}:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: selectedGender == 'female'
                                  ? Colors.pink.shade700
                                  : Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._getRecommendations().map((rec) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rec.startsWith('❌') ? '❌' : '✓',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: rec.startsWith('❌')
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  rec.replaceAll('❌', '').replaceAll('✨', '').replaceAll('🔥', '').replaceAll('💫', '').replaceAll('✂️', '').replaceAll('🎯', '').replaceAll('🌟', '').replaceAll('⬆️', '').replaceAll('🔀', '').replaceAll('📐', '').replaceAll('🎨', '').replaceAll('📏', '').replaceAll('🌊', '').replaceAll('💇‍♀️', '').replaceAll('🎀', '').trim(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: rec.startsWith('❌')
                                        ? Colors.red.shade700
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Tombol lanjut ke edit
            ElevatedButton.icon(
              onPressed: _proceedToEdit,
              icon: const Icon(Icons.arrow_forward, size: 24),
              label: const Text(
                'Lanjut ke Edit',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}