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

enum CaraRed { cara1, cara2, cara3, cara4, fondo }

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
    }
  }
}

class Hallazgo {
  int numero;
  final CaraRed cara;
  final double x; // 0.0 a 1.0
  final double y; // 0.0 a 1.0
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
  String _dimension = '40x40';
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
  CaraRed _caraActual = CaraRed.cara1;
  final List<Hallazgo> _hallazgos = [];
  bool _generandoPdf = false;

  int get _ladoMetros {
    if (widget.dimension == '30x30') return 30;
    if (widget.dimension == '20x20') return 20;
    return 40;
  }

  String _detectarRelinga(CaraRed cara, double nx, double ny) {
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
    final hallazgosCara =
        _hallazgos.where((h) => h.cara == _caraActual).toList();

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
          // Selector de Caras con botones grandes
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: CaraRed.values.map((cara) {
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
              'Toca el punto exacto en "${_caraActual.etiquetaCompleta}" para agregar rotura o resto.',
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
                  // Plano interactivo
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final height =
                          _caraActual == CaraRed.fondo ? width * 0.85 : width * 0.72;
                      return GestureDetector(
                        onTapDown: (details) {
                          final nx = (details.localPosition.dx / width)
                              .clamp(0.03, 0.97);
                          final ny = (details.localPosition.dy / height)
                              .clamp(0.03, 0.97);
                          _abrirDialogoNuevoHallazgo(nx, ny);
                        },
                        child: Container(
                          width: width,
                          height: height,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF1565C0),
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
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
                  ),

                  const SizedBox(height: 12),

                  // Leyenda simple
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

                  // Lista de hallazgos registrados
                  Text(
                    'Observaciones registradas (${_hallazgos.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor:
                                esRotura ? Colors.red : Colors.orange.shade800,
                            foregroundColor: Colors.white,
                            child: Text(
                              '${h.numero}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            '${h.subtipo} • ${h.cara.etiquetaCorta}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h.relingaDetectada),
                              if (h.observacion.isNotEmpty)
                                Text(
                                  'Obs: ${h.observacion}',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                              if (h.fotoBytes != null)
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.photo_camera,
                                        size: 16,
                                        color: Color(0xFF0D47A1),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Foto adjunta para PDF',
                                        style: TextStyle(
                                          color: Color(0xFF0D47A1),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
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
                                  child: Image.memory(
                                    h.fotoBytes!,
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 28,
                                ),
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

          // Botón gigante inferior para generar PDF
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
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf, size: 28),
                  label: Text(
                    _generandoPdf
                        ? 'CREANDO INFORME PDF...'
                        : 'GENERAR INFORME PDF',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _leyendaItem(Color color, String texto) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

// ==========================================================
// PINTOR DEL PLANO EN PANTALLA
// ==========================================================
class _PlanoRedPainter extends CustomPainter {
  final CaraRed cara;
  final int ladoMetros;
  final List<Hallazgo> hallazgos;

  _PlanoRedPainter({
    required this.cara,
    required this.ladoMetros,
    required this.hallazgos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fondo de malla suave
    final mallaPaint = Paint()
      ..color = const Color(0xFFE3ECF5)
      ..strokeWidth = 1;

    const pasosMalla = 16;
    for (int i = 1; i < pasosMalla; i++) {
      final dx = w * (i / pasosMalla);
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
      // Relinga perimetral de fondo
      final rect = Rect.fromLTRB(w * 0.08, h * 0.08, w * 0.92, h * 0.92);
      canvas.drawRect(rect, relingaPrincipal..style = PaintingStyle.stroke);

      // Relingas de refuerzo en cruz
      for (final f in [0.29, 0.50, 0.71]) {
        final p = f == 0.50 ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(w * f, h * 0.08), Offset(w * f, h * 0.92), p);
        canvas.drawLine(Offset(w * 0.08, h * f), Offset(w * 0.92, h * f), p);
      }

      _dibujarTexto(canvas, 'FONDO (${ladoMetros}x$ladoMetros m)',
          Offset(w * 0.5, h * 0.025), true);
    } else {
      // Relingas verticales (0m, 1/4, 1/2, 3/4, ladoMetros)
      final xs = [0.06, 0.28, 0.50, 0.72, 0.94];
      for (int i = 0; i < xs.length; i++) {
        final x = w * xs[i];
        final p =
            (i == 0 || i == xs.length - 1) ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(x, h * 0.08), Offset(x, h * 0.92), p);
        final m = ((ladoMetros / 4) * i).round();
        _dibujarTexto(canvas, '${m}m', Offset(x, h * 0.945), false);
      }

      // Relingas horizontales
      final ys = [0.08, 0.37, 0.66, 0.92];
      final nombres = ['Cabecero', 'Relinga 1', 'Relinga 2', 'Pie / Fondo'];
      for (int j = 0; j < ys.length; j++) {
        final y = h * ys[j];
        final p =
            (j == 0 || j == ys.length - 1) ? relingaPrincipal : relingaSecundaria;
        canvas.drawLine(Offset(w * 0.06, y), Offset(w * 0.94, y), p);
        _dibujarTexto(
          canvas,
          nombres[j],
          Offset(w * 0.5, y - 14),
          j == 0 || j == ys.length - 1,
        );
      }
    }

    // Dibujar marcadores de hallazgos
    for (final item in hallazgos) {
      final cx = item.x * w;
      final cy = item.y * h;
      final color = item.tipo == TipoHallazgo.rotura
          ? Colors.red.shade700
          : Colors.orange.shade800;

      // Halo blanco
      canvas.drawCircle(
        Offset(cx, cy),
        16,
        Paint()..color = Colors.white,
      );
      // Círculo principal
      canvas.drawCircle(
        Offset(cx, cy),
        13.5,
        Paint()..color = color,
      );

      // Número
      final tp = TextPainter(
        text: TextSpan(
          text: '${item.numero}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));

      // Indicador si tiene foto
      if (item.fotoBytes != null) {
        canvas.drawCircle(
          Offset(cx + 12, cy - 12),
          6,
          Paint()..color = const Color(0xFF0D47A1),
        );
      }
    }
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

// ==========================================================
// VENTANA PARA AGREGAR EVENTO + FOTO
// ==========================================================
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
      final picked = await _picker.pickImage(
        source: origen,
        imageQuality: 70,
        maxWidth: 1280,
      );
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
    final subtipo =
        _tipo == TipoHallazgo.rotura ? 'Rotura' : _subtipoResto;
    Navigator.pop(
      context,
      Hallazgo(
        numero: widget.numeroProximo,
        cara: widget.cara,
        x: widget.x,
        y: widget.y,
        relingaDetectada: widget.relingaDetectada,
        tipo: _tipo,
        subtipo: subtipo,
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
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Nuevo Hallazgo #${widget.numeroProximo}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.cara.etiquetaCorta} • ${widget.relingaDetectada}',
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF0D47A1),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // Botones grandes de tipo
            const Text(
              '¿Qué encontraste?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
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
                    onTap: () =>
                        setState(() => _tipo = TipoHallazgo.restoNaufrago),
                  ),
                ),
              ],
            ),

            if (_tipo == TipoHallazgo.restoNaufrago) ...[
              const SizedBox(height: 14),
              const Text(
                'Tipo de resto náufrago:',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Tacho', 'Baranda', 'Cabo / Cuerda', 'Otro resto']
                    .map((op) {
                  final sel = _subtipoResto == op;
                  return ChoiceChip(
                    label: Text(
                      op,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.black87,
                      ),
                    ),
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
            const Text(
              'Foto de respaldo (opcional, saldrá en el PDF con enlace)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _seleccionarFoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt, size: 24),
                    label: const Text(
                      'Tomar Foto',
                      style: TextStyle(fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _seleccionarFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library, size: 24),
                    label: const Text(
                      'Galería',
                      style: TextStyle(fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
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
                    child: Image.memory(
                      _fotoBytes!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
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
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(fontSize: 16),
                    ),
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
                      label: const Text(
                        'GUARDAR PUNTO',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
          border: Border.all(
            color: activo ? color : Colors.grey.shade400,
            width: 2,
          ),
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

// ==========================================================
// GENERADOR DE INFORME PDF CON PLANO E HIPERVÍNCULOS A FOTOS
// ==========================================================
Future<Uint8List> _construirPdfBytes({
  required String centro,
  required String numeroJaula,
  required String dimension,
  required int ladoMetros,
  required List<Hallazgo> hallazgos,
}) async {
  final pdf = pw.Document();
  final ahora = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final fechaTexto =
      '${two(ahora.day)}/${two(ahora.month)}/${ahora.year} ${two(ahora.hour)}:${two(ahora.minute)}';

  final conFotos = hallazgos.where((h) => h.fotoBytes != null).toList();

  // Página Principal: Encabezado + Planos + Tabla
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      footer: (ctx) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
        ),
      ),
      build: (ctx) => [
        // Ancla para volver desde el Anexo Fotográfico
        pw.Anchor(
          name: 'resumen',
          child: pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue900,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'INFORME DE INSPECCION - RED LOBERA',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Centro: $centro',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                      ),
                    ),
                    pw.Text(
                      'Jaula N°: $numeroJaula',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                      ),
                    ),
                    pw.Text(
                      'Dimension: $dimension m',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 3),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Fecha: $fechaTexto',
                      style: const pw.TextStyle(
                        color: PdfColors.grey200,
                        fontSize: 10,
                      ),
                    ),
                    pw.Text(
                      'Total hallazgos: ${hallazgos.length}',
                      style: const pw.TextStyle(
                        color: PdfColors.grey200,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        pw.SizedBox(height: 14),
        pw.Text(
          '1. Plano de Red Lobera y Relingas',
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),

        // Fila 1 de planos: Cara 1, Cara 2, Cara 3
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _tarjetaPlanoPdf(CaraRed.cara1, hallazgos, 165, 115),
            _tarjetaPlanoPdf(CaraRed.cara2, hallazgos, 165, 115),
            _tarjetaPlanoPdf(CaraRed.cara3, hallazgos, 165, 115),
          ],
        ),
        pw.SizedBox(height: 8),
        // Fila 2 de planos: Cara 4, Fondo y Leyenda
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _tarjetaPlanoPdf(CaraRed.cara4, hallazgos, 165, 115),
            _tarjetaPlanoPdf(CaraRed.fondo, hallazgos, 165, 115),
            pw.Container(
              width: 165,
              height: 130,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Simbologia',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  _leyendaPdf(PdfColors.red700, 'Rotura'),
                  pw.SizedBox(height: 4),
                  _leyendaPdf(PdfColors.orange800, 'Resto naufrago'),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Nota: Haz clic en "Ver Foto" en la tabla o en el numero del plano para ir a la fotografia.',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        pw.SizedBox(height: 14),
        pw.Text(
          '2. Detalle de Hallazgos',
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),

        if (hallazgos.isEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Text(
              'Sin roturas ni restos naufragos registrados en la inspeccion.',
              style: const pw.TextStyle(fontSize: 10),
            ),
          )
        else
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.7),
            columnWidths: {
              0: const pw.FixedColumnWidth(26),
              1: const pw.FlexColumnWidth(2.4),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(2.3),
              4: const pw.FixedColumnWidth(72),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _celdaHeader('N°'),
                  _celdaHeader('Cara / Relinga'),
                  _celdaHeader('Tipo'),
                  _celdaHeader('Observacion'),
                  _celdaHeader('Foto'),
                ],
              ),
              ...hallazgos.map((h) {
                return pw.TableRow(
                  children: [
                    _celdaTexto('${h.numero}', centrada: true),
                    _celdaTexto('${h.cara.etiquetaCorta} - ${h.relingaDetectada}'),
                    _celdaTexto(h.subtipo),
                    _celdaTexto(
                      h.observacion.isEmpty ? '-' : h.observacion,
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: h.fotoBytes != null
                          ? pw.Link(
                              destination: 'foto_${h.numero}',
                              child: pw.Text(
                                'Ver Foto #${h.numero}',
                                style: const pw.TextStyle(
                                  color: PdfColors.blue700,
                                  decoration: pw.TextDecoration.underline,
                                  fontSize: 9,
                                ),
                              ),
                            )
                          : pw.Text(
                              'Sin foto',
                              style: const pw.TextStyle(
                                color: PdfColors.grey600,
                                fontSize: 9,
                              ),
                            ),
                    ),
                  ],
                );
              }),
            ],
          ),
      ],
    ),
  );

  // Páginas siguientes: Anexo Fotográfico con anclas
  if (conFotos.isNotEmpty) {
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (ctx) => [
          pw.Text(
            '3. Anexo Fotografico',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          ...conFotos.map((h) {
            final img = pw.MemoryImage(h.fotoBytes!);
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 16),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Anchor(
                    name: 'foto_${h.numero}',
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            'Foto #${h.numero} - ${h.subtipo} (${h.cara.etiquetaCorta})',
                            style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        pw.Link(
                          destination: 'resumen',
                          child: pw.Text(
                            'Volver al resumen',
                            style: const pw.TextStyle(
                              color: PdfColors.blue700,
                              decoration: pw.TextDecoration.underline,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Ubicacion: ${h.relingaDetectada}${h.observacion.isNotEmpty ? ' | Obs: ${h.observacion}' : ''}',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Center(
                    child: pw.Image(
                      img,
                      height: 210,
                      fit: pw.BoxFit.contain,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  return pdf.save();
}

pw.Widget _tarjetaPlanoPdf(
  CaraRed cara,
  List<Hallazgo> todos,
  double w,
  double h,
) {
  final lista = todos.where((e) => e.cara == cara).toList();
  return pw.Column(
    children: [
      pw.Text(
        cara.etiquetaCorta,
        style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 2),
      pw.Container(
        width: w,
        height: h,
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.blue800, width: 1),
        ),
        child: pw.Stack(
          children: [
            pw.CustomPaint(
              size: PdfPoint(w, h),
              painter: (PdfGraphics canvas, PdfPoint size) {
                // Malla suave
                canvas
                  ..setStrokeColor(PdfColors.grey300)
                  ..setLineWidth(0.4);
                for (int i = 1; i < 10; i++) {
                  final dx = size.x * (i / 10);
                  canvas
                    ..moveTo(dx, 0)
                    ..lineTo(dx, size.y)
                    ..strokePath();
                }
                for (int j = 1; j < 8; j++) {
                  final dy = size.y * (j / 8);
                  canvas
                    ..moveTo(0, dy)
                    ..lineTo(size.x, dy)
                    ..strokePath();
                }

                // Relingas
                canvas
                  ..setStrokeColor(PdfColors.blue800)
                  ..setLineWidth(1.1);
                if (cara == CaraRed.fondo) {
                  canvas
                    ..drawRect(
                      size.x * 0.08,
                      size.y * 0.08,
                      size.x * 0.84,
                      size.y * 0.84,
                    )
                    ..strokePath();
                  for (final f in [0.29, 0.50, 0.71]) {
                    canvas
                      ..moveTo(size.x * f, size.y * 0.08)
                      ..lineTo(size.x * f, size.y * 0.92)
                      ..strokePath()
                      ..moveTo(size.x * 0.08, size.y * f)
                      ..lineTo(size.x * 0.92, size.y * f)
                      ..strokePath();
                  }
                } else {
                  for (final rx in [0.06, 0.28, 0.50, 0.72, 0.94]) {
                    canvas
                      ..moveTo(size.x * rx, size.y * 0.08)
                      ..lineTo(size.x * rx, size.y * 0.92)
                      ..strokePath();
                  }
                  for (final ry in [0.08, 0.37, 0.66, 0.92]) {
                    final py = size.y * (1.0 - ry);
                    canvas
                      ..moveTo(size.x * 0.06, py)
                      ..lineTo(size.x * 0.94, py)
                      ..strokePath();
                  }
                }
              },
            ),
            // Puntos numerados (con hipervínculo si tienen foto)
            ...lista.map((item) {
              final badge = pw.Container(
                width: 14,
                height: 14,
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(
                  color: item.tipo == TipoHallazgo.rotura
                      ? PdfColors.red700
                      : PdfColors.orange800,
                  shape: pw.BoxShape.circle,
                  border: pw.Border.all(color: PdfColors.white, width: 0.8),
                ),
                child: pw.Text(
                  '${item.numero}',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              );
              return pw.Positioned(
                left: (item.x * w - 7).clamp(0.0, w - 14),
                top: (item.y * h - 7).clamp(0.0, h - 14),
                child: item.fotoBytes != null
                    ? pw.Link(destination: 'foto_${item.numero}', child: badge)
                    : badge,
              );
            }),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _leyendaPdf(PdfColor color, String texto) {
  return pw.Row(
    children: [
      pw.Container(
        width: 9,
        height: 9,
        decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
      ),
      pw.SizedBox(width: 5),
      pw.Text(texto, style: const pw.TextStyle(fontSize: 9)),
    ],
  );
}

pw.Widget _celdaHeader(String texto) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      texto,
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
    ),
  );
}

pw.Widget _celdaTexto(String texto, {bool centrada = false}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      texto,
      textAlign: centrada ? pw.TextAlign.center : pw.TextAlign.left,
      style: const pw.TextStyle(fontSize: 9),
    ),
  );
}

// ==========================================================
// PANTALLA 3: VISTA PREVIA Y COMPARTIR PDF
// ==========================================================
class VistaPdfScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String nombreArchivo;

  const VistaPdfScreen({
    super.key,
    required this.pdfBytes,
    required this.nombreArchivo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Informe PDF Generado'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: PdfPreview(
              build: (format) async => pdfBytes,
              pdfFileName: nombreArchivo,
              canChangePageFormat: false,
              canChangeOrientation: false,
              allowPrinting: true,
              allowSharing: true,
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => Printing.sharePdf(
                    bytes: pdfBytes,
                    filename: nombreArchivo,
                  ),
                  icon: const Icon(Icons.share, size: 26),
                  label: const Text(
                    'COMPARTIR POR WHATSAPP / CORREO',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
