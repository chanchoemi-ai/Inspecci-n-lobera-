import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  runApp(const LoberaApp());
}

class LoberaApp extends StatelessWidget {
  const LoberaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inspección Red Lobera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const DatosJaulaScreen(),
    );
  }
}

enum TipoHallazgo { rotura, restoNaufrago }

enum CaraRed { cara1, cara2, cara3, cara4, fondo, planoUnificado }

extension CaraRedExt on CaraRed {
  String get etiquetaCorta {
    switch (this) {
      case CaraRed.cara1:
        return 'Cara 1';
      case CaraRed.cara2:
        return 'Cara 2';
      case CaraRed.cara3:
        return 'Cara 3';
      case CaraRed.cara4:
        return 'Cara 4';
      case CaraRed.fondo:
        return 'Fondo';
      case CaraRed.planoUnificado:
        return 'Plano 30x30';
    }
  }

  String get etiquetaCompleta {
    switch (this) {
      case CaraRed.cara1:
        return 'Cara 1 (Pasillo / Norte)';
      case CaraRed.cara2:
        return 'Cara 2 (Este)';
      case CaraRed.cara3:
        return 'Cara 3 (Canal / Sur)';
      case CaraRed.cara4:
        return 'Cara 4 (Oeste)';
      case CaraRed.fondo:
        return 'Fondo de Red';
      case CaraRed.planoUnificado:
        return 'Plano Unificado 30x30 (Paredes y Fondo)';
    }
  }
}

class Hallazgo {
  int numero;
  final CaraRed cara;
  final double x; // 0.0 a 1.0 dentro de la cuadrícula
  final double y; // 0.0 a 1.0 dentro de la cuadrícula
  final String relingaDetectada;
  final TipoHallazgo tipo;
  final String subtipo;
  final String observacion;
  final Uint8List? fotoBytes;

  Hallazgo({
    required this.numero,
    required this.cara,
    required this.x,
    required this.y,
    required this.relingaDetectada,
    required this.tipo,
    required this.subtipo,
    required this.observacion,
    this.fotoBytes,
  });
}

// ==========================================================
// PANTALLA 1: ENCABEZADO (CENTRO, N° JAULA, DIMENSIÓN)
// ==========================================================
class DatosJaulaScreen extends StatefulWidget {
  const DatosJaulaScreen({super.key});

  @override
  State<DatosJaulaScreen> createState() => _DatosJaulaScreenState();
}

class _DatosJaulaScreenState extends State<DatosJaulaScreen> {
  final _centroCtrl = TextEditingController();
  final _jaulaCtrl = TextEditingController();
  String _dimension = '30x30';
  final List<String> _dimensiones = ['40x40', '30x30', '20x20'];

  @override
  void dispose() {
    _centroCtrl.dispose();
    _jaulaCtrl.dispose();
    super.dispose();
  }

  void _continuar() {
    final centro = _centroCtrl.text.trim();
    final jaula = _jaulaCtrl.text.trim();

    if (centro.isEmpty || jaula.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor ingresa el Centro y el N° de Jaula antes de continuar.',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanoRedScreen(
          centro: centro,
          numeroJaula: jaula,
          dimension: _dimension,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F9),
      appBar: AppBar(
        title: const Text(
          'Inspección Red Lobera',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0D47A1),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF90CAF9)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF0D47A1), size: 30),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Paso 1: Completa los datos de la jaula a inspeccionar.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0D47A1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Centro de Cultivo',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _centroCtrl,
                style: const TextStyle(fontSize: 18),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Ej: Centro Melinka / Punta Alta',
                  prefixIcon: Icon(Icons.location_on, size: 26),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Número de Jaula',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _jaulaCtrl,
                style: const TextStyle(fontSize: 18),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Ej: 104',
                  prefixIcon: Icon(Icons.grid_view, size: 26),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Dimensión de la Jaula',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _dimension,
                style: const TextStyle(fontSize: 18, color: Colors.black87),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.straighten, size: 26),
                ),
                items: _dimensiones
                    .map(
                      (dim) => DropdownMenuItem(
                        value: dim,
                        child: Text(
                          '$dim metros',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _dimension = val);
                  }
                },
              ),
              const SizedBox(height: 36),
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _continuar,
                  icon: const Icon(Icons.map, size: 28),
                  label: const Text(
                    'IR AL PLANO DE LA RED',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// PANTALLA 2: PLANO INTERACTIVO DE LA RED LOBERA Y RELINGAS
// ==========================================================
class PlanoRedScreen extends StatefulWidget {
  final String centro;
  final String numeroJaula;
  final String dimension;

  const PlanoRedScreen({
    super.key,
    required this.centro,
    required this.numeroJaula,
    required this.dimension,
  });

  @override
  State<PlanoRedScreen> createState() => _PlanoRedScreenState();
}

class _PlanoRedScreenState extends State<PlanoRedScreen> {
  late CaraRed _caraActual;
  final List<Hallazgo> _hallazgos = [];
  bool _generandoPdf = false;

  bool get _esMapaUnificado30 => widget.dimension == '30x30';

  int get _ladoMetros {
    if (widget.dimension == '30x30') return 30;
    if (widget.dimension == '20x20') return 20;
    return 40;
  }

  @override
  void initState() {
    super.initState();
    _caraActual = _esMapaUnificado30 ? CaraRed.planoUnificado : CaraRed.cara1;
  }

  String _detectarRelingaUnificado30(double nx, double ny) {
    final metrosX = (nx * 30).round().clamp(0, 30);
    final filaTotal = (ny * 18).clamp(0.0, 17.99);

    String zona;
    if (filaTotal < 4.0) {
      final nivel = filaTotal.floor() + 1;
      zona = 'Pared Lateral Sup. (Fila $nivel)';
    } else if (filaTotal < 14.0) {
      final filaFondo = (filaTotal - 4.0).floor() + 1;
      zona = 'Fondo Lobero (Fila $filaFondo)';
    } else {
      final nivel = (filaTotal - 14.0).floor() + 1;
      zona = 'Pared Lateral Inf. (Fila $nivel)';
    }

    // Relingas horizontales principales (líneas negras gruesas)
    if ((filaTotal - 4.0).abs() <= 0.35) {
      zona = 'Relinga Unión Pared Sup. / Fondo';
    } else if ((filaTotal - 14.0).abs() <= 0.35) {
      zona = 'Relinga Unión Fondo / Pared Inf.';
    } else if (filaTotal <= 0.35) {
      zona = 'Cabecero Pared Lateral Sup.';
    } else if (filaTotal >= 17.65) {
      zona = 'Cabecero Pared Lateral Inf.';
    }

    // Relingas verticales (línea amarilla central y relingas cada 5m)
    if ((nx - 0.5).abs() <= 0.025) {
      return '$zona • Relinga Central Amarilla (15 m)';
    }
    const relingas5m = [0, 5, 10, 20, 25, 30];
    for (final m in relingas5m) {
      if ((nx * 30 - m).abs() <= 0.6) {
        return '$zona • Relinga Vertical ($m m)';
      }
    }
    return '$zona (a $metrosX m)';
  }

  String _detectarRelinga(CaraRed cara, double nx, double ny) {
    if (cara == CaraRed.planoUnificado) {
      return _detectarRelingaUnificado30(nx, ny);
    }

    final metrosX =
        (((nx - 0.06) / 0.88).clamp(0.0, 1.0) * _ladoMetros).round();
    if (cara == CaraRed.fondo) {
      final metrosY =
          (((ny - 0.08) / 0.84).clamp(0.0, 1.0) * _ladoMetros).round();
      if (nx < 0.14 || nx > 0.86 || ny < 0.14 || ny > 0.86) {
        return 'Relinga Perimetral de Fondo ($metrosX m, $metrosY m)';
      }
      if ((nx - 0.5).abs() < 0.08 || (ny - 0.5).abs() < 0.08) {
        return 'Relinga Central de Fondo ($metrosX m, $metrosY m)';
      }
      return 'Paño de Fondo ($metrosX m, $metrosY m)';
    }

    String nivel;
    if ((ny - 0.08).abs() <= 0.08) {
      nivel = 'Relinga Superior (Cabecero)';
    } else if ((ny - 0.37).abs() <= 0.08) {
      nivel = 'Relinga Intermedia 1';
    } else if ((ny - 0.66).abs() <= 0.08) {
      nivel = 'Relinga Intermedia 2';
    } else if ((ny - 0.92).abs() <= 0.08) {
      nivel = 'Relinga Inferior (Pie)';
    } else if (ny < 0.37) {
      nivel = 'Paño Superior';
    } else if (ny < 0.66) {
      nivel = 'Paño Medio';
    } else {
      nivel = 'Paño Inferior';
    }

    final relingasVert = [0.06, 0.28, 0.50, 0.72, 0.94];
    final cercaVert = relingasVert.any((rx) => (nx - rx).abs() <= 0.05);
    if (cercaVert && !nivel.startsWith('Relinga')) {
      return 'Relinga Vertical a $metrosX m ($nivel)';
    }
    return '$nivel (a $metrosX m)';
  }

  Future<void> _abrirDialogoNuevoHallazgo(double nx, double ny) async {
    final relinga = _detectarRelinga(_caraActual, nx, ny);
    final resultado = await showModalBottomSheet<Hallazgo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _NuevoHallazgoSheet(
        numeroProximo: _hallazgos.length + 1,
        cara: _caraActual,
        x: nx,
        y: ny,
        relingaDetectada: relinga,
      ),
    );

    if (resultado != null) {
      setState(() {
        _hallazgos.add(resultado);
        _renumerar();
      });
    }
  }

  void _renumerar() {
    for (int i = 0; i < _hallazgos.length; i++) {
      _hallazgos[i].numero = i + 1;
    }
  }

  void _eliminarHallazgo(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar observación?'),
        content: Text(
          'Se borrará el punto #${_hallazgos[index].numero} (${_hallazgos[index].subtipo}).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hallazgos.removeAt(index);
                _renumerar();
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _generarYVerPdf() async {
    setState(() => _generandoPdf = true);
    try {
      final bytes = await _construirPdfBytes(
        centro: widget.centro,
        numeroJaula: widget.numeroJaula,
        dimension: widget.dimension,
        ladoMetros: _ladoMetros,
        hallazgos: _hallazgos,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VistaPdfScreen(
            pdfBytes: bytes,
            nombreArchivo:
                'Informe_Lobera_${widget.centro.replaceAll(' ', '_')}_J${widget.numeroJaula}.pdf',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _generandoPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hallazgosVisibles = _esMapaUnificado30
        ? _hallazgos
        : _hallazgos.where((h) => h.cara == _caraActual).toList();

    final carasTabs = [
      CaraRed.cara1,
      CaraRed.cara2,
      CaraRed.cara3,
      CaraRed.cara4,
      CaraRed.fondo,
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.centro} - Jaula ${widget.numeroJaula}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Dimensión: ${widget.dimension} m',
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Selector de Caras solo para 40x40 y 20x20 (30x30 es un plano único)
          if (!_esMapaUnificado30)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: carasTabs.map((cara) {
                    final activo = cara == _caraActual;
                    final cant = _hallazgos.where((h) => h.cara == cara).length;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        onPressed: () => setState(() => _caraActual = cara),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activo
                              ? const Color(0xFF0D47A1)
                              : const Color(0xFFE8EEF5),
                          foregroundColor:
                              activo ? Colors.white : const Color(0xFF0D47A1),
                          elevation: activo ? 3 : 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          cant > 0
                              ? '${cara.etiquetaCorta} ($cant)'
                              : cara.etiquetaCorta,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          // Instrucción rápida
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF8E1),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(
              _esMapaUnificado30
                  ? 'Toca el punto exacto en el mapa (Pared Lateral o Fondo Lobero) para agregar rotura o resto.'
                  : 'Toca el punto exacto en "${_caraActual.etiquetaCompleta}" para agregar rotura o resto.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5D4037),
              ),
            ),
          ),

          // Contenido principal desplazable: Plano + Lista
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_esMapaUnificado30)
                    _buildMapaUnificado30x30(hallazgosVisibles)
                  else
                    _buildMapaPorCaras(hallazgosVisibles),

                  const SizedBox(height: 12),

                  // Leyenda simple
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _leyendaItem(Colors.red, 'Rotura'),
                   
