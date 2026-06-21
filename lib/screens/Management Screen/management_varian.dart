import 'package:flutter/material.dart';

class VariantPage extends StatelessWidget {
  const VariantPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Varian'),
        backgroundColor: const Color(0xFF3EB3E4),
      ),
      body: const Center(
        child: Text(
          'COMING SOON !',
          style: TextStyle(
            color: Colors.red,         // Mengubah warna teks menjadi merah
            fontWeight: FontWeight.bold, // Mengubah teks menjadi bold
            fontSize: 30,               // Mengubah ukuran font menjadi lebih besar
          ),
        ),
      ),
    );
  }
}
