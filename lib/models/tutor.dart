class Tutor {
  final int? id;
  final String nombre;
  final String apellido;
  final String telefono;
  final String email;

  Tutor({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.telefono,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    // Definimos el mapa explícitamente como <String, dynamic>
    final Map<String, dynamic> map = {
      'nombre': nombre,
      'apellido': apellido,
      'telefono': telefono,
      'email': email,
    };
    
    if (id != null) {
      map['id'] = id;
    }
    
    return map;
  }

  factory Tutor.fromMap(Map<String, dynamic> map) {
    return Tutor(
      id: map['id'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      telefono: map['telefono'],
      email: map['email'],
    );
  }
}
