class Perfil {
  final String id;
  final String nombre;
  final String email;
  final String rol;

  const Perfil({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  factory Perfil.fromJson(Map<String, dynamic> json) {
    return Perfil(
      id: json['id'] as String,
      nombre: json['nombre'] as String? ?? '',
      email: json['email'] as String? ?? '',
      rol: json['rol'] as String? ?? '',
    );
  }

  bool get esTecnico => rol == 'tecnico';
}