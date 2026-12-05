class Evidencia {
  final String id;
  final String ordenId;
  final String etiqueta;
  final String storagePath;
  final DateTime? createdAt;

  const Evidencia({
    required this.id,
    required this.ordenId,
    required this.etiqueta,
    required this.storagePath,
    this.createdAt,
  });

  factory Evidencia.fromJson(Map<String, dynamic> json) {
    return Evidencia(
      id: json['id'] as String,
      ordenId: json['orden_id'] as String,
      etiqueta: json['etiqueta'] as String,
      storagePath: json['storage_path'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}