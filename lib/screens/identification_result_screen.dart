import 'package:flutter/material.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';

class IdentificationResultScreen extends StatefulWidget {
  final File imageFile;
  final Map<String, dynamic> result;
  final int userId;

  const IdentificationResultScreen({
    Key? key,
    required this.imageFile,
    required this.result,
    required this.userId,
  }) : super(key: key);

  @override
  State<IdentificationResultScreen> createState() =>
      _IdentificationResultScreenState();
}

class _IdentificationResultScreenState
    extends State<IdentificationResultScreen> {
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _suggestedNameController =
      TextEditingController();

  bool _isSaving = false;

  String? _locationName;
  double? _latitude;
  double? _longitude;

  static const Color primaryGreen = Color(0xFF2F6B3D);
  static const Color darkGreen = Color(0xFF1F4D2B);

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    if (confidence >= 0.4) return Colors.amber;
    return Colors.red;
  }

  String _getConfidenceMessage(double confidence) {
    if (confidence >= 0.8) return 'Alta confianza';
    if (confidence >= 0.6) return 'Confianza moderada';
    if (confidence >= 0.4) return 'Confianza baja';
    return 'Muy baja confianza - Podría ser una especie nueva';
  }

  void _seleccionarDeSugerencias(Map<String, dynamic> sugerencia) {
    setState(() {
      _suggestedNameController.text = sugerencia['especie'] ?? '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.white),
            children: [
              const TextSpan(text: 'Especie seleccionada: '),
              TextSpan(
                text:
                    sugerencia['especie']?.replaceAll('_', ' ') ??
                    'Desconocido',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationName =
            '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}';
      });
    } catch (e) {
      print('Error obteniendo ubicación: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black.withOpacity(0.20)
                : Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final titleColor = theme.textTheme.titleLarge?.color ?? Colors.white;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final softColor =
        theme.textTheme.bodySmall?.color?.withOpacity(0.82) ?? Colors.grey;

    final especie = widget.result['especie'] ?? 'Desconocido';
    final confianza = (widget.result['confianza'] as double?) ?? 0.0;
    final sugerencias = widget.result['sugerencias'] as List<dynamic>? ?? [];
    final isLowConfidence = confianza < 0.6 || especie == 'Desconocido';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Resultado de identificación',
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor ?? titleColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor ?? titleColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 280,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: FileImage(widget.imageFile),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black54,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          bottom: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLowConfidence
                                    ? 'Especie desconocida'
                                    : especie.replaceAll('_', ' '),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _getConfidenceColor(confianza),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  isLowConfidence
                                      ? 'Especie no reconocida'
                                      : '${(confianza * 100).toStringAsFixed(1)}% de confianza',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                                    Icon(
                                      Icons.analytics_outlined,
                                      color: _getConfidenceColor(confianza),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Nivel de confianza',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: confianza,
                                    minHeight: 12,
                                    backgroundColor: theme.dividerColor,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _getConfidenceColor(confianza),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _getConfidenceMessage(confianza),
                                        style: TextStyle(
                                          color: _getConfidenceColor(confianza),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${(confianza * 100).toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: titleColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          if (isLowConfidence)
                            _buildSectionCard(
                              context,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.lightbulb_outline_rounded,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '¿Hongo no reconocido?',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Puedes seleccionar una especie de las sugerencias o escribirla manualmente. Tu contribución ayudará a mejorar futuras identificaciones.',
                                    style: TextStyle(
                                      color: softColor,
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: _suggestedNameController,
                                    decoration: InputDecoration(
                                      hintText: '¿Qué especie crees que es?',
                                      prefixIcon: Icon(
                                        Icons.biotech_outlined,
                                        color: colorScheme.primary,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      filled: true,
                                      fillColor:
                                          theme.inputDecorationTheme.fillColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (isLowConfidence) const SizedBox(height: 18),

                          if (sugerencias.isNotEmpty)
                            _buildSectionCard(
                              context,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.tips_and_updates_outlined,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Posibles especies',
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
                                    'Toca una opción para seleccionarla.',
                                    style: TextStyle(
                                      color: softColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ...sugerencias.take(3).map((s) {
                                    final conf = s['confianza'] as double? ?? 0;
                                    final nombreEspecie =
                                        s['especie']?.replaceAll('_', ' ') ??
                                        'Desconocido';

                                    return InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () => _seleccionarDeSugerencias(s),
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color:
                                              theme.brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF232323)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: theme.dividerColor,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 9,
                                              height: 9,
                                              decoration: BoxDecoration(
                                                color: colorScheme.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                nombreEspecie,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: textColor,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _getConfidenceColor(
                                                  conf,
                                                ).withOpacity(0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                '${(conf * 100).toStringAsFixed(1)}%',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: _getConfidenceColor(
                                                    conf,
                                                  ),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.touch_app_rounded,
                                              size: 16,
                                              color: softColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  if (sugerencias.length > 3)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        'Y ${sugerencias.length - 3} más...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: softColor,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                          if (sugerencias.isNotEmpty)
                            const SizedBox(height: 18),

                          _buildSectionCard(
                            context,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Notas del hallazgo',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _notesController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Agrega notas sobre este hallazgo (ubicación, entorno, etc.)...',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    filled: true,
                                    fillColor:
                                        theme.inputDecorationTheme.fillColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (_locationName != null) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: softColor,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _locationName!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: softColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).padding.bottom > 0 ? 12 : 20,
          ),
          decoration: BoxDecoration(
            color: theme.cardColor,
            boxShadow: [
              BoxShadow(
                color: theme.brightness == Brightness.dark
                    ? Colors.black.withOpacity(0.25)
                    : Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: theme.dividerColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Descartar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          _saveFinding(context);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    disabledBackgroundColor: colorScheme.primary.withOpacity(
                      0.6,
                    ),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Guardar hallazgo',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveFinding(BuildContext context) async {
    setState(() => _isSaving = true);

    try {
      final especie = widget.result['especie'] ?? 'Desconocido';
      final confianza = widget.result['confianza'] ?? 0.0;
      final isLowConfidence = confianza < 0.6 || especie == 'Desconocido';

      String finalSpeciesName = especie;

      final userSuggestion =
          isLowConfidence && _suggestedNameController.text.isNotEmpty
          ? _suggestedNameController.text
          : null;

      if (userSuggestion != null) {
        finalSpeciesName = userSuggestion;
      }

      await ApiService.saveFinding(
        speciesName: finalSpeciesName,
        confidence: confianza,
        imagePath: widget.imageFile.path,
        notes: _notesController.text,
        latitude: _latitude,
        longitude: _longitude,
        location: _locationName,
        userId: widget.userId,
        userSuggestion: userSuggestion,
      );

      if (mounted) {
        String message = '✅ Hallazgo guardado exitosamente';

        if (userSuggestion != null) {
          message =
              '✅ ¡Gracias por tu contribución! La especie "$userSuggestion" ha sido registrada y ayudará a mejorar la app.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error guardando: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _suggestedNameController.dispose();
    super.dispose();
  }
}
