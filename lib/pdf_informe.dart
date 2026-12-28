import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'modelos.dart';

Future<Uint8List> construirPdfBytes({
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
  final esUnificado30 = dimension == '30x30';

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
                    pw.Text('Centro: $centro',
                        style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
                    pw.Text('Jaula N°: $numeroJaula',
                        style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
                    pw.Text('Dimension: $dimension m',
                        style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
                  ],
                ),
                pw.SizedBox(height: 3),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Fecha: $fechaTexto',
                        style: const pw.TextStyle(color: PdfColors.grey200, fontSize: 10)),
                    pw.Text('Total hallazgos: ${hallazgos.length}',
                        style: const pw.TextStyle(color: PdfColors.grey200, fontSize: 10)),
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
        pw.SizedBox(height: 8),
        if (esUnificado30) ...[
          _planoUnificado30Pdf(hallazgos),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              _leyendaPdf(PdfColors.red700, 'Rotura'),
              pw.SizedBox(width: 16),
              _leyendaPdf(PdfColors.orange800, 'Resto naufrago'),
              pw.SizedBox(width: 16),
              pw.Text(
                'Clic en "Ver Foto" o en el numero del plano para abrir la fotografia.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
              ),
            ],
          ),
        ] else ...[
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _tarjetaPlanoPdf(CaraRed.cara1, hallazgos, 165, 115),
              _tarjetaPlanoPdf(CaraRed.cara2, hallazgos, 165, 115),
              _tarjetaPlanoPdf(CaraRed.cara3, hallazgos, 165, 115),
            ],
          ),
          pw.SizedBox(height: 8),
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
                    pw.Text('Simbologia',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    pw.SizedBox(height: 6),
                    _leyendaPdf(PdfColors.red700, 'Rotura'),
                    pw.SizedBox(height: 4),
                    _leyendaPdf(PdfColors.orange800, 'Resto naufrago'),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Nota: Haz clic en "Ver Foto" en la tabla o en el numero del plano para ir a la fotografia.',
                      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        pw.SizedBox(height: 14),
        pw.Text(
          '2. Detalle de Hallazgos',
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        if (hallazgos.isEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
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
                  _celdaHeader(esUnificado30 ? 'Ubicacion / Relinga' : 'Cara / Relinga'),
                  _celdaHeader('Tipo'),
                  _celdaHeader('Observacion'),
                  _celdaHeader('Foto'),
                ],
              ),
              ...hallazgos.map((h) {
                return pw.TableRow(
                  children: [
                    _celdaTexto('${h.numero}', centrada: true),
                    _celdaTexto(esUnificado30
                        ? h.relingaDetectada
                        : '${h.cara.etiquetaCorta} - ${h.relingaDetectada}'),
                    _celdaTexto(h.subtipo),
                    _celdaTexto(h.observacion.isEmpty ? '-' : h.observacion),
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
                          : pw.Text('Sin foto',
                              style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 9)),
                    ),
                  ],
                );
              }),
            ],
          ),
      ],
    ),
  );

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
          pw.Text('3. Anexo Fotografico',
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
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
                            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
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
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Center(child: pw.Image(img, height: 210, fit: pw.BoxFit.contain)),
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

pw.Widget _planoUnificado30Pdf(List<Hallazgo> hallazgos) {
  const double labelW = 68;
  const double gridW = 472;
  const double gridH = 264;
  final double topH = gridH * (4 / 18);
  final double midH = gridH * (10 / 18);
  final double botH = gridH * (4 / 18);

  pw.Widget badgePared() => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: pw.BoxDecoration(
          color: const PdfColor.fromInt(0xFF0E6F6E),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Text(
          'PARED\n(LATERAL)',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(color: PdfColors.white, fontSize: 7.5, fontWeight: pw.FontWeight.bold),
        ),
      );

  pw.Widget badgeFondo() => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: pw.BoxDecoration(
          color: PdfColors.white,
          borderRadius: pw.BorderRadius.circular(4),
          border: pw.Border.all(color: const PdfColor.fromInt(0xFFC99A18), width: 1),
        ),
        child: pw.Text(
          'FONDO\nLOBERO',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
              color: const PdfColor.fromInt(0xFF8C6400), fontSize: 7.5, fontWeight: pw.FontWeight.bold),
        ),
      );

  return pw.Container(
    padding: const pw.EdgeInsets.all(4),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey400),
      borderRadius: pw.BorderRadius.circular(4),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: labelW,
          height: gridH,
          child: pw.Column(
            children: [
              pw.SizedBox(height: topH, child: pw.Center(child: badgePared())),
              pw.SizedBox(height: midH, child: pw.Center(child: badgeFondo())),
              pw.SizedBox(height: botH, child: pw.Center(child: badgePared())),
            ],
          ),
        ),
        pw.SizedBox(
          width: gridW,
          height: gridH,
          child: pw.Stack(
            children: [
              pw.CustomPaint(
                size: const PdfPoint(gridW, gridH),
                painter: (PdfGraphics canvas, PdfPoint size) {
                  final w = size.x;
                  final h = size.y;
                  const totalCols = 30;
                  const totalRows = 18;
                  final hPared = h * (4 / totalRows);
                  final hFondo = h * (10 / totalRows);

                  canvas
                    ..setFillColor(const PdfColor.fromInt(0xFFDDF3EC))
                    ..drawRect(0, 0, w, hPared)
                    ..fillPath()
                    ..setFillColor(const PdfColor.fromInt(0xFFFDE8A6))
                    ..drawRect(0, hPared, w, hFondo)
                    ..fillPath()
                    ..setFillColor(const PdfColor.fromInt(0xFFDDF3EC))
                    ..drawRect(0, hPared + hFondo, w, hPared)
                    ..fillPath();

                  canvas
                    ..setStrokeColor(const PdfColor.fromInt(0xFF4B5563))
                    ..setLineWidth(0.45);
                  for (int c = 1; c < totalCols; c++) {
                    if (c % 5 == 0) continue;
                    final x = w * (c / totalCols);
                    canvas
                      ..moveTo(x, 0)
                      ..lineTo(x, h)
                      ..strokePath();
                  }
                  for (int r = 1; r < totalRows; r++) {
                    if (r == 4 || r == 14) continue;
                    final y = h * (r / totalRows);
                    canvas
                      ..moveTo(0, y)
                      ..lineTo(w, y)
                      ..strokePath();
                  }

                  canvas
                    ..setStrokeColor(const PdfColor.fromInt(0xFF111827))
                    ..setLineWidth(1.3);
                  for (int c = 0; c <= totalCols; c += 5) {
                    if (c == 15) continue;
                    final x = w * (c / totalCols);
                    canvas
                      ..moveTo(x, 0)
                      ..lineTo(x, h)
                      ..strokePath();
                  }
                  for (final y in [0.0, hPared, hPared + hFondo, h]) {
                    canvas
                      ..moveTo(0, y)
                      ..lineTo(w, y)
                      ..strokePath();
                  }

                  const barraW = 4.0;
                  final xBarra = (w * 0.5) - (barraW / 2);
                  canvas
                    ..setFillColor(const PdfColor.fromInt(0xFFFACC15))
                    ..drawRect(xBarra, 0, barraW, h)
                    ..fillPath()
                    ..setStrokeColor(const PdfColor.fromInt(0xFF854D0E))
                    ..setLineWidth(0.6)
                    ..drawRect(xBarra, 0, barraW, h)
                    ..strokePath();
                },
              ),
              ...hallazgos.map((item) {
                final badge = pw.Container(
                  width: 15,
                  height: 15,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    color: item.tipo == TipoHallazgo.rotura
                        ? PdfColors.red700
                        : PdfColors.orange800,
                    shape: pw.BoxShape.circle,
                    border: pw.Border.all(color: PdfColors.white, width: 0.9),
                  ),
                  child: pw.Text(
                    '${item.numero}',
                    style: pw.TextStyle(
                        color: PdfColors.white, fontSize: 7.5, fontWeight: pw.FontWeight.bold),
                  ),
                );
                return pw.Positioned(
                  left: (item.x * gridW - 7.5).clamp(0.0, gridW - 15),
                  top: (item.y * gridH - 7.5).clamp(0.0, gridH - 15),
                  child: item.fotoBytes != null
                      ? pw.Link(destination: 'foto_${item.numero}', child: badge)
                      : badge,
                );
              }),
            ],
          ),
        ),
      ],
    ),
  );
}

