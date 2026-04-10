class Resultado {
  final int? id;
  final int corredorId;
  final int eventoId;
  final int tiempoMs; // Time in milliseconds
  final int posicion;

  Resultado({
    this.id,
    required this.corredorId,
    required this.eventoId,
    required this.tiempoMs,
    required this.posicion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'corredor_id': corredorId,
      'evento_id': eventoId,
      'tiempo_ms': tiempoMs,
      'posicion': posicion,
    };
  }

  factory Resultado.fromMap(Map<String, dynamic> map) {
    return Resultado(
      id: map['id'],
      corredorId: map['corredor_id'],
      eventoId: map['evento_id'],
      tiempoMs: map['tiempo_ms'],
      posicion: map['posicion'],
    );
  }

  // Helper to get formatted string HH:mm:ss.ms
  String get tiempoFormateado {
    final duration = Duration(milliseconds: tiempoMs);
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String threeDigits(int n) => n.toString().padLeft(3, "0");
    
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    final millis = threeDigits(duration.inMilliseconds.remainder(1000));
    
    return "$hours:$minutes:$seconds.$millis";
  }
}
