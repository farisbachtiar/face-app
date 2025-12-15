import 'package:flutter/material.dart';

class OriginalPage extends StatelessWidget {
  const OriginalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mode Original")),
      body: const Center(
        child: Text("Ini halaman mode Original", style: TextStyle(fontSize: 20)),
      ),
    );
  }
}
