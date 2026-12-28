import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'modelos.dart';
import 'pdf_informe.dart';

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
          content: Text('Por favor ingresa el Centro y el N° de Jaula antes de continuar.',
              style: TextStyle(fontSize: 16)),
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
        title: const Text('Inspección Red Lobera',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
                            fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0D47A1)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Centro de Cultivo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
              const Text('Número de Jaula',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
              const Text('Dimensión de la Jaula',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _dimension,
                style: const TextStyle(fontSize: 18, color: Colors.black87),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.straighten, size: 26)),
                items: _dimensiones
                    .map((dim) => DropdownMenuItem(
                          value: dim,
                          child: Text('$dim metros',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _dimension = val);
                },
              ),
              const SizedBox(height: 36),
              SizedBox(
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _continuar,
                  icon: const Icon(Icons.map, size: 28),
                  label: const Text('IR AL PLANO DE LA RED',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
      zona = 'Pared Lateral Sup. (Fila ${filaTotal.floor() + 1})';
    } else if (filaTotal < 14.0) {
      zona = 'Fondo Lobero (Fila ${(filaTotal - 4.0).floor() + 1})';
    } else {
      zona = 'Pared Lateral Inf. (Fila ${(filaTotal - 14.0).floor() + 1})';
    }

    if ((filaTotal - 4.0).abs() <= 0.35) {
      zona = 'Relinga Unión Pared Sup. / Fondo';
    } else if ((filaTotal - 14.0).abs() <= 0.35) {
      zona = 'Relinga Unión Fondo / Pared Inf.';
    } else if (filaTotal <= 0.35) {
      zona = 'Cabecero Pared Lateral Sup.';
    } else if (filaTotal >= 17.65) {
      zona = 'Cabecero Pared Lateral Inf.';
    }

    if ((nx - 0.5).abs() <= 0.025) {
      return '$zona • Relinga Central Amarilla (15 m)';
    }
    for (final m in [0, 5, 10, 20, 25, 30]) {
      if ((nx * 30 - m).abs() <= 0.6) {
        return '$zona • Relinga Vertical ($m m)';
      }
    }
    return '$zona (a $metrosX m)';
  }

  String _detectarRelinga(CaraRed cara, double nx, double ny) {
    if (cara == CaraRed.planoUnificado) return _detectarRelingaUnificado30(nx, ny);

    final metrosX = (((nx - 0.06) / 0.88).clamp(0.0, 1.0) * _ladoMetros).round();
    if (cara == CaraRed.fondo) {
      final metrosY = (((ny - 0.08) / 0.84).clamp(0.0, 1.0) * _ladoMetros).round();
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

    final cercaVert = [0.06, 0.28, 0.50, 0.72, 0.94].any((rx) => (nx - rx).abs() <= 0.05);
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
        content: Text('Se borrará el punto #${_hallazgos[index].numero} (${_hallazgos[index].subtipo}).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hallazgos.removeAt(index);
                _renumerar();
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _generarYVerPdf() async {
    setState(() => _generandoPdf = true);
    try {
      final bytes = await construirPdfBytes(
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
            nombreArchivo: 'Informe_Lobera_${widget.centro.replaceAll(' ', '_')}_J${widget.numeroJaula}.pdf',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al crear PDF: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _generandoPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hallazgosVisibles =
        _esMapaUnificado30 ? _hallazgos : _hallazgos.where((h) => h.cara == _caraActual).toList();
    final carasTabs = [CaraRed.cara1, CaraRed.cara2, CaraRed.cara3, CaraRed.cara4, CaraRed.fondo];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.centro} - Jaula ${widget.numeroJaula}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('Dimensión: ${widget.dimension} m',
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
          ],
        ),
      ),
      body: Column(
        children: [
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
                          backgroundColor: activo ? const Color(0xFF0D47A1) : const Color(0xFFE8EEF5),
                          foregroundColor: activo ? Colors.white : const Color(0xFF0D47A1),
                          elevation: activo ? 3 : 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          cant > 0 ? '${cara.etiquetaCorta} ($cant)' : cara.etiquetaCorta,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF8E1),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(
              _esMapaUnificado30
                  ? 'Toca el punto exacto en el mapa (Pared Lateral o Fondo Lobero) para agregar rotura o resto.'
                  : 'Toca el punto exacto en "${_caraActual.etiquetaCompleta}" para agregar rotura o resto.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF5D4037)),
            ),
          ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _leyendaItem(Colors.red, 'Rotura'),
                      const SizedBox(width: 18),
                      _leyendaItem(Colors.orange.shade800, 'Resto Náufrago'),
                      const SizedBox(width: 18),
                      const Icon(Icons.camera_alt, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      const Text('Con foto', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Observaciones registradas (${_hallazgos.length})',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_hallazgos.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text(
                        'Aún no has marcado hallazgos.\nToca sobre el plano de la red arriba para agregar el primero.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),
                    )
                  else
                    ...List.generate(_hallazgos.length, (i) {
                      final h = _hallazgos[i];
                      final esRotura = h.tipo == TipoHallazgo.rotura;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: esRotura ? Colors.red : Colors.orange.shade800,
                            foregroundColor: Colors.white,
                            child: Text('${h.numero}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          title: Text(
                            _esMapaUnificado30 ? h.subtipo : '${h.subtipo} • ${h.cara.etiquetaCorta}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h.relingaDetectada),
                              if (h.observacion.isNotEmpty)
                                Text('Obs: ${h.observacion}', style: const TextStyle(color: Colors.black87)),
                              if (h.fotoBytes != null)
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Icon(Icons.photo_camera, size: 16, color: Color(0xFF0D47A1)),
                                      SizedBox(width: 4),
                                      Text('Foto adjunta para PDF',
                                          style: TextStyle(
                                              color: Color(0xFF0D47A1), fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (h.fotoBytes != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.memory(h.fotoBytes!, width: 44, height: 44, fit: BoxFit.cover),
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 28),
                                onPressed: () => _eliminarHallazgo(i),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _generandoPdf ? null : _generarYVerPdf,
                  icon: _generandoPdf
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Icon(Icons.picture_as_pdf, size: 28),
                  label: Text(
                    _generandoPdf ? 'CREANDO INFORME PDF...' : 'GENERAR INFORME PDF',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapaUnificado30x30(List<Hallazgo> hallazgos) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1565C0), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalW = constraints.maxWidth;
          final labelW = (totalW * 0.21).clamp(62.0, 82.0);
          final gridW = totalW - labelW;
          final gridH = (gridW * 0.72).clamp(210.0, 340.0);
          final topH = gridH * (4 / 18);
          final midH = gridH * (10 / 18);
          final botH = gridH * (4 / 18);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelW,
                height: gridH,
                child: Column(
                  children: [
                    SizedBox(height: topH, child: Center(child: _badgeParedLateral())),
                    SizedBox(
                      height: midH,
                      child: Row(
                        children: [
                          Expanded(child: Center(child: _badgeFondoLobero())),
                          CustomPaint(size: Size(8, midH - 6), painter: _LlaveFondoPainter()),
                          const SizedBox(width: 2),
                        ],
                      ),
                    ),
                    SizedBox(height: botH, child: Center(child: _badgeParedLateral())),
                  ],
                ),
              ),
              GestureDetector(
                onTapDown: (details) {
                  final nx = (details.localPosition.dx / gridW).clamp(0.01, 0.99);
                  final ny = (details.localPosition.dy / gridH).clamp(0.01, 0.99);
                  _abrirDialogoNuevoHallazgo(nx, ny);
                },
                child: CustomPaint(
                  size: Size(gridW, gridH),
                  painter: _MapaUnificado30Painter(hallazgos: hallazgos),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _badgeParedLateral() => Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(color: const Color(0xFF0E6F6E), borderRadius: BorderRadius.circular(5)),
        child: const Text(
          'PARED\n(LATERAL)',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, height: 1.15),
        ),
      );

  Widget _badgeFondoLobero() => Container(
        margin: const EdgeInsets.only(right: 3),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFC99A18), width: 1.2),
        ),
        child: const Text(
          'FONDO\nLOBERO',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF8C6400), fontSize: 9, fontWeight: FontWeight.bold, height: 1.15),
        ),
      );

  Widget _buildMapaPorCaras(List<Hallazgo> hallazgosCara) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = _caraActual == CaraRed.fondo ? width * 0.85 : width * 0.72;
        return GestureDetector(
          onTapDown: (details) {
            final nx = (details.localPosition.dx / width).clamp(0.03, 0.97);
            final ny = (details.localPosition.dy / height).clamp(0.03, 0.97);
            _abrirDialogoNuevoHallazgo(nx, ny);
          },
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1565C0), width: 2),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CustomPaint(
                size: Size(width, height),
                painter: _PlanoRedPainter(
                  cara: _caraActual,
                  ladoMetros: _ladoMetros,
                  hallazgos: hallazgosCara,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _leyendaItem(Color color, String texto) => Row(
        children: [
          Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(texto, style: const TextStyle(fontSize: 13)),
        ],
      );
}

class _LlaveFondoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFC99A18)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width * 0.45, 0)
      ..lineTo(size.width * 0.45, size.height * 0.48)
      ..lineTo(0, size.height * 0.5)
      ..lineTo(size.width * 0.45, size.height * 0.52)
      ..lineTo(size.width * 0.45, size.height)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapaUnificado30Painter extends CustomPainter {
  final List<Hallazgo> hallazgos;
  _MapaUnificado30Painter({required this.hallazgos});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const totalCols = 30;
    const totalRows = 18;
    final yFondoTop = h * (4 / totalRows);
    final yFondoBot = h * (14 / totalRows);

    canvas.drawRect(Rect.fromLTRB(0, 0, w, yFondoTop), Paint()..color = const Color(0xFFDDF3EC));
    canvas.drawRect(Rect.fromLTRB(0, yFondoTop, w, yFondoBot), Paint()..color = const Color(0xFFFDE8A6));
    canvas.drawRect(Rect.fromLTRB(0, yFondoBot, w, h), Paint()..color = const Color(0xFFDDF3EC));

    final gridFino = Paint()
      ..color = const Color(0xFF4B5563)
      ..strokeWidth = 0.7;

    for (int c = 1; c < totalCols; c++) {
      if (c % 5 == 0) continue;
      final x = w * (c / totalCols);
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridFino);
    }
    for (int r = 1; r < totalRows; r++) {
      if (r == 4 || r == 14) continue;
      final y = h * (r / totalRows);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridFino);
    }

    final relingaNegra = Paint()
      ..color = const Color(0xFF111827)
      ..strokeWidth = 2.0;

    for (int c = 0; c <= totalCols; c += 5) {
      if (c == 15) continue;
      final x = w * (c / totalCols);
      canvas.drawLine(Offset(x, 0), Offset(x, h), relingaNegra);
    }
    canvas.drawLine(const Offset(0, 0), Offset(w, 0), relingaNegra);
    canvas.drawLine(Offset(0, yFondoTop), Offset(w, yFondoTop), relingaNegra);
    canvas.drawLine(Offset(0, yFondoBot), Offset(w, yFondoBot), relingaNegra);
    canvas.drawLine(Offset(0, h), Offset(w, h), relingaNegra);

    final rectCentro = Rect.fromCenter(
      center: Offset(w * 0.5, h / 2),
      width: (w * 0.016).clamp(4.0, 7.0),
      height: h,
    );
    canvas.drawRect(rectCentro, Paint()..color = const Color(0xFFFACC15));
    canvas.drawRect(
      rectCentro,
      Paint()
        ..color = const Color(0xFF854D0E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    _dibujarMarcadores(canvas, size, hallazgos);
  }

  @override
  bool shouldRepaint(covariant _MapaUnificado30Painter oldDelegate) => true;
}

class _PlanoRedPainter extends CustomPainter {
  final CaraRed cara;
  final int ladoMetros;
  final List<Hallazgo> hallazgos;

  _PlanoRedPainter({required this.cara, required this.ladoMetros, required this.hallazgos});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mallaPaint = Paint()
      ..color = const Color(0xFFE3ECF5)
      ..strokeWidth = 1;

    for (int i = 1; i < 16; i++) {
      final dx = w * (i / 16);
      canvas.drawLine(Offset(dx, h * 0.08), Offset(dx, h * 0.92), mallaPaint);
    }
    for (int j = 1; j < 12; j++) {
      final dy = h * (j / 12);
      canvas.drawLine(Offset(w * 0.06, dy), Offset(w * 0.94, dy), mallaPaint);
    }

    final relingaPrincipal = Paint()
      ..color = const Color(0xFF0D47A1)
      ..strokeWidth = 3.2;
    final relingaSecundaria = Paint()
      ..color = const Color(0xFF1976D2)
      ..strokeWidth = 2.0;

    if (cara == CaraRed.fondo) {
      canvas.drawRect(
          Rect.fromLTRB(w * 0.08, h * 0.08, w * 0.92, h * 0.92),
          relingaPrincipal..style = PaintingStyle.stroke);
      for (final f in [0.29, 0.50, 0.71]) {
        final p = f == 0.50 ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(w * f, h * 0.08), Offset(w * f, h * 0.92), p);
        canvas.drawLine(Offset(w * 0.08, h * f), Offset(w * 0.92, h * f), p);
      }
      _dibujarTexto(canvas, 'FONDO (${ladoMetros}x$ladoMetros m)', Offset(w * 0.5, h * 0.025), true);
    } else {
      final xs = [0.06, 0.28, 0.50, 0.72, 0.94];
      for (int i = 0; i < xs.length; i++) {
        final x = w * xs[i];
        final p = (i == 0 || i == xs.length - 1) ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(x, h * 0.08), Offset(x, h * 0.92), p);
        _dibujarTexto(canvas, '${((ladoMetros / 4) * i).round()}m', Offset(x, h * 0.945), false);
      }
      final ys = [0.08, 0.37, 0.66, 0.92];
      final nombres = ['Cabecero', 'Relinga 1', 'Relinga 2', 'Pie / Fondo'];
      for (int j = 0; j < ys.length; j++) {
        final y = h * ys[j];
        final p = (j == 0 || j == ys.length - 1) ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(w * 0.06, y), Offset(w * 0.94, y), p);
        _dibujarTexto(canvas, nombres[j], Offset(w * 0.5, y - 14), j == 0 || j == ys.length - 1);
      }
    }

    _dibujarMarcadores(canvas, size, hallazgos);
  }

  void _dibujarTexto(Canvas canvas, String texto, Offset center, bool bold) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          color: const Color(0xFF0D47A1),
          fontSize: 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant _PlanoRedPainter oldDelegate) => true;
}

