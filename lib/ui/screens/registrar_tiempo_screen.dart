import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/database_helper.dart';
import '../../models/evento.dart';
import '../../models/corredor.dart';
import '../../models/resultado.dart';
import '../../logic/time_utils.dart';

/// Pantalla premium para registrar los tiempos de una carrera.
///
/// - Se selecciona la carrera (evento) mediante un `DropdownButtonFormField`.
/// - Se listan los corredores que tienen `esta_presente == 1`.
/// - Para cada corredor se introducen **tiempo en ms** y **posición**.
/// - Al pulsar **Guardar** se crean objetos `Resultado` y se insertan en la
///   base de datos mediante `DatabaseHelper.insertResultado`.
class RegistrarTiempoScreen extends StatefulWidget {
  const RegistrarTiempoScreen({super.key});

  @override
  State<RegistrarTiempoScreen> createState() => _RegistrarTiempoScreenState();
}

class _RegistrarTiempoScreenState extends State<RegistrarTiempoScreen> {
  final DatabaseHelper _db = DatabaseHelper();

  // Datos cargados de la BD
  List<Evento> _eventos = [];
  Evento? _eventoSeleccionado;
  List<Corredor> _corredoresPresentes = [];

  // UI state
  bool _cargando = true;
  final Map<int, TextEditingController> _tiempoCtrl = {};
  final Map<int, TextEditingController> _posicionCtrl = {};

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  /// Carga la lista de eventos y los corredores presentes.
  Future<void> _cargarDatos() async {
    final eventosRaw = await _db.getEventos(); // List<Evento>
    final presentesRaw = await _db.getPresentCorredores(); // List<Map<String,dynamic>>
    final presentes = presentesRaw
        .map((map) => Corredor.fromMap(map))
        .toList(growable: false);

    // inicializamos los controladores
    for (final c in presentes) {
      _tiempoCtrl[c.id!] = TextEditingController();
      _posicionCtrl[c.id!] = TextEditingController();
    }

    setState(() {
      _eventos = eventosRaw;
      if (_eventos.isNotEmpty) _eventoSeleccionado = _eventos.first;
      _corredoresPresentes = presentes;
      _cargando = false;
    });
  }

  Future<void> _guardarResultados() async {
    if (_eventoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una carrera primero')),
      );
      return;
    }

    // Recolectar los resultados válidos
    final List<Map<String, dynamic>> entries = [];
    for (final corredor in _corredoresPresentes) {
      final txtTiempo = _tiempoCtrl[corredor.id!]!.text.trim();
      if (txtTiempo.isEmpty) continue; // Permitir omitir corredores

      // Validación y parseo del tiempo
      int? tiempoMs = int.tryParse(txtTiempo);
      if (tiempoMs == null) {
        final partes = txtTiempo.split(':');
        if (partes.length == 2) {
          final mins = int.tryParse(partes[0]) ?? 0;
          final secParts = partes[1].split('.');
          final secs = int.tryParse(secParts[0]) ?? 0;
          final ms = secParts.length > 1
              ? int.tryParse(secParts[1].padRight(3, '0')) ?? 0
              : 0;
          tiempoMs = mins * 60000 + secs * 1000 + ms;
        }
      }
      if (tiempoMs == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tiempo inválido para ${corredor.nombre}')),
        );
        return;
      }
      entries.add({
        'corredor': corredor,
        'tiempoMs': tiempoMs,
      });
    }

    // Ordenar por tiempo ascendente y asignar puestos automáticamente
    entries.sort((a, b) => a['tiempoMs'].compareTo(b['tiempoMs']));
    for (int i = 0; i < entries.length; i++) {
      final corredor = entries[i]['corredor'] as Corredor;
      final tiempoMs = entries[i]['tiempoMs'] as int;
      final posicion = i + 1; // 1.º puesto al más rápido

      final resultado = Resultado(
        eventoId: _eventoSeleccionado!.id!,
        corredorId: corredor.id!,
        tiempoMs: tiempoMs,
        posicion: posicion,
      );
      await _db.insertResultado(resultado);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resultados guardados')),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    for (final c in _tiempoCtrl.values) c.dispose();
    for (final c in _posicionCtrl.values) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Registrar Resultado',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -----------------------------------------------------------------
                  // Dropdown de eventos (carreras)
                  // -----------------------------------------------------------------
                  DropdownButtonFormField<Evento>(
                    decoration: InputDecoration(
                      labelText: 'Seleccionar Carrera',
                      labelStyle: GoogleFonts.outfit(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.3),
                    ),
                    items: _eventos.map((e) {
                      return DropdownMenuItem<Evento>(
                        value: e,
                        child: Text(
                          e.nombre,
                          style: GoogleFonts.outfit(),
                        ),
                      );
                    }).toList(),
                    value: _eventoSeleccionado,
                    onChanged: (e) => setState(() => _eventoSeleccionado = e),
                  ),
                  SizedBox(height: 20.h),

                  // -----------------------------------------------------------------
                  // Lista de corredores presentes
                  // -----------------------------------------------------------------
                  Expanded(
                    child: ListView.builder(
                      itemCount: _corredoresPresentes.length,
                      itemBuilder: (context, index) {
                        final corredor = _corredoresPresentes[index];
                        return Container(
                          margin: EdgeInsets.symmetric(vertical: 8.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      Theme.of(context).colorScheme.primary,
                                  child: Text(
                                    corredor.nombre[0],
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${corredor.nombre} ${corredor.apellido}',
                                        style: GoogleFonts.outfit(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      Row(
                                        children: [
                                          // Campo tiempo
                                          Expanded(
                                            child: TextField(
                                              controller:
                                                  _tiempoCtrl[corredor.id!],
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration:
                                                  InputDecoration(
                                                hintText: 'Tiempo (ms)',
                                                labelText: 'Tiempo (ms)',
                                                labelStyle: GoogleFonts.outfit(),
                                                filled: true,
                                                fillColor: Colors
                                                    .white
                                                    .withOpacity(0.1),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8.r),
                                                  borderSide: BorderSide.none,
                                                ),
                                              ),
                                              style: GoogleFonts.outfit(
                                                  fontSize: 14.sp),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          // Campo posición
                                          SizedBox(
                                            width: 70.w,
                                            child: TextField(
                                              controller:
                                                  _posicionCtrl[corredor.id!],
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration:
                                                  InputDecoration(
                                                hintText: 'Pos',
                                                labelText: 'Pos',
                                                labelStyle: GoogleFonts.outfit(),
                                                filled: true,
                                                fillColor: Colors
                                                    .white
                                                    .withOpacity(0.1),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8.r),
                                                  borderSide: BorderSide.none,
                                                ),
                                              ),
                                              style: GoogleFonts.outfit(
                                                  fontSize: 14.sp),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // -----------------------------------------------------------------
                  // Botón Guardar
                  // -----------------------------------------------------------------
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        backgroundColor: Colors.indigo,
                      ),
                      onPressed: _guardarResultados,
                      icon: const Icon(Icons.save),
                      label: Text(
                        'Guardar',
                        style: GoogleFonts.outfit(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
