import 'planta.dart';

enum EstadoOrden { asignada, enSitio, completada, cancelada }

EstadoOrden parseEstado(String? value) {
  switch (value) {
    case 'ASIGNADA':
      return EstadoOrden.asignada;
    case 'EN_SITIO':
      return EstadoOrden.enSitio;
    case 'COMPLETADA':
      return EstadoOrden.completada;
    case 'CANCELADA':
      return EstadoOrden.cancelada;
    default:
      return EstadoOrden.asignada;
  }
}

String estadoToDb(EstadoOrden e) {
  switch (e) {
    case EstadoOrden.asignada:
      return 'ASIGNADA';
    case EstadoOrden.enSitio:
      return 'EN_SITIO';
    case EstadoOrden.completada:
      return 'COMPLETADA';
    case EstadoOrden.cancelada:
      return 'CANCELADA';
  }
}

class Orden {
  final String id;
  final String? folio;
  final String plantaId;
  final String? tecnicoId;
  final String? descripcion;
  final DateTime? fechaProgramada;
  final EstadoOrden estado;
  final double? tempMax;
  final double? tempMin;
  final double? probLluvia;
  final bool climaDisponible;
  final DateTime? horaLlegada;
  final double? latLlegada;
  final double? lngLlegada;
  final DateTime? horaCierre;
  final String? notas;
  final DateTime? reporteEnviadoAt;
  final DateTime? createdAt;
  final Planta? planta;

  const Orden({
    required this.id,
    this.folio,
    required this.plantaId,
    this.tecnicoId,
    this.descripcion,
    this.fechaProgramada,
    required this.estado,
    this.tempMax,
    this.tempMin,
    this.probLluvia,
    this.climaDisponible = false,
    this.horaLlegada,
    this.latLlegada,
    this.lngLlegada,
    this.horaCierre,
    this.notas,
    this.reporteEnviadoAt,
    this.createdAt,
    this.planta,
  });

  factory Orden.fromJson(Map<String, dynamic> json) {
    Planta? planta;
    final plantaJson = json['plantas'];
    if (plantaJson is Map<String, dynamic>) {
      planta = Planta.fromJson(plantaJson);
    }

    return Orden(
      id: json['id'] as String,
      folio: json['folio'] as String?,
      plantaId: json['planta_id'] as String,
      tecnicoId: json['tecnico_id'] as String?,
      descripcion: json['descripcion'] as String?,
      fechaProgramada: _parseDate(json['fecha_programada']),
      estado: parseEstado(json['estado'] as String?),
      tempMax: _toDouble(json['temp_max']),
      tempMin: _toDouble(json['temp_min']),
      probLluvia: _toDouble(json['prob_lluvia']),
      climaDisponible: json['clima_disponible'] as bool? ?? false,
      horaLlegada: _parseDateTime(json['hora_llegada']),
      latLlegada: _toDouble(json['lat_llegada']),
      lngLlegada: _toDouble(json['lng_llegada']),
      horaCierre: _parseDateTime(json['hora_cierre']),
      notas: json['notas'] as String?,
      reporteEnviadoAt: _parseDateTime(json['reporte_enviado_at']),
      createdAt: _parseDateTime(json['created_at']),
      planta: planta,
    );
  }

  bool get esAbierta =>
      estado == EstadoOrden.asignada || estado == EstadoOrden.enSitio;

  bool get esEditable => esAbierta;

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  static DateTime? _parseDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}