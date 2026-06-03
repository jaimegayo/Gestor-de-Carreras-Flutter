import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart'; // optional for navigation

import '../../database/database_helper.dart';
import '../../models/evento.dart';
import '../../models/corredor.dart';
import '../../models/resultado.dart';
import '../../logic/time_utils.dart';

class RegistrarTiempoScreen extends StatefulWidget {
  const RegistrarTiempoScreen({Key? key}) : super(key: key);

  @override
  State<RegistrarTiempoScreen> createState() => _RegistrarTiempoScreenState();
}

class _RegistrarTiempoScreenState extends State<RegistrarTiempoScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Evento> _eventos = [];
  Evento? _eventoSeleccionado;
  List<Corredor> _presentes = [];
  final Map<int, String> _tiemposInput = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final eventosRaw = await _dbHelper.getEventos();
    final presentesRaw = await _dbHelper.getPresentCorredores();
    setState(() {
      _eventos = eventosRaw;
      _presentes = presentesRaw.map((map) => Corredor.fromMap(map)).toList();
      _loading = false;
    });
  }

  Future<void> _saveResultados() async {
    if (_eventoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seleccione una carrera')));
      return;
    }
    // Validate inputs
    for (var corredor in _presentes) {
      final txt = _tiemposInput[corador.id];
      if (txt == null || txt.isEmpty) continue; // skip if no time entered
      int? ms = int.tryParse(txt);
      if (ms == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tiempo inválido para ${corador.nombre}')));
        return;
      }
      final resultado = Resultado(
        carreraId: _eventoSeleccionado!.id!,
        corredorId: corador.id!,
        tiempoMs: ms,
        posicion: 0, // placeholder, will be set later by event processing
      );
      await _dbHelper.insertResultado(resultado);
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resultados guardados')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrar Resultados', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dropdown for events
                  DropdownButtonFormField<Evento>(
                    decoration: InputDecoration(
                      labelText: 'Seleccionar Carrera',
                      labelStyle: GoogleFonts.outfit(),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    items: _eventos
                        .map((e) => DropdownMenuItem(value: e, child: Text(e.nombre, style: GoogleFonts.outfit()))
                        .toList(),
                    value: _eventoSeleccionado,
                    onChanged: (e) => setState(() => _eventoSeleccionado = e),
                  ),
                  SizedBox(height: 20.h),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _presentes.length,
                      itemBuilder: (context, index) {
                        final c = _presentes[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          elevation: 4,
                          margin: EdgeInsets.symmetric(vertical: 8.h),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Text('${c.dorsal ?? index + 1}', style: GoogleFonts.outfit(color: Colors.white)),
                            ),
                            title: Text('${c.nombre} ${c.apellido}', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                            subtitle: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'Tiempo (ms)',
                                labelText: 'Tiempo (ms)',
                                labelStyle: GoogleFonts.outfit(),
                              ),
                              onChanged: (val) => _tiemposInput[c.id!] = val,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      onPressed: _saveResultados,
                      icon: const Icon(Icons.save),
                      label: Text('Guardar', style: GoogleFonts.outfit(fontSize: 16.sp)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
