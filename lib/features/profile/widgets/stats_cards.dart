import 'package:flutter/material.dart';

class StatsCards extends StatelessWidget {
  final int identifications;
  final int species;
  final int contributions;

  const StatsCards({
    super.key,
    required this.identifications,
    required this.species,
    required this.contributions,
  });

  Widget _card(String label, int value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(label),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _card('Hallazgos', identifications),
        const SizedBox(width: 12),
        _card('Especies', species),
        const SizedBox(width: 12),
        _card('Contribu...', contributions),
      ],
    );
  }
}
