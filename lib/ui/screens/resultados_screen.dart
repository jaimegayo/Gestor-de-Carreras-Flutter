import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

// Importa tus propios archivos (ajusta las rutas si tus carpetas se llaman distinto)
import '../../database/database_helper.dart';
import '../../models/corredor.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/premium_runner_card.dart';

class ResultadosScreen extends StatefulWidget {
  const ResultadosScreen({super.key});

  @override
  State<ResultadosScreen> createState() => _ResultadosScreenState();
}

class _ResultadosScreenState extends State<ResultadosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _soloPresentes = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filtrarCorredores(List<Map<String, dynamic>> lista) {
    var list = lista;
    if (_soloPresentes) {
      list = list.where((c) => c['esta_presente'] == 1).toList();
    }

    if (_tabController.index == 0) return list;

    Categoria target;
    if (_tabController.index == 1) {
      target = Categoria.nino;
    } else if (_tabController.index == 2) {
      target = Categoria.juvenil;
    } else {
      target = Categoria.adulto;
    }

    return list.where((c) {
      final corredor = Corredor.fromMap(c);
      return corredor.categoria == target;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Atletas y Asistencia', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: Row(
              children: [
                Text('Presencia', 
                  style: GoogleFonts.outfit(
                    fontSize: 10.sp, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.green
                  )
                ),
                Transform.scale(
                  scale: 0.7,
                  child: Switch(
                    value: _soloPresentes,
                    onChanged: (v) => setState(() => _soloPresentes = v),
                    activeColor: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.normal),
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Todos'),
            Tab(text: 'Niños'),
            Tab(text: 'Juvenil'),
            Tab(text: 'Adulto'),
          ],
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Asegúrate de que este método exista en tu DatabaseHelper
        future: _dbHelper.getCorredoresJoinTutor(), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyStateWidget(
              message: "Aún no hay atletas inscritos. ¡Añade el primero!",
              icon: Icons.person_add_alt_outlined,
            );
          }

          final filteredList = _filtrarCorredores(snapshot.data!);

          if (filteredList.isEmpty) {
            return const EmptyStateWidget(
              message: "No hay atletas que coincidan con el filtro.",
              icon: Icons.search_off_outlined,
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return _buildMobileList(filteredList);
              } else {
                return _buildTabletTable(filteredList);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildMobileList(List<Map<String, dynamic>> list) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final corredor = Corredor.fromMap(item);
        
        return PremiumRunnerCard(
          corredor: corredor,
          index: index,
          onAttendanceChanged: (v) async {
            await _dbHelper.updateAsistencia(corredor.id!, v);
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildTabletTable(List<Map<String, dynamic>> list) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: DataTable(
          columnSpacing: 20.w,
          columns: const [
            DataColumn(label: Text('Dorsal', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('DNI', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Nombre Completo', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Categoría', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Asistencia', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: list.map((item) {
            final corredor = Corredor.fromMap(item);
            
            return DataRow(
              selected: corredor.estaPresente,
              cells: [
                DataCell(
                  CircleAvatar(
                    radius: 15.r,
                    backgroundColor: Colors.indigo,
                    child: Text('${corredor.dorsal}', 
                      style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold)
                    ),
                  )
                ),
                DataCell(Text(corredor.dni)),
                DataCell(Text('${corredor.nombre} ${corredor.apellido}')),
                DataCell(Text(corredor.categoriaLabel)),
                DataCell(
                  Switch(
                    value: corredor.estaPresente,
                    onChanged: (v) async {
                      await _dbHelper.updateAsistencia(corredor.id!, v);
                      setState(() {});
                    },
                    activeColor: Colors.green,
                  )
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}