import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'dart:typed_data';
import 'face_analysis_page.dart'; // ADDED: Import FaceAnalysisPage

class PilihGambarPage extends StatefulWidget {
  const PilihGambarPage({super.key});

  @override
  State<PilihGambarPage> createState() => _PilihGambarPageState();
}

class _PilihGambarPageState extends State<PilihGambarPage> {
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Langsung buka galeri saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openGallery();
    });
  }

  // 🖼️ LANGSUNG BUKA GALERI
  Future<void> _openGallery() async {
    try {
      final html.FileUploadInputElement uploadInput = html.FileUploadInputElement()
        ..accept = 'image/*'; // Tanpa capture = buka galeri
      
      uploadInput.click();

      uploadInput.onChange.listen((event) async {
        final files = uploadInput.files;
        if (files != null && files.isNotEmpty) {
          final file = files[0];
          final reader = html.FileReader();

          reader.readAsArrayBuffer(file);
          reader.onLoadEnd.listen((event) {
            setState(() {
              _imageBytes = reader.result as Uint8List?;
              _imageName = file.name;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Foto berhasil dipilih!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          });
        } else {
          // User cancel, kembali ke home
          Navigator.pop(context);
        }
      });
    } catch (e) {
      debugPrint("Error galeri: $e");
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Gagal membuka galeri: $e'),
            backgroundColor: Colors.red,
          ),
        );
        // Kembali ke home jika error
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      }
    }
  }

  // Pilih foto lain
  void _pickAnotherPhoto() {
    setState(() {
      _imageBytes = null;
      _imageName = null;
    });
    _openGallery();
  }

  // UPDATED: Navigate ke FaceAnalysisPage
  void _processPhoto() {
    if (_imageBytes != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FaceAnalysisPage(capturedImage: _imageBytes!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Belum ada foto yang dipilih!'),
          backgroundColor: Colors.orange,
        ),
      );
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
          'Galeri',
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
      body: _imageBytes == null
          ? _buildWaitingView()
          : _buildPreviewView(),
    );
  }

  // Tampilan saat menunggu pilih foto
  Widget _buildWaitingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.pinkAccent.withOpacity(0.2),
                  Colors.purpleAccent.withOpacity(0.1),
                ],
              ),
            ),
            child: Icon(
              Icons.photo_library,
              size: 80,
              color: Colors.pinkAccent.withOpacity(0.6),
            ),
          ),
          
          const SizedBox(height: 30),

          const Text(
            'Membuka Galeri...',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Silakan pilih foto Anda',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),

          const SizedBox(height: 30),

          const CircularProgressIndicator(
            color: Colors.pinkAccent,
          ),

          const SizedBox(height: 30),

          TextButton.icon(
            onPressed: _openGallery,
            icon: const Icon(Icons.refresh),
            label: const Text('Buka Galeri Lagi'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.pinkAccent,
            ),
          ),
        ],
      ),
    );
  }

  // Tampilan preview foto
  Widget _buildPreviewView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Preview Foto
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pinkAccent.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  _imageBytes!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Info File
            if (_imageName != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, 
                      size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _imageName!,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // Tombol Pilih Foto Lain
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isProcessing ? null : _pickAnotherPhoto,
                icon: const Icon(Icons.photo_library),
                label: const Text(
                  'Pilih Foto Lain',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFAB47BC),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(
                    color: Color(0xFFAB47BC),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tombol Proses/Lanjutkan - UPDATED
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _processPhoto,
                icon: _isProcessing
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
                  _isProcessing ? 'Memproses...' : 'Proses Foto',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
            ),
          ],
        ),
      ),
    );
  }
}