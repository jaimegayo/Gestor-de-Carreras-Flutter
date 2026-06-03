import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ui/screens/registro_corredor_screen.dart';
import 'ui/screens/resultados_screen.dart';
import 'ui/screens/ranking_screen.dart';
import 'ui/screens/registrar_tiempo_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Basic setup for ScreenUtil and Theme
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Gestión Carreras PR',
          themeMode: ThemeMode.system,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.outfitTextTheme(),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
            textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
          ),
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Carreras'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_run, size: 100.sp, color: Colors.indigo),
              SizedBox(height: 20.h),
              Text(
                'Bienvenido al Sistema de Gestión',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40.h),
              _MenuButton(
                label: 'Registrar Corredor',
                icon: Icons.person_add,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegistroCorredorScreen()),
                ),
              ),
              SizedBox(height: 15.h),
              _MenuButton(
                label: 'Resultados y Atletas',
                icon: Icons.list_alt,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ResultadosScreen()),
                ),
              ),
              SizedBox(height: 15.h),
                _MenuButton(
                  label: 'Podium del Campeonato',
                  icon: Icons.emoji_events,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RankingScreen()),
                  ),
                ),
                // New button for registering race results
                _MenuButton(
                  label: 'Registrar Resultado',
                  icon: Icons.timer,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegistrarTiempoScreen()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.indigo, size: 30.sp),
            SizedBox(width: 20.w),
            Text(
              label,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
