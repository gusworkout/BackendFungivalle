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
          _mensaje = '✅ ${result['message']}\nImágenes agregadas: ${result['imagenes_agregadas']}\nEspecies: ${result['especies_procesadas']?.length ?? 0}';
        } else {
          _mensaje = '❌ ${result['message']}';
        }
        _isLoading = false;
      });
      
      // Recargar estado después de reentrenar
      await _cargarEstado();
      
    } catch (e) {
      setState(() {
        _mensaje = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final especiesPendientes = _estado['especies_pendientes'] as List? ?? [];
    final especiesDataset = _estado['especies_dataset'] as List? ?? [];
    final totalImagenes = _estado['total_imagenes_dataset'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reentrenamiento de Modelo'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _cargarEstado,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de estado
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📊 Estado del Dataset',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Total de imágenes: $totalImagenes'),
                      Text('Especies en dataset: ${especiesDataset.length}'),
                      if (especiesDataset.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        const Text('Especies actuales:'),
                        ...especiesDataset.map((e) => Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text('• ${e['nombre']}: ${e['imagenes']} imágenes'),
                        )),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tarjeta de especies pendientes
              if (especiesPendientes.isNotEmpty)
                Card(
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.pending, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              'Especies pendientes (3+ sugerencias)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...especiesPendientes.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• ${e['nombre']}: ${e['sugerencias']} sugerencias'),
                        )),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Botón de reentrenar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _reentrenar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Reentrenar Modelo'),
                ),
              ),

              const SizedBox(height: 20),

              // Mensaje
              if (_mensaje.isNotEmpty)
                Card(
                  color: _mensaje.contains('✅') ? Colors.green[50] : Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _mensaje,
                      style: TextStyle(
                        color: _mensaje.contains('✅') ? Colors.green[800] : Colors.red[800],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Advertencia
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'El reentrenamiento puede tomar varios minutos. '
                        'Asegúrate de tener al menos 3 sugerencias de la misma especie '
                        'para que el modelo aprenda.',
                        style: TextStyle(fontSize: 12),
                      ),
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