void _dibujarMarcadores(Canvas canvas, Size size, List<Hallazgo> hallazgos) {
  for (final item in hallazgos) {
    final cx = item.x * size.width;
    final cy = item.y * size.height;
    final color = item.tipo == TipoHallazgo.rotura ? Colors.red.shade700 : Colors.orange.shade800;

    canvas.drawCircle(Offset(cx, cy), 15, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(cx, cy), 12.5, Paint()..color = color);

    final tp = TextPainter(
      text: TextSpan(
        text: '${item.numero}',
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));

    if (item.fotoBytes != null) {
      canvas.drawCircle(Offset(cx + 11, cy - 11), 5.5, Paint()..color = const Color(0xFF0D47A1));
    }
  }
}

class _NuevoHallazgoSheet extends StatefulWidget {
  final int numeroProximo;
  final CaraRed cara;
  final double x;
  final double y;
  final String relingaDetectada;

  const _NuevoHallazgoSheet({
    required this.numeroProximo,
    required this.cara,
    required this.x,
    required this.y,
    required this.relingaDetectada,
  });

  @override
  State<_NuevoHallazgoSheet> createState() => _NuevoHallazgoSheetState();
}

class _NuevoHallazgoSheetState extends State<_NuevoHallazgoSheet> {
  TipoHallazgo _tipo = TipoHallazgo.rotura;
  String _subtipoResto = 'Tacho';
  final _obsCtrl = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _fotoBytes;

