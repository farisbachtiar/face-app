import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'dart:typed_data';
import 'face_analysis_page.dart'; // FIXED: Import FaceAnalysisPage

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  html.VideoElement? _videoElement;
  html.CanvasElement? _canvasElement;
  html.MediaStream? _stream;
  Uint8List? _capturedImage;
  bool _isCameraActive = false;
  bool _isCapturing = false;
  String _viewType = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _viewType = 'camera-video-${DateTime.now().millisecondsSinceEpoch}';
    _initCamera();
  }

  // 📸 Inisialisasi kamera dengan WebRTC
  Future<void> _initCamera() async {
    try {
      // Buat video element
      _videoElement = html.VideoElement()
        ..autoplay = true
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover';

      // Register ke Flutter
      ui_web.platformViewRegistry.registerViewFactory(
        _viewType,
        (int viewId) => _videoElement!,
      );

      // Akses kamera
      _stream = await html.window.navigator.mediaDevices!.getUserMedia({
        'video': {
          'facingMode': 'user', // 'user' = front camera, 'environment' = back camera
          'width': {'ideal': 1280},
          'height': {'ideal': 720},
        }
      });

      _videoElement!.srcObject = _stream;

      if (mounted) {
        setState(() {
          _isCameraActive = true;
          _errorMessage = null;
        });
      }
    } catch (e) {
      debugPrint('Error inisialisasi kamera: $e');
      
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal akses kamera. Pastikan izin kamera diaktifkan!';
        });
      }
    }
  }

  // 📸 Ambil snapshot dari video stream
  Future<void> _capturePhoto() async {
    if (_videoElement == null || !_isCameraActive) return;

    setState(() => _isCapturing = true);

    try {
      // Buat canvas untuk capture frame
      _canvasElement = html.CanvasElement(
        width: _videoElement!.videoWidth,
        height: _videoElement!.videoHeight,
      );

      final context = _canvasElement!.context2D;
      context.drawImage(_videoElement!, 0, 0);

      // Convert canvas ke blob lalu ke Uint8List
      final blob = await _canvasElement!.toBlob('image/jpeg', 0.95);
      final reader = html.FileReader();
      reader.readAsArrayBuffer(blob);

      await reader.onLoad.first;
      final bytes = reader.result as Uint8List;

      if (mounted) {
        setState(() {
          _capturedImage = bytes;
          _isCapturing = false;
        });

        // Stop camera stream
        _stopCamera();
      }
    } catch (e) {
      debugPrint('Error capture: $e');
      
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _errorMessage = 'Gagal mengambil foto';
        });
      }
    }
  }

  // Stop camera stream
  void _stopCamera() {
    if (_stream != null) {
      _stream!.getTracks().forEach((track) {
        track.stop();
      });
      _stream = null;
    }
    if (mounted) {
      setState(() {
        _isCameraActive = false;
      });
    }
  }

  // Retake photo
  void _retakePhoto() {
    setState(() {
      _capturedImage = null;
      _errorMessage = null;
    });
    _viewType = 'camera-video-${DateTime.now().millisecondsSinceEpoch}';
    _initCamera();
  }

  // 🎨 FIXED: Navigate ke FaceAnalysisPage
  void _processPhoto() {
    if (_capturedImage != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FaceAnalysisPage(capturedImage: _capturedImage!),
        ),
      );
    }
  }

  @override
  void dispose() {
    _stopCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kamera Aktif',
          style: TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.deepPurple),
          onPressed: () {
            _stopCamera();
            Navigator.pop(context);
          },
        ),
      ),
      body: _capturedImage == null
          ? _buildCameraView()
          : _buildPreviewView(),
    );
  }

  // Tampilan kamera aktif
  Widget _buildCameraView() {
    return Stack(
      children: [
        // Video stream
        if (_isCameraActive)
          Positioned.fill(
            child: HtmlElementView(viewType: _viewType),
          ),

        // Loading atau error
        if (!_isCameraActive)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_errorMessage == null) ...[
                  const CircularProgressIndicator(color: Colors.deepPurple),
                  const SizedBox(height: 20),
                  const Text(
                    'Mengaktifkan kamera...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Klik "Allow" jika browser minta izin kamera',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ] else ...[
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _errorMessage = null);
                      _initCamera();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),

        // Overlay guide
        if (_isCameraActive)
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 3,
                ),
              ),
            ),
          ),

        // Tombol capture
        if (_isCameraActive)
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  // Tombol ambil foto
                  GestureDetector(
                    onTap: _isCapturing ? null : _capturePhoto,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: Colors.deepPurple, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: _isCapturing
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.deepPurple,
                                strokeWidth: 3,
                              ),
                            )
                          : const Icon(
                              Icons.camera,
                              color: Colors.deepPurple,
                              size: 35,
                            ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Tap untuk ambil foto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Tampilan preview foto
  Widget _buildPreviewView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Notif sukses
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    'Foto berhasil diambil!',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Preview foto
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.memory(
                  _capturedImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Tombol retake
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _retakePhoto,
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'Ambil Ulang',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7E57C2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF7E57C2), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tombol proses
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processPhoto,
                icon: const Icon(Icons.auto_awesome, size: 24),
                label: const Text(
                  'Proses Foto',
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
            ),
          ],
        ),
      ),
    );
  }
}