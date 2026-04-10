import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/tutor.dart';
import '../../database/database_helper.dart';
import '../widgets/custom_text_field.dart';

class RegistroTutorScreen extends StatefulWidget {
  const RegistroTutorScreen({super.key});

  @override
  State<RegistroTutorScreen> createState() => _RegistroTutorScreenState();
}

class _RegistroTutorScreenState extends State<RegistroTutorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _guardarTutor() async {
    if (_formKey.currentState!.validate()) {
      final nuevoTutor = Tutor(
        nombre: _nombreController.text,
        apellido: _apellidoController.text,
        telefono: _telefonoController.text,
        email: _emailController.text,
      );

      final id = await DatabaseHelper().insertTutor(nuevoTutor);
      
      if (mounted) {
        Navigator.pop(context, id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Datos del Tutor Legal')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade700),
                    SizedBox(width: 10.w),
                    const Expanded(
                      child: Text(
                        'Se requiere un tutor legal porque el corredor es menor de edad.',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25.h),
              CustomTextField(
                label: 'Nombre del Tutor',
                controller: _nombreController,
                icon: Icons.person,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              CustomTextField(
                label: 'Apellidos del Tutor',
                controller: _apellidoController,
                icon: Icons.person_outline,
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              CustomTextField(
                label: 'Teléfono de Contacto',
                controller: _telefonoController,
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (!RegExp(r'^[0-9]+$').hasMatch(v)) return 'Formato numérico inválido';
                  return null;
                },
              ),
              CustomTextField(
                label: 'Correo Electrónico',
                controller: _emailController,
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requerido';
                  if (!v.contains('@')) return 'Email inválido';
                  return null;
                },
              ),
              SizedBox(height: 30.h),
              ElevatedButton(
                onPressed: _guardarTutor,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: Text('Finalizar Registro', style: TextStyle(fontSize: 18.sp)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