  @override
  void dispose() {
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto(ImageSource origen) async {
    try {
      final picked = await _picker.pickImage(source: origen, imageQuality: 70, maxWidth: 1280);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() => _fotoBytes = bytes);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cargar la foto: $e')),
      );
    }
  }

  void _guardar() {
    Navigator.pop(
      context,
      Hallazgo(
        numero: widget.numeroProximo,
        cara: widget.cara,
        x: widget.x,
        y: widget.y,
        relingaDetectada: widget.relingaDetectada,
        tipo: _tipo,
        subtipo: _tipo == TipoHallazgo.rotura ? 'Rotura' : _subtipoResto,
        observacion: _obsCtrl.text.trim(),
        fotoBytes: _fotoBytes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 16, 18, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
            Text('Nuevo Hallazgo #${widget.numeroProximo}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.relingaDetectada,
                style: const TextStyle(fontSize: 15, color: Color(0xFF0D47A1), fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            const Text('¿Qué encontraste?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _botonTipo(
                    activo: _tipo == TipoHallazgo.rotura,
                    color: Colors.red.shade700,
                    icono: Icons.warning_amber_rounded,
                    titulo: 'ROTURA',
                    onTap: () => setState(() => _tipo = TipoHallazgo.rotura),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _botonTipo(
                    activo: _tipo == TipoHallazgo.restoNaufrago,
                    color: Colors.orange.shade800,
                    icono: Icons.anchor,
                    titulo: 'RESTO NÁUFRAGO',
                    onTap: () => setState(() => _tipo = TipoHallazgo.restoNaufrago),
                  ),
                ),
              ],
            ),
            if (_tipo == TipoHallazgo.restoNaufrago) ...[
              const SizedBox(height: 14),
              const Text('Tipo de resto náufrago:',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Tacho', 'Baranda', 'Cabo / Cuerda', 'Otro resto'].map((op) {
                  final sel = _subtipoResto == op;
                  return ChoiceChip(
                    label: Text(op,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: sel ? Colors.white : Colors.black87)),
                    selected: sel,
                    selectedColor: Colors.orange.shade800,
                    onSelected: (_) => setState(() => _subtipoResto = op),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _obsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Observación breve (opcional)',
                hintText: 'Ej: Rotura de 40 cm / Tacho atrapado en relinga',
              ),
            ),
            const SizedBox(height: 16),
            const Text('Foto de respaldo (opcional, saldrá en el PDF con enlace)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _seleccionarFoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt, size: 24),
                    label: const Text('Tomar Foto', style: TextStyle(fontSize: 15)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _seleccionarFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library, size: 24),
                    label: const Text('Galería', style: TextStyle(fontSize: 15)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ),
              ],
            ),
            if (_fotoBytes != null) ...[
              const SizedBox(height: 10),
              Stack(
                alignment: Alignment.topRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(_fotoBytes!, height: 150, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: CircleAvatar(
                      backgroundColor: Colors.black87,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => setState(() => _fotoBytes = null),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _guardar,
                      icon: const Icon(Icons.check_circle),
                      label: const Text('GUARDAR PUNTO',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonTipo({
    required bool activo,
    required Color color,
    required IconData icono,
    required String titulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: activo ? color : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: activo ? color : Colors.grey.shade400, width: 2),
        ),
        child: Column(
          children: [
            Icon(icono, color: activo ? Colors.white : color, size: 30),
            const SizedBox(height: 6),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: activo ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
