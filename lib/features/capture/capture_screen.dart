import 'dart:io';
import 'package:flutter/material.dart';

class CaptureScreen extends StatelessWidget {
  final File image;

  const CaptureScreen({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vista previa',
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),)),
      body: Column(
        children: [
          Expanded(
            child: Image.file(image, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () {
                // aquí luego irá la clasificación
              },
              child: const Text('Identificar hongo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          )
        ],
      ),
    );
  }
}
