import 'package:flutter/material.dart';
//import 'dart:io';
import '../../../shared/services/image_service.dart';


class IdentifyCard extends StatelessWidget {
  const IdentifyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1F14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Identificar Hongos(Setas)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Usa tu camara o sube una foto de tu galeria para identificar la especie.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),

          /// Take Photo
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
                  onPressed: () async {
                    final image = await ImageService().takePhoto();
                    if (image != null) {
                      debugPrint('Tomar foto: ${image.path}');
                      // Aquí luego enviamos a la pantalla de resultados
                    }
              },
              icon: const Icon(Icons.camera_alt, color: Colors.black),
              label: const Text(
                'Tomar foto',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// Gallery
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.08),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final image = await ImageService().pickFromGallery();
                if (image != null) {
                  debugPrint('Imagen seleccionada: ${image.path}');
                }
              },
              icon: const Icon(Icons.photo, color: Colors.white),
              label: const Text(
                'Galeria',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
