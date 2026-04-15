import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'identification_result_screen.dart';
import 'reentrenar_screen.dart';
import 'finding_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  _ExploreScreenState createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ImagePicker _picker = ImagePicker();
  List<Map<String, dynamic>> _recentFindings = [];
  bool _isLoading = false;

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);

  @override
  void initState() {
    super.initState();
    _loadRecentFindings();
  }

  Future<void> _loadRecentFindings() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.id;

      if (userId != null) {
        final findings = await ApiService.getRecentFindings(userId);
        setState(() {
          _recentFindings = List<Map<String, dynamic>>.from(findings);
        });
      }
    } catch (e) {
      print('Error cargando hallazgos: $e');
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      _processImage(File(image.path));
    }
  }

  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      _processImage(File(image.path));
    }
  }

  Future<void> _processImage(File imageFile) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ApiService.identifyFungi(imageFile);
      _showIdentificationResult(result, imageFile);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error identificando hongo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showIdentificationResult(Map<String, dynamic> result, File imageFile) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IdentificationResultScreen(
          imageFile: imageFile,
          result: result,
          userId: authProvider.user?.id ?? 0,
        ),
      ),
    ).then((_) {
      _loadRecentFindings();
    });
  }

  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text('Cerrar sesión'),
            content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      await authProvider.logout();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesión cerrada exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _buildOfflineCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2A1F) : const Color(0xFFF5FAF5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF2E4A35) : const Color(0xFFD7E8D8),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: primaryGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Modo Offline',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Base de datos lista para zonas de Valledupar',
                  style: TextStyle(
                    fontSize: 13,
                    color: softColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentifySection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withOpacity(0.20)
                : Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search_rounded, color: colorScheme.primary),
              const SizedBox(width: 10),
              Text(
                'Identificar hongos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Usa tu cámara o sube una foto desde tu galería para identificar la especie.',
            style: TextStyle(
              fontSize: 14,
              color: softColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _takePhoto,
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Tomar foto'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    disabledBackgroundColor: colorScheme.primary.withOpacity(0.6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galería'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                    side: BorderSide(color: colorScheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                minHeight: 8,
                color: colorScheme.primary,
                backgroundColor: theme.dividerColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Identificando hongo...',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyFindings(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withOpacity(0.20)
                : Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor:
                theme.brightness == Brightness.dark
                    ? const Color(0xFF1B2A1F)
                    : Colors.green.shade50,
            child: Icon(
              Icons.forest_rounded,
              size: 34,
              color: theme.brightness == Brightness.dark
                  ? const Color(0xFF6FB37B)
                  : Colors.green.shade300,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay hallazgos recientes',
            style: TextStyle(
              color: titleColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toma una foto para identificar tu primer hongo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: softColor,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFindingCard(BuildContext context, Map<String, dynamic> finding) {
    final theme = Theme.of(context);
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    final speciesName =
        finding['species_name'] ??
        finding['user_suggestion'] ??
        'Hongo sin identificar';
    final confidence = (finding['confidence_score'] as double?) ?? 0.0;
    final imageUrl = finding['image_url'];
    final dateFound = finding['date_found'];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FindingDetailScreen(
              finding: finding,
              onDelete: () {
                _loadRecentFindings();
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor),
          boxShadow: [
            BoxShadow(
              color: theme.brightness == Brightness.dark
                  ? Colors.black.withOpacity(0.20)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                image: imageUrl != null && imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(ApiService.getImageUrl(imageUrl)),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFF1B2A1F)
                    : Colors.green[50],
              ),
              child: imageUrl == null || imageUrl.isEmpty
                  ? Icon(
                      Icons.forest,
                      color: theme.brightness == Brightness.dark
                          ? const Color(0xFF6FB37B)
                          : Colors.green[200],
                      size: 32,
                    )
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      speciesName.replaceAll('_', ' '),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: titleColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dateFound != null
                          ? _formatDate(dateFound)
                          : 'Fecha desconocida',
                      style: TextStyle(
                        fontSize: 12,
                        color: softColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getConfianzaColor(confidence).withOpacity(0.10),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.analytics_outlined,
                            size: 13,
                            color: _getConfianzaColor(confidence),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${(confidence * 100).toStringAsFixed(0)}% confianza',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getConfianzaColor(confidence),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: softColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2A1F) : const Color(0xFFF5FAF5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2E4A35) : const Color(0xFFD7E8D8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: colorScheme.primary),
              const SizedBox(width: 10),
              Text(
                'Acerca de FungiValle',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'FungiValle es una aplicación diseñada para identificar y documentar especies de hongos en la región de Valledupar, Colombia. Contribuye a la ciencia ciudadana y aprende sobre la micología local.',
            style: TextStyle(
              color: softColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Valledupar, Colombia',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final titleColor =
        theme.appBarTheme.foregroundColor ??
        theme.textTheme.titleLarge?.color ??
        Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    final bool isAdmin = authProvider.user?.isAdmin ?? false;
    final String userName = authProvider.user?.fullName ?? 'Usuario';
    final String firstName = userName.trim().split(' ').first;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, $firstName',
              style: TextStyle(
                fontSize: 13,
                color: softColor,
              ),
            ),
            Text(
              'FungiValle',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: titleColor,
              ),
            ),
          ],
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: Icon(
                Icons.settings_applications_rounded,
                color: colorScheme.primary,
              ),
              tooltip: 'Admin - Reentrenar modelo',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReentrenarScreen(),
                  ),
                );
              },
            ),
          if (authProvider.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: colorScheme.primary.withOpacity(0.15),
                  child: Text(
                    authProvider.user!.fullName.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: titleColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              } else if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                if (authProvider.user != null)
                  PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        const Text('Mi perfil'),
                      ],
                    ),
                  ),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Cerrar sesión'),
                    ],
                  ),
                ),
              ];
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: colorScheme.primary,
          onRefresh: _loadRecentFindings,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).padding.bottom + 110,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOfflineCard(context),
                const SizedBox(height: 20),
                _buildIdentifySection(context),
                const SizedBox(height: 28),
                Text(
                  'Tus hallazgos recientes',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 14),
                if (_recentFindings.isEmpty)
                  _buildEmptyFindings(context)
                else
                  ..._recentFindings.map((finding) {
                    return _buildFindingCard(context, finding);
                  }).toList(),
                const SizedBox(height: 28),
                _buildAboutSection(context),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom > 0 ? 8 : 16,
        ),
        child: FloatingActionButton(
          onPressed: _takePhoto,
          backgroundColor: colorScheme.primary,
          child: const Icon(
            Icons.camera_alt_rounded,
            size: 28,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Hoy, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays == 1) {
        return 'Ayer';
      } else if (difference.inDays < 7) {
        return 'Hace ${difference.inDays} días';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateString;
    }
  }

  Color _getConfianzaColor(double confianza) {
    if (confianza >= 0.8) return Colors.green;
    if (confianza >= 0.6) return Colors.orange;
    if (confianza >= 0.4) return Colors.amber;
    return Colors.red;
  }
}