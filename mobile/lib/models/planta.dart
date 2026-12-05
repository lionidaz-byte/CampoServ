class Planta {
  final String id;
  final String nombre;
  final String? cliente;
  final String? correoContacto;
  final String? direccion;
  final double? latitud;
  final double? longitud;

  const Planta({
    required this.id,
    required this.nombre,
    this.cliente,
    this.correoContacto,
    this.direccion,
    this.latitud,
    this.longitud,
  });

  factory Planta.fromJson(Map<String, dynamic> json) {
    return Planta(
      id: json['id'] as String,
      nombre: json['nombre'] as String? ?? '',
      cliente: json['cliente'] as String?,
      correoContacto: json['correo_contacto'] as String?,
      direccion: json['direccion'] as String?,
      latitud: _toDouble(json['latitud']),
      longitud: _toDouble(json['longitud']),
    );
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  bool get tieneCoordenadas => latitud != null && longitud != null;
}