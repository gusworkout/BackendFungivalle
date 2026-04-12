import 'package:flutter/material.dart';
import 'package:hongosapp/features/profile/profile_screen.dart';
import 'widgets/home_appbar.dart';
import 'widgets/offline_card.dart';
import 'widgets/identify_card.dart';
import 'widgets/recent_finds.dart';
import '../map/map_screen.dart';
import '../capture/capture_screen.dart';
import '../../shared/services/image_service.dart';
import '../history/history_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: const [
              HomeAppBar(),
              SizedBox(height: 8),
              OfflineCard(),
              IdentifyCard(),
              RecentFinds(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () async {
          final image = await ImageService().takePhoto();
          if (image != null && context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CaptureScreen(image: image),
        ),
      );
    }
  },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.home, color: Colors.green),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.map),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapScreen()),
                  );
                },
              ),
              const SizedBox(width: 40),
              IconButton(
            icon: const Icon(Icons.menu_book),
            onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );
          },
        ),
              IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),

            ],
          ),
        ),
      ),
    );
  }
}
