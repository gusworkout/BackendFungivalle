import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:share_plus/share_plus.dart';

class FindingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> finding;
  final VoidCallback onDelete;

  const FindingDetailScreen({
    Key? key,
    required this.finding,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<FindingDetailScreen> createState() => _FindingDetailScreenState();
}

class _FindingDetailScreenState extends State<FindingDetailScreen> {
  bool _isDeleting = false;

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);

  Future<void> _eliminarHallazgo() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Eliminar hallazgo'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar este hallazgo? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);

    try {
      await ApiService.deleteFinding(
        findingId: widget.finding['id'],
        userId: widget.finding['user_id'],
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Hallazgo eliminado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );

        widget.onDelete();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _compartirHallazgo() async {
    final speciesName =
        widget.finding['species_name'] ??
        widget.finding['user_suggestion'] ??
        'Hongo sin identificar';
    final confidence = (widget.finding['confidence_score'] as double?) ?? 0.0;
    final location =
        widget.finding['location_name'] ?? 'Ubicación no registrada';
    final dateFound = widget.finding['date_found'];
    final notes = widget.finding['user_notes'];

    String message = '🍄 ¡He encontrado un hongo!\n\n';
    message += 'Especie: ${speciesName.replaceAll('_', ' ')}\n';
    message += 'Confianza: ${(confidence * 100).toStringAsFixed(0)}%\n';
    message += 'Ubicación: $location\n';

    if (dateFound != null) {
      message += 'Fecha: ${_formatDate(dateFound)}\n';
    }

    if (notes != null && notes.isNotEmpty) {
      message += 'Notas: $notes\n';
    }

    message += '\n🌍 FungiValle - Identificación de hongos en Valledupar';

    await Share.share(message);
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
    Color? customColor,
    BoxBorder? customBorder,
  }) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: customColor ?? theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: customBorder,
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withOpacity(0.20)
                : Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String content,
    required Color color,
    bool isWarning = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.78) ?? Colors.grey;
    final contentColor = isWarning
        ? (isDark ? const Color(0xFFFF8A80) : Colors.red[800]!)
        : (theme.textTheme.bodyLarge?.color ?? Colors.white);

    return _buildSectionCard(
      context,
      customColor: isWarning
          ? (isDark ? const Color(0xFF2A1818) : const Color(0xFFFFF5F5))
          : theme.cardColor,
      customBorder: Border.all(
        color: isWarning
            ? (isDark ? const Color(0xFF5A2A2A) : const Color(0xFFF2CACA))
            : theme.dividerColor,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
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
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: isWarning ? FontWeight.w600 : FontWeight.w400,
                    color: contentColor,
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

  String _getToxicityInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('amanita'))
      return '⚠️ Tóxico con reacciones graves (psicoactivo)';
    if (lowerName.contains('boletus')) return '🍽️ Comestible';
    if (lowerName.contains('apioperdon'))
      return '🍽️ Comestible (solo cuando es joven)';
    if (lowerName.contains('armillaria'))
      return '🍽️ Comestible (requiere cocción; puede causar molestias en algunas personas)';
    if (lowerName.contains('artomyces')) return '🍽️ Comestible';
    if (lowerName.contains('bjerkandera')) return '🚫 No comestible';
    if (lowerName.contains('calocera')) return '🚫 No comestible';
    if (lowerName.contains('calycina')) return '🚫 No comestible';
    if (lowerName.contains('cantharellus')) return '🍽️ Comestible';
    if (lowerName.contains('cerioporus'))
      return '🍽️ Comestible (solo cuando es joven)';
    if (lowerName.contains('cetraria'))
      return '🍽️ Comestible (requiere preparación)';
    if (lowerName.contains('chlorociboria')) return '🚫 No comestible';
    if (lowerName.contains('chondrostereum')) return '🚫 No comestible';
    if (lowerName.contains('cladonia')) return '🚫 No comestible';
    if (lowerName.contains('clitocybe'))
      return '⚠️ Tóxico con reacciones gastrointestinales en algunas personas';
    if (lowerName.contains('coltricia')) return '🚫 No comestible';
    if (lowerName.contains('coprinellus'))
      return '🍽️ Comestible (con precaución; no consumir con alcohol)';
    if (lowerName.contains('coprinopsis'))
      return '⚠️ Tóxico con alcohol (reacción tipo antabús)';
    if (lowerName.contains('coprinus')) return '🍽️ Comestible';
    if (lowerName.contains('crucibulum')) return '🚫 No comestible';
    if (lowerName.contains('daedaleopsis')) return '🚫 No comestible';
    if (lowerName.contains('evernia')) return '🚫 No comestible';
    if (lowerName.contains('flammulina')) return '🍽️ Comestible';
    if (lowerName.contains('fomes')) return '🚫 No comestible';
    if (lowerName.contains('fomitopsis')) return '🚫 No comestible';
    if (lowerName.contains('ganoderma')) return '🚫 No comestible';
    if (lowerName.contains('graphis')) return '🚫 No comestible';
    if (lowerName.contains('gyromitra')) return '☠️ Altamente tóxico';
    if (lowerName.contains('hericium')) return '🍽️ Comestible';
    if (lowerName.contains('hygrophoropsis'))
      return '⚠️ Tóxico leve (puede causar molestias gastrointestinales)';
    if (lowerName.contains('hypholoma')) return '⚠️ Tóxico';
    if (lowerName.contains('hypogymnia')) return '🚫 No comestible';
    if (lowerName.contains('suillus'))
      return '🍽️ Comestible (requiere retirar la cutícula)';
    if (lowerName.contains('trametes')) return '🚫 No comestible';
    if (lowerName.contains('pleurotus')) return '🍽️ Comestible';
    if (lowerName.contains('paxillus')) return '☠️ Altamente tóxico';
    if (lowerName.contains('parmelia')) return '🚫 No comestible';
    if (lowerName.contains('panellus')) return '🚫 No comestible';
    if (lowerName.contains('phallus'))
      return '🍽️ Comestible (solo en estado joven)';
    if (lowerName.contains('mutinus')) return '🚫 No comestible';
    return 'No determinado - Consultar con experto';
  }

  String _getHabitatInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('boletus'))
      return 'Bosques de coníferas y caducifolios, asociado a raíces de árboles (micorrízico)';
    if (lowerName.contains('amanita'))
      return 'Bosques de coníferas y caducifolios';
    if (lowerName.contains('apioperdon'))
      return 'Troncos en descomposición y madera muerta, generalmente en grupos';
    if (lowerName.contains('armillaria'))
      return 'Troncos, raíces y madera de árboles (parásito y saprófito en bosques)';
    if (lowerName.contains('artomyces'))
      return 'Madera muerta de árboles, especialmente en bosques caducifolios';
    if (lowerName.contains('bjerkandera'))
      return 'Madera muerta, especialmente en troncos de árboles caducifolios';
    if (lowerName.contains('calocera'))
      return 'Madera muerta de coníferas, especialmente en troncos en descomposición';
    if (lowerName.contains('calycina'))
      return 'Madera muerta, ramas y restos vegetales en descomposición';
    if (lowerName.contains('cantharellus'))
      return 'Bosques de coníferas y caducifolios, en asociación micorrízica con árboles';
    if (lowerName.contains('cerioporus'))
      return 'Troncos y madera muerta de árboles caducifolios';
    if (lowerName.contains('cetraria'))
      return 'Suelos de tundra, zonas frías y montañosas (líquen terrestre)';
    if (lowerName.contains('chlorociboria'))
      return 'Madera muerta en descomposición, especialmente en bosques húmedos';
    if (lowerName.contains('chondrostereum'))
      return 'Troncos y ramas de árboles, especialmente caducifolios (parásito y saprófito)';
    if (lowerName.contains('cladonia'))
      return 'Suelos, madera en descomposición y áreas húmedas (líquen)';
    if (lowerName.contains('clitocybe'))
      return 'Bosques de coníferas y caducifolios, hojarasca';
    if (lowerName.contains('coltricia'))
      return 'Suelos arenosos en bosques de coníferas';
    if (lowerName.contains('coprinellus'))
      return 'Madera en descomposición, troncos y raíces';
    if (lowerName.contains('coprinopsis'))
      return 'Suelos ricos en materia orgánica, cerca de madera';
    if (lowerName.contains('coprinus'))
      return 'Praderas, jardines y suelos ricos en nutrientes';
    if (lowerName.contains('crucibulum'))
      return 'Madera en descomposición y restos vegetales';
    if (lowerName.contains('daedaleopsis'))
      return 'Madera muerta de árboles caducifolios, especialmente sauces';
    if (lowerName.contains('evernia'))
      return 'Sobre ramas de árboles (líquen), en climas fríos y templados';
    if (lowerName.contains('flammulina'))
      return 'Troncos y madera muerta, especialmente en climas fríos';
    if (lowerName.contains('fomes'))
      return 'Troncos de árboles (especialmente abedules), parásito y saprófito';
    if (lowerName.contains('fomitopsis')) return 'Troncos de abedules';
    if (lowerName.contains('ganoderma'))
      return 'Troncos de árboles (caducifolios), saprófito y parásito';
    if (lowerName.contains('graphis'))
      return 'Corteza de árboles (líquen), en ambientes húmedos';
    if (lowerName.contains('gyromitra'))
      return 'Bosques de coníferas, suelos arenosos';
    if (lowerName.contains('hericium'))
      return 'Madera muerta de árboles caducifolios';
    if (lowerName.contains('hygrophoropsis'))
      return 'Suelos de bosques, entre hojarasca y coníferas';
    if (lowerName.contains('hypholoma'))
      return 'Madera muerta, especialmente de árboles caducifolios';
    if (lowerName.contains('hypogymnia'))
      return 'Corteza de árboles (líquen), en bosques templados';
    if (lowerName.contains('suillus'))
      return 'Bosques de coníferas, asociado a pinos';
    if (lowerName.contains('trametes'))
      return 'Madera muerta de árboles, especialmente caducifolios';
    if (lowerName.contains('pleurotus'))
      return 'Madera muerta de árboles caducifolios, en troncos y ramas';
    if (lowerName.contains('paxillus'))
      return 'Bosques de coníferas y caducifolios, asociado a raíces de árboles';
    if (lowerName.contains('parmelia'))
      return 'Corteza de árboles y rocas (líquen), en ambientes variados';
    if (lowerName.contains('panellus'))
      return 'Madera en descomposición, en grupos';
    if (lowerName.contains('phallus'))
      return 'Suelos ricos en materia orgánica, bosques y jardines';
    if (lowerName.contains('mutinus'))
      return 'Suelos ricos en materia orgánica, madera en descomposición';
    return 'Región de Valledupar, bosques húmedos';
  }

  String _getUsesInfo(String speciesName) {
    final lowerName = speciesName.toLowerCase();
    if (lowerName.contains('amanita'))
      return 'Sin uso gastronómico; sin valor medicinal relevante';
    if (lowerName.contains('boletus')) return 'Gastronómico (muy apreciado)';
    if (lowerName.contains('apioperdon'))
      return 'Gastronómico (consumo cuando la carne interna es blanca y firme)';
    if (lowerName.contains('armillaria')) return 'Gastronómico (bien cocido)';
    if (lowerName.contains('artomyces'))
      return 'Gastronómico (consumo ocasional)';
    if (lowerName.contains('bjerkandera'))
      return 'Ecológico (descomposición de madera); potencial en biotecnología';
    if (lowerName.contains('calocera'))
      return 'Ecológico (descomposición de madera)';
    if (lowerName.contains('calycina'))
      return 'Ecológico (descomposición de materia orgánica)';
    if (lowerName.contains('cantharellus'))
      return 'Gastronómico (muy apreciado)';
    if (lowerName.contains('cerioporus'))
      return 'Gastronómico (consumo en estado joven)';
    if (lowerName.contains('cetraria'))
      return 'Medicinal y gastronómico (tradicional)';
    if (lowerName.contains('chlorociboria'))
      return 'Biotecnológico/artístico (tinción natural de madera)';
    if (lowerName.contains('chondrostereum'))
      return 'Biocontrol (control de crecimiento de árboles); ecológico';
    if (lowerName.contains('cladonia'))
      return 'Ecológico (indicador ambiental)';
    if (lowerName.contains('clitocybe'))
      return 'Sin uso gastronómico recomendado';
    if (lowerName.contains('coltricia')) return 'Ecológico';
    if (lowerName.contains('coprinellus')) return 'Ecológico';
    if (lowerName.contains('coprinopsis')) return 'Sin uso gastronómico seguro';
    if (lowerName.contains('coprinus'))
      return 'Gastronómico (muy apreciado joven)';
    if (lowerName.contains('crucibulum')) return 'Ecológico';
    if (lowerName.contains('daedaleopsis')) return 'Ecológico';
    if (lowerName.contains('evernia')) return 'Industria (perfumería)';
    if (lowerName.contains('flammulina')) return 'Gastronómico';
    if (lowerName.contains('fomes'))
      return 'Tradicional (yesca/tinder), medicinal';
    if (lowerName.contains('fomitopsis')) return 'Medicinal tradicional';
    if (lowerName.contains('ganoderma')) return 'Medicinal tradicional';
    if (lowerName.contains('graphis')) return 'Ecológico (indicador ambiental)';
    if (lowerName.contains('gyromitra'))
      return 'Sin uso seguro (históricamente consumido con riesgo)';
    if (lowerName.contains('hericium'))
      return 'Gastronómico y potencial medicinal';
    if (lowerName.contains('hygrophoropsis'))
      return 'Sin uso gastronómico recomendado';
    if (lowerName.contains('hypholoma')) return 'Gastronómico';
    if (lowerName.contains('hypogymnia'))
      return 'Ecológico (indicador ambiental)';
    if (lowerName.contains('suillus')) return 'Gastronómico';
    if (lowerName.contains('trametes')) return 'Medicinal y biotecnológico';
    if (lowerName.contains('pleurotus')) return 'Gastronómico y medicinal';
    if (lowerName.contains('paxillus')) return 'Sin uso seguro';
    if (lowerName.contains('parmelia'))
      return 'Ecológico (indicador ambiental)';
    if (lowerName.contains('panellus'))
      return 'Bioluminiscencia (investigación)';
    if (lowerName.contains('phallus')) return 'Gastronómico (en fase de huevo)';
    if (lowerName.contains('mutinus')) return 'Ecológico';
    return 'Sin usos registrados';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.8) ?? Colors.grey;

    final speciesName =
        widget.finding['species_name'] ??
        widget.finding['user_suggestion'] ??
        'Hongo sin identificar';
    final confidence = (widget.finding['confidence_score'] as double?) ?? 0.0;
    final dateFound = widget.finding['date_found'];
    final location = widget.finding['location_name'];
    final notes = widget.finding['user_notes'];
    final imageUrl = widget.finding['image_url'];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor ?? titleColor,
        elevation: 0,
        title: Text(
          speciesName.replaceAll('_', ' '),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
            color: theme.appBarTheme.foregroundColor ?? titleColor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _isDeleting ? null : _compartirHallazgo,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _isDeleting ? null : _eliminarHallazgo,
            color: Colors.red[300],
          ),
        ],
      ),
      body: _isDeleting
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Eliminando hallazgo...'),
                ],
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 360,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? const Color(0xFF1E1E1E)
                            : Colors.grey[200],
                        image: imageUrl != null && imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(
                                  ApiService.getImageUrl(imageUrl),
                                ),
                                fit: BoxFit.cover,
                                onError: (exception, stackTrace) {
                                  print('Error cargando imagen: $exception');
                                },
                              )
                            : null,
                      ),
                      child: imageUrl == null || imageUrl.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 64,
                                    color: softColor,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sin imagen',
                                    style: TextStyle(color: softColor),
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionCard(
                            context,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        speciesName.replaceAll('_', ' '),
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: titleColor,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getConfidenceColor(confidence),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${(confidence * 100).toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (widget.finding['species_name'] != null &&
                                    widget.finding['species_name'] !=
                                        widget.finding['user_suggestion'])
                                  Text(
                                    'Nombre científico: ${widget.finding['species_name']}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: softColor,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                if (widget.finding['user_suggestion'] != null &&
                                    widget.finding['user_suggestion'] !=
                                        widget.finding['species_name'])
                                  Container(
                                    margin: const EdgeInsets.only(top: 10),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.brightness == Brightness.dark
                                          ? const Color(0xFF1D2A3A)
                                          : const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.person_outline_rounded,
                                          size: 14,
                                          color:
                                              theme.brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF8AB4F8)
                                              : Colors.blue[700],
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            'Sugerido por usuario: ${widget.finding['user_suggestion']}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  theme.brightness ==
                                                      Brightness.dark
                                                  ? const Color(0xFF8AB4F8)
                                                  : Colors.blue[700],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          if (location != null && location.isNotEmpty)
                            _buildInfoCard(
                              context,
                              icon: Icons.location_on_outlined,
                              title: 'Ubicación',
                              content: location,
                              color: Colors.blue,
                            ),

                          if (dateFound != null)
                            _buildInfoCard(
                              context,
                              icon: Icons.calendar_today_outlined,
                              title: 'Fecha del hallazgo',
                              content: _formatDate(dateFound),
                              color: Colors.purple,
                            ),

                          if (notes != null && notes.isNotEmpty)
                            _buildInfoCard(
                              context,
                              icon: Icons.description_outlined,
                              title: 'Notas',
                              content: notes,
                              color: Colors.teal,
                            ),

                          _buildInfoCard(
                            context,
                            icon: Icons.warning_amber_rounded,
                            title: 'Toxicidad',
                            content: _getToxicityInfo(speciesName),
                            color: Colors.red,
                            isWarning: true,
                          ),

                          _buildInfoCard(
                            context,
                            icon: Icons.forest_outlined,
                            title: 'Hábitat',
                            content: _getHabitatInfo(speciesName),
                            color: Colors.green,
                          ),

                          _buildInfoCard(
                            context,
                            icon: Icons.medical_services_outlined,
                            title: 'Usos',
                            content: _getUsesInfo(speciesName),
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
