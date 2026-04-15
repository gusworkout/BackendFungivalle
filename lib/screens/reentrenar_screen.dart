import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ReentrenarScreen extends StatefulWidget {
  const ReentrenarScreen({super.key});

  @override
  State<ReentrenarScreen> createState() => _ReentrenarScreenState();
}

class _ReentrenarScreenState extends State<ReentrenarScreen> {
  bool _isLoading = false;
  Map<String, dynamic> _estado = {};
  String _mensaje = '';

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);

  @override
  void initState() {
    super.initState();
    _cargarEstado();
  }

  Future<void> _cargarEstado() async {
    setState(() => _isLoading = true);
    try {
      final estado = await ApiService.getEstadoReentrenamiento();
      setState(() {
        _estado = estado;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _mensaje = 'Error cargando estado: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _reentrenar() async {
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.reentrenarModelo(minSugerencias: 3);

      setState(() {
        if (result['success'] == true) {
          _mensaje =
              '✅ ${result['message']}\n'
              'Imágenes agregadas: ${result['imagenes_agregadas']}\n'
              'Especies procesadas: ${result['especies_procesadas']?.length ?? 0}';
        } else {
          _mensaje = '❌ ${result['message']}';
        }
        _isLoading = false;
      });

      await _cargarEstado();
    } catch (e) {
      setState(() {
        _mensaje = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
    Color? color,
    BoxBorder? border,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: border,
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
      child: child,
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final labelColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.78) ?? Colors.grey;
    final valueColor = theme.textTheme.titleLarge?.color ?? Colors.white;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeciesTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color dotColor,
  }) {
    final theme = Theme.of(context);
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subtitleColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.78) ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF232323)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            subtitle,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final especiesPendientes = _estado['especies_pendientes'] as List? ?? [];
    final especiesDataset = _estado['especies_dataset'] as List? ?? [];
    final totalImagenes = _estado['total_imagenes_dataset'] ?? 0;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.82) ?? Colors.grey;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor:
            theme.appBarTheme.foregroundColor ?? titleColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Reentrenamiento',
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor ?? titleColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: colorScheme.primary,
          onRefresh: _cargarEstado,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).padding.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primaryGreen, darkGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withOpacity(0.20),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 72,
                        width: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.24),
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.model_training_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Centro de reentrenamiento',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Actualiza el modelo con nuevas sugerencias validadas y mejora la precisión de clasificación.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.88),
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                _buildSectionCard(
                  context,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estado del dataset',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Resumen general del material disponible para entrenamiento.',
                        style: TextStyle(
                          color: softColor,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _buildStatItem(
                            context,
                            icon: Icons.image_outlined,
                            label: 'Imágenes',
                            value: '$totalImagenes',
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          _buildStatItem(
                            context,
                            icon: Icons.category_outlined,
                            label: 'Especies',
                            value: '${especiesDataset.length}',
                            color: Colors.orange,
                          ),
                        ],
                      ),
                      if (especiesDataset.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Especies actuales',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...especiesDataset.map((e) {
                          return _buildSpeciesTile(
                            context,
                            title: '${e['nombre']}',
                            subtitle: '${e['imagenes']} imágenes',
                            dotColor: colorScheme.primary,
                          );
                        }).toList(),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                if (especiesPendientes.isNotEmpty)
                  _buildSectionCard(
                    context,
                    color: isDark
                        ? const Color(0xFF2A2115)
                        : const Color(0xFFFFF7ED),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF5E4520)
                          : const Color(0xFFF4D3A1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.pending_actions_rounded,
                                color: Colors.orange),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Especies pendientes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Estas especies ya tienen suficientes sugerencias para entrar en el reentrenamiento.',
                          style: TextStyle(
                            color: softColor,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...especiesPendientes.map((e) {
                          return _buildSpeciesTile(
                            context,
                            title: '${e['nombre']}',
                            subtitle: '${e['sugerencias']} sugerencias',
                            dotColor: Colors.orange,
                          );
                        }).toList(),
                      ],
                    ),
                  ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _reentrenar,
                    icon: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      _isLoading ? 'Procesando...' : 'Reentrenar modelo',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      disabledBackgroundColor:
                          colorScheme.primary.withOpacity(0.6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                if (_mensaje.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _buildSectionCard(
                    context,
                    color: _mensaje.contains('✅')
                        ? (isDark
                            ? const Color(0xFF16261A)
                            : const Color(0xFFF1FAF3))
                        : (isDark
                            ? const Color(0xFF2A1818)
                            : const Color(0xFFFFF1F1)),
                    border: Border.all(
                      color: _mensaje.contains('✅')
                          ? (isDark
                              ? const Color(0xFF2D5A35)
                              : const Color(0xFFB6DEC0))
                          : (isDark
                              ? const Color(0xFF5A2A2A)
                              : const Color(0xFFF0C5C5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _mensaje.contains('✅')
                              ? Icons.check_circle_outline_rounded
                              : Icons.error_outline_rounded,
                          color: _mensaje.contains('✅')
                              ? Colors.green
                              : Colors.redAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _mensaje,
                            style: TextStyle(
                              color: _mensaje.contains('✅')
                                  ? (isDark
                                      ? const Color(0xFF98D6A4)
                                      : const Color(0xFF2E6F40))
                                  : (isDark
                                      ? const Color(0xFFFF8A80)
                                      : const Color(0xFFB54747)),
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                _buildSectionCard(
                  context,
                  color: isDark
                      ? const Color(0xFF162235)
                      : const Color(0xFFF3F8FF),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2B4265)
                        : const Color(0xFFCFE0FF),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: isDark
                              ? const Color(0xFF8AB4F8)
                              : Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'El reentrenamiento puede tomar varios minutos. Asegúrate de tener al menos 3 sugerencias de la misma especie para que el modelo aprenda.',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFFB9D1FF)
                                : const Color(0xFF355C9A),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}