pw.Widget _tarjetaPlanoPdf(CaraRed cara, List<Hallazgo> todos, double w, double h) {
  final lista = todos.where((e) => e.cara == cara).toList();
  return pw.Column(
    children: [
      pw.Text(cara.etiquetaCorta,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 2),
      pw.Container(
        width: w,
        height: h,
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.blue800, width: 1)),
        child: pw.Stack(
          children: [
            pw.CustomPaint(
              size: PdfPoint(w, h),
              painter: (PdfGraphics canvas, PdfPoint size) {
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
                canvas
                  ..setStrokeColor(PdfColors.blue800)
                  ..setLineWidth(1.1);
                if (cara == CaraRed.fondo) {
                  canvas
                    ..drawRect(size.x * 0.08, size.y * 0.08, size.x * 0.84, size.y * 0.84)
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
                child: pw.Text('${item.numero}',
                    style: pw.TextStyle(
                        color: PdfColors.white, fontSize: 7, fontWeight: pw.FontWeight.bold)),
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
          width: 9, height: 9, decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle)),
      pw.SizedBox(width: 5),
      pw.Text(texto, style: const pw.TextStyle(fontSize: 9)),
    ],
  );
}

pw.Widget _celdaHeader(String texto) => pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(texto, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
    );

pw.Widget _celdaTexto(String texto, {bool centrada = false}) => pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(texto,
          textAlign: centrada ? pw.TextAlign.center : pw.TextAlign.left,
          style: const pw.TextStyle(fontSize: 9)),
    );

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
                  onPressed: () => Printing.sharePdf(bytes: pdfBytes, filename: nombreArchivo),
                  icon: const Icon(Icons.share, size: 26),
                  label: const Text(
                    'COMPARTIR POR WHATSAPP / CORREO',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
