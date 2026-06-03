import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/corredor.dart';
import '../models/tutor.dart';
import '../models/evento.dart';
import '../models/resultado.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'carreras_atletismo.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table Tutor
    await db.execute('''
      CREATE TABLE tutores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        telefono TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');

    // Table Corredor
    await db.execute('''
      CREATE TABLE corredores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dni TEXT UNIQUE NOT NULL,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        fecha_nacimiento TEXT NOT NULL,
        genero TEXT NOT NULL,
        tutor_id INTEGER,
        dorsal INTEGER UNIQUE,
        esta_presente INTEGER DEFAULT 0,
        FOREIGN KEY (tutor_id) REFERENCES tutores (id) ON DELETE SET NULL
      )
    ''');

    // Table Evento
    await db.execute('''
      CREATE TABLE eventos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        fecha TEXT NOT NULL,
        distancia REAL NOT NULL,
        unidad_distancia TEXT NOT NULL,
        categoria_permitida TEXT NOT NULL
      )
    ''');

    // Table Resultado
    await db.execute('''
      CREATE TABLE resultados (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        corredor_id INTEGER NOT NULL,
        evento_id INTEGER NOT NULL,
        tiempo_ms INTEGER NOT NULL,
        posicion INTEGER NOT NULL,
        FOREIGN KEY (corredor_id) REFERENCES corredores (id) ON DELETE CASCADE,
        FOREIGN KEY (evento_id) REFERENCES eventos (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- MÉTODOS PARA TUTORES ---
  
  /// Inserta un tutor y devuelve su ID generado
  Future<int> insertTutor(Tutor tutor) async {
    final db = await database;
    return await db.insert('tutores', tutor.toMap());
  }

  Future<List<Tutor>> getTutores() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tutores');
    return List.generate(maps.length, (i) => Tutor.fromMap(maps[i]));
  }

  // --- MÉTODOS PARA CORREDORES ---

  Future<int> insertCorredor(Corredor corredor) async {
    final db = await database;
    
    // Auto-assign dorsal if not provided
    int? dorsal = corredor.dorsal;
    if (dorsal == null) {
      dorsal = await getProximoDorsal();
    }

    final map = corredor.toMap();
    map['dorsal'] = dorsal;

    return await db.insert('corredores', map);
  }

  Future<int> getProximoDorsal() async {
    final db = await database;
    final res = await db.rawQuery('SELECT MAX(dorsal) as max_dorsal FROM corredores');
    int lastDorsal = (res.first['max_dorsal'] as int?) ?? 0;
    return lastDorsal + 1;
  }

  Future<int> updateAsistencia(int id, bool presente) async {
    final db = await database;
    return await db.update(
      'corredores',
      {'esta_presente': presente ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Corredor>> getCorredores() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('corredores');
    return List.generate(maps.length, (i) => Corredor.fromMap(maps[i]));
  }

  /// Obtiene corredores con los datos de su tutor (si tienen) mediante un JOIN
  Future<List<Map<String, dynamic>>> getCorredoresJoinTutor() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT c.*, t.nombre as tutor_nombre, t.apellido as tutor_apellido
      FROM corredores c
      LEFT JOIN tutores t ON c.tutor_id = t.id
    ''');
  }

  /// Obtiene corredores que están presentes (esta_presente == 1)
  Future<List<Map<String, dynamic>>> getPresentCorredores() async {
    final db = await database;
    return await db.query('corredores', where: 'esta_presente = ?', whereArgs: [1]);
  }

  /// Conveniencia: devuelve la lista de corredores presentes como objetos `Corredor`
  Future<List<Corredor>> getPresentCorredoresList() async {
    final maps = await getPresentCorredores();
    return maps.map((map) => Corredor.fromMap(map)).toList();
  }

  Future<int> insertEvento(Evento evento) async {
    final db = await database;
    return await db.insert('eventos', evento.toMap());
  }

  Future<List<Evento>> getEventos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('eventos');
    return List.generate(maps.length, (i) => Evento.fromMap(maps[i]));
  }

  // --- MÉTODOS PARA RESULTADOS ---

  Future<int> insertResultado(Resultado resultado) async {
    final db = await database;
    return await db.insert('resultados', resultado.toMap());
  }

  Future<List<Map<String, dynamic>>> getResultadosWithDetails(int eventoId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT r.*, c.nombre, c.apellido, c.dni, c.fecha_nacimiento, c.genero
      FROM resultados r
      JOIN corredores c ON r.corredor_id = c.id
      WHERE r.evento_id = ?
      ORDER BY r.posicion ASC
    ''', [eventoId]);
  }

  /// Obtiene todos los resultados para la lógica del campeonato nacional
  Future<List<Map<String, dynamic>>> getAllResultadosSummary() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT r.corredor_id, r.posicion, r.tiempo_ms, c.nombre, c.apellido, c.dni
      FROM resultados r
      JOIN corredores c ON r.corredor_id = c.id
    ''');
  }

  // --- UTILIDADES ---

  Future close() async {
    final db = await database;
    db.close();
  }
}