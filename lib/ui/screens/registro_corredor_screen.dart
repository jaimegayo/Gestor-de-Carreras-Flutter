import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../models/corredor.dart';
import '../../database/database_helper.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/confirmation_dialog.dart';
import 'registro_tutor_screen.dart';

class RegistroCorredorScreen extends StatefulWidget {
  const RegistroCorredorScreen({super.key});

  @override
  State<RegistroCorredorScreen> createState() => _RegistroCorredorScreenState();
}

class _RegistroCorredorScreenState extends State<RegistroCorredorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dniController = TextEditingController();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _fechaNacController = TextEditingController();
  
  DateTime? _fechaSeleccionada;
  String _genero = 'Masculino';

  @override
  void dispose() {
    _dniController.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _fechaNacController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.indigo),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _fechaSeleccionada = picked;
        _fechaNacController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _continuar() async {
    if (_formKey.currentState!.validate() && _fechaSeleccionada != null) {
      final temporalCorredor = Corredor(
        dni: _dniController.text,
        nombre: _nombreController.text,
        apellido: _apellidoController.text,
        fechaNacimiento: _fechaSeleccionada!,
        genero: _genero,
      );

      final confirm = await ConfirmationDialog.show(
        context,
        title: "¿Confirmar Registro?",
        content: "¿Deseas inscribir a ${temporalCorredor.nombre} en el sistema?",
      );

      if (confirm == true) {
        if (temporalCorredor.esMenor) {
          // Navegar a Registro de Tutor
          final tutorId = await Navigator.push<int>(
            context,
            MaterialPageRoute(
              builder: (context) => const RegistroTutorScreen(),
            ),
          );

          if (tutorId != null) {
            _guardarCorredor(temporalCorredor, tutorId);
          }
        } else {
          _guardarCorredor(temporalCorredor, null);
        }
      }
    } else if (_fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona la fecha de nacimiento')),
      );
    }
  }

  void _guardarCorredor(Corredor c, int? tutorId) async {
    final nuevoCorredor = Corredor(
      dni: c.dni,
      nombre: c.nombre,
      apellido: c.apellido,
      fechaNacimiento: c.fechaNacimiento,
      genero: c.genero,
      tutorId: tutorId,
    );

    await DatabaseHelper().insertCorredor(nuevoCorredor);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Corredor registrado con éxito'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Corredor')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Datos Personales',
                style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              SizedBox(height: 20.h),
              CustomTextField(
                label: 'DNI / Identificación',
                controller: _dniController,
                icon: Icons.badge,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              CustomTextField(
                label: 'Nombre',
                controller: _nombreController,
                icon: Icons.person,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              CustomTextField(
                label: 'Apellidos',
                controller: _apellidoController,
                icon: Icons.person_outline,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              CustomTextField(
                label: 'Fecha de Nacimiento',
                controller: _fechaNacController,
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: _seleccionarFecha,
              ),
              SizedBox(height: 10.h),
              const Text('Género'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('M'),
                      value: 'Masculino',
                      groupValue: _genero,
                      onChanged: (v) => setState(() => _genero = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('F'),
                      value: 'Femenino',
                      groupValue: _genero,
                      onChanged: (v) => setState(() => _genero = v!),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30.h),
              ElevatedButton(
                onPressed: _continuar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: Text('Continuar', style: TextStyle(fontSize: 18.sp)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
