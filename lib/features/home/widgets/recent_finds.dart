import 'package:flutter/material.dart';
import '../../history/history_screen.dart';


class RecentFinds extends StatelessWidget {
  const RecentFinds({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Tus hallazgos recientes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () { Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );},
                child: const Text('Ver todo'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _FindCard(
                  image: 'assets/images/login_header.png',
                  title: 'Fly Agaric',
                  date: 'Hoy, 2:45 PM',
                ),
                _FindCard(
                  image: 'assets/images/login_header.png',
                  title: 'Chanterelle',
                  date: 'Oct 24, 2023',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FindCard extends StatelessWidget {
  final String image, title, date;

  const _FindCard({
    required this.image,
    required this.title,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              image,
              height: 100,
              width: 140,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(date, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
