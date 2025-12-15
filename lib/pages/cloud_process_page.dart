import 'package:flutter/material.dart';
import 'edit_page.dart';

class CloudProcessPage extends StatefulWidget {
  const CloudProcessPage({super.key});

  @override
  State<CloudProcessPage> createState() => _CloudProcessPageState();
}

class _CloudProcessPageState extends State<CloudProcessPage> {
  bool _isProcessing = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => _isProcessing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Memproses Foto...")),
      body: Center(
        child: _isProcessing
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.purple),
                  SizedBox(height: 16),
                  Text("Memproses foto..."),
                ],
              )
            : ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditPage()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text("Lanjut ke Halaman Edit", style: TextStyle(color: Colors.white)),
              ),
      ),
    );
  }
}
