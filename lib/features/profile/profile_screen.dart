import 'package:flutter/material.dart';
import '../../shared/models/user_profile.dart';
import 'edit_profile_screen.dart';
import 'widgets/profile_header.dart';
import 'widgets/stats_cards.dart';
import 'widgets/settings_tile.dart';
import 'package:provider/provider.dart';
import '../../shared/theme/theme_provider.dart';
import '../../shared/services/auth_service.dart';
import '../../features/login/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile user;

  @override
  void initState() {
    super.initState();

    // Estado inicial del usuario (luego vendrá del backend o storage)
    user = UserProfile(
      name: 'Alex Rivera',
      role: 'Expert Mushroom Hunter',
      location: 'Valledupar, Colombia',
      avatarPath: 'assets/avatar.png',
      identifications: 128,
      species: 42,
      contributions: 15,
    );
  }

  Future<void> _editPersonalInfo() async {
    final updatedUser = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
    );

    if (updatedUser != null && updatedUser is UserProfile) {
      setState(() {
        user = updatedUser;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil',
         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600), 
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(
              name: user.name,
              role: user.role,
              location: user.location,
              avatar: user.avatarPath,
            ),

            const SizedBox(height: 20),

            StatsCards(
              identifications: user.identifications,
              species: user.species,
              contributions: user.contributions,
            ),

            const SizedBox(height: 28),
            const Text(
              'Configuración de la cuenta',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),

            SettingsTile(
              icon: Icons.person,
              title: 'Información Personal',
              onTap: _editPersonalInfo,
            ),

            SettingsTile(
              icon: Icons.map,
              title: 'Offline Map Downloads',
              subtitle: 'Valledupar & Sierra Nevada',
              trailing: const Chip(label: Text('320MB')),
            ),

            const SizedBox(height: 20),
            const Text(
              'Preferencias',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            SettingsTile(
              icon: Icons.dark_mode,
              title: 'Moto oscuro',
              trailing: Consumer<ThemeProvider>(
                builder: (_, themeProvider, __) {
                  return Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) {
                      themeProvider.toggleTheme(value);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: () async {
                await AuthService.logout();

                if (!mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: Colors.red),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: Text(
                'FungiValle 2026',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
