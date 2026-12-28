import 'dart:typed_data';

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
  final double x;
  final double y;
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
