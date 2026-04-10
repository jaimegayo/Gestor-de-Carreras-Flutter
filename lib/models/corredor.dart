import 'package:intl/intl.dart';

enum Categoria { nino, juvenil, adulto }

class Corredor {
  final int? id;
  final String dni;
  final String nombre;
  final String apellido;
  final DateTime fechaNacimiento;
  final String genero;
  final int? tutorId; // Null if adult
  final int? dorsal;
  final bool estaPresente;

  Corredor({
    this.id,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.fechaNacimiento,
    required this.genero,
    this.tutorId,
    this.dorsal,
    this.estaPresente = false,
  });

  bool get esMenor => calcularEdad() < 18;

  int calcularEdad() {
    final hoy = DateTime.now();
    int edad = hoy.year - fechaNacimiento.year;
    if (hoy.month < fechaNacimiento.month ||
        (hoy.month == fechaNacimiento.month && hoy.day < fechaNacimiento.day)) {
      edad--;
    }
    return edad;
  }

  Categoria get categoria {
    final edad = calcularEdad();
    if (edad < 12) return Categoria.nino;
    if (edad < 18) return Categoria.juvenil;
    return Categoria.adulto;
  }

  String get categoriaLabel {
    switch (categoria) {
      case Categoria.nino:
        return 'Niño';
      case Categoria.juvenil:
        return 'Juvenil';
      case Categoria.adulto:
        return 'Adulto';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dni': dni,
      'nombre': nombre,
      'apellido': apellido,
      'fecha_nacimiento': fechaNacimiento.toIso8601String(),
      'genero': genero,
      'tutor_id': tutorId,
      'dorsal': dorsal,
      'esta_presente': estaPresente ? 1 : 0,
    };
  }

  factory Corredor.fromMap(Map<String, dynamic> map) {
    return Corredor(
      id: map['id'],
      dni: map['dni'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      fechaNacimiento: DateTime.parse(map['fecha_nacimiento']),
      genero: map['genero'],
      tutorId: map['tutor_id'],
      dorsal: map['dorsal'],
      estaPresente: map['esta_presente'] == 1,
    );
  }
}
