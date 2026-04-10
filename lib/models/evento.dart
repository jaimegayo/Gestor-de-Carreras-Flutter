class Evento {
  final int? id;
  final String nombre;
  final DateTime fecha;
  final double distancia;
  final String unidadDistancia; // 'm' or 'km'
  final String categoriaPermitida; // Niño, Juvenil, Adulto, Todas

  Evento({
    this.id,
    required this.nombre,
    required this.fecha,
    required this.distancia,
    required this.unidadDistancia,
    required this.categoriaPermitida,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'fecha': fecha.toIso8601String(),
      'distancia': distancia,
      'unidad_distancia': unidadDistancia,
      'categoria_permitida': categoriaPermitida,
    };
  }

  factory Evento.fromMap(Map<String, dynamic> map) {
    return Evento(
      id: map['id'],
      nombre: map['nombre'],
      fecha: DateTime.parse(map['fecha']),
      distancia: map['distancia'],
      unidadDistancia: map['unidad_distancia'],
      categoriaPermitida: map['categoria_permitida'],
    );
  }
}
