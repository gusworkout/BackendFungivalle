// lib/screens/finding_detail_screen.dart

import 'package:flutter/material.dart';
import 'dart:io';
import '../services/api_service.dart';

class FindingDetailScreen extends StatelessWidget {
  final Map<String, dynamic> finding;

  const FindingDetailScreen({
    Key? key,
    required this.finding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final speciesName = finding['species_name'] ?? 
                        finding['user_suggestion'] ?? 
                        'Hongo sin identificar';
    final confidence = (finding['confidence_score'] as double?) ?? 0.0;
    final dateFound = finding['date_found'];
    final location = finding['location_name'];
    final notes = finding['user_notes'];
    final imageUrl = finding['image_url'];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          speciesName.replaceAll('_', ' '),
          style: const TextStyle(fontSize: 18),
        ),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Compartir hallazgo
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: Opciones adicionales
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen grande
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                image: imageUrl != null && imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(ApiService.getImageUrl(imageUrl)),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          print('Error cargando imagen: $exception');
                        }
                      )
                    : null,
              ),
              child: imageUrl == null || imageUrl.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sin imagen',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    )
                  : null,
            ),

            // Contenido
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre de la especie
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          speciesName.replaceAll('_', ' '),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getConfidenceColor(confidence),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${(confidence * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Nombre científico (si aplica)
                  if (finding['species_name'] != null && finding['species_name'] != finding['user_suggestion'])
                    Text(
                      'Nombre científico: ${finding['species_name']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                  // Sugerencia del usuario (si aplica)
                  if (finding['user_suggestion'] != null && finding['user_suggestion'] != finding['species_name'])
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person, size: 14, color: Colors.blue[700]),
                          const SizedBox(width: 4),
                          Text(
                            'Sugerido por usuario: ${finding['user_suggestion']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Información de ubicación
                  if (location != null && location.isNotEmpty)
                    _buildInfoCard(
                      icon: Icons.location_on,
                      title: 'Ubicación',
                      content: location,
                      color: Colors.blue,
                    ),

                  // Información de fecha
                  if (dateFound != null)
                    _buildInfoCard(
                      icon: Icons.calendar_today,
                      title: 'Fecha del hallazgo',
                      content: _formatDate(dateFound),
                      color: Colors.purple,
                    ),

                  // Notas del usuario
                  if (notes != null && notes.isNotEmpty)
                    _buildInfoCard(
                      icon: Icons.description,
                      title: 'Notas',
                      content: notes,
                      color: Colors.teal,
                    ),

                  // Toxicity (esto debería venir de una API de especies)
                  _buildInfoCard(
                    icon: Icons.warning,
                    title: 'Toxicidad',
                    content: _getToxicityInfo(speciesName),
                    color: Colors.red,
                    isWarning: true,
                  ),

                  // Habitat
                  _buildInfoCard(
                    icon: Icons.forest,
                    title: 'Hábitat',
                    content: _getHabitatInfo(speciesName),
                    color: Colors.green,
                  ),

                  // Usos
                  _buildInfoCard(
                    icon: Icons.medical_services,
                    title: 'Usos',
                    content: _getUsesInfo(speciesName),
                    color: Colors.orange,
                  ),

                  const SizedBox(height: 20),

                  // Botones de acción
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // TODO: Editar hallazgo
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Compartir
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Compartir'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
    bool isWarning = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isWarning ? Colors.red[50] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWarning ? Colors.red[200]! : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isWarning ? FontWeight.w600 : FontWeight.normal,
                    color: isWarning ? Colors.red[800] : Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    if (confidence >= 0.4) return Colors.amber;
    return Colors.red;
  }

  String _formatDate(dynamic dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Hoy, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays == 1) {
        return 'Ayer, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays < 7) {
        return 'Hace ${difference.inDays} días';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateString.toString();
    }
  }

  // Datos de ejemplo - esto debería venir de una API
  String _getToxicityInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('amanita')) return '⚠️ ALTAMENTE TÓXICO - Puede ser mortal';
    if (lowerName.contains('suillus')) return '🍽️ Comestible (requiere cocción)';
    if (lowerName.contains('boletus')) return '🍽️ Comestible excelente';
    if (lowerName.contains('pleurotus')) return '🍽️ Comestible';
    if (lowerName.contains('paxillus')) return '⚠️ TÓXICO - Puede causar reacciones graves';
    return 'No determinado - Consultar con experto';
  }

  String _getHabitatInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('suillus')) return 'Bosques de coníferas, pinares';
    if (lowerName.contains('boletus')) return 'Bosques de robles y hayas';
    if (lowerName.contains('amanita')) return 'Bosques mixtos y coníferas';
    if (lowerName.contains('pleurotus')) return 'Troncos de árboles caducifolios';
    return 'Región de Valledupar, bosques húmedos';
  }

  String _getUsesInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('suillus')) return 'Gastronómico (sopas, salsas)';
    if (lowerName.contains('boletus')) return 'Gastronómico de alta calidad';
    if (lowerName.contains('pleurotus')) return 'Gastronómico, medicinal (colesterol)';
    if (lowerName.contains('trametes')) return 'Medicinal tradicional';
    return 'Sin usos registrados';
  }
}