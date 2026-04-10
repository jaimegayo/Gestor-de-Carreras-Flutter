class RunnerChampionshipStats {
  final int corredorId;
  final String nombre;
  final String apellido;
  final String dni;
  int victorias = 0;
  List<int> tiemposMs = [];
  int mejorTiempo = -1;

  RunnerChampionshipStats({
    required this.corredorId,
    required this.nombre,
    required this.apellido,
    required this.dni,
  });

  double get promedioTiempo => tiemposMs.isEmpty 
      ? double.infinity 
      : tiemposMs.reduce((a, b) => a + b) / tiemposMs.length;

  String get promedioFormateado {
    if (tiemposMs.isEmpty) return "N/A";
    final double prom = promedioTiempo;
    final duration = Duration(milliseconds: prom.toInt());
    
    int mins = duration.inMinutes;
    int secs = duration.inSeconds.remainder(60);
    int ms = duration.inMilliseconds.remainder(1000);
    
    return "${mins}m ${secs}s ${ms}ms";
  }
}

class ChampionshipManager {
  static List<RunnerChampionshipStats> calculateRanking(List<Map<String, dynamic>> rawData) {
    Map<int, RunnerChampionshipStats> statsMap = {};

    for (var row in rawData) {
      int id = row['corredor_id'];
      if (!statsMap.containsKey(id)) {
        statsMap[id] = RunnerChampionshipStats(
          corredorId: id,
          nombre: row['nombre'],
          apellido: row['apellido'],
          dni: row['dni'],
        );
      }

      var stats = statsMap[id]!;
      int posicion = row['posicion'];
      int tiempo = row['tiempo_ms'];

      if (posicion == 1) stats.victorias++;
      stats.tiemposMs.add(tiempo);
      
      if (stats.mejorTiempo == -1 || tiempo < stats.mejorTiempo) {
        stats.mejorTiempo = tiempo;
      }
    }

    List<RunnerChampionshipStats> ranking = statsMap.values.toList();

    // Sorting Logic:
    // 1. Most wins (victorias)
    // 2. Tie-break: Lowest average time
    // 3. Extreme tie-break: Best single time
    // 4. Alphabetical
    ranking.sort((a, b) {
      if (b.victorias != a.victorias) {
        return b.victorias.compareTo(a.victorias);
      }
      
      double promA = a.promedioTiempo;
      double promB = b.promedioTiempo;
      if (promA != promB) {
        return promA.compareTo(promB);
      }

      if (a.mejorTiempo != b.mejorTiempo) {
        return a.mejorTiempo.compareTo(b.mejorTiempo);
      }

      return ("${a.nombre} ${a.apellido}").compareTo("${b.nombre} ${b.apellido}");
    });

    return ranking;
  }
}
