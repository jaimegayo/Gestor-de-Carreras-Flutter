import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart'; // FALTABA ESTE
import '../../database/database_helper.dart';
import '../../logic/championship_manager.dart';
import '../widgets/empty_state_widget.dart';
import '../../logic/time_utils.dart';

class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('HALL OF FAME', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 2)),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper().getAllResultadosSummary(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyStateWidget(
              message: "Aún no se han registrado resultados en el circuito.",
              icon: Icons.emoji_events_outlined,
            );
          }

          final ranking = ChampionshipManager.calculateRanking(snapshot.data!);

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                _buildPodium(context, ranking),
                Expanded(
                  child: _buildRemainingList(ranking),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPodium(BuildContext context, List<RunnerChampionshipStats> ranking) {
    if (ranking.isEmpty) return const SizedBox();

    return Container(
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 10.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place
          if (ranking.length > 1) _PodiumItem(stats: ranking[1], position: 2, height: 130.h),
          
          // 1st Place
          _PodiumItem(stats: ranking[0], position: 1, height: 180.h),
          
          // 3rd Place
          if (ranking.length > 2) _PodiumItem(stats: ranking[2], position: 3, height: 110.h),
        ],
      ),
    );
  }

  Widget _buildRemainingList(List<RunnerChampionshipStats> ranking) {
    if (ranking.length <= 3) return const SizedBox();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      itemCount: ranking.length - 3,
      itemBuilder: (context, index) {
        final stats = ranking[index + 3];
        return Container(
          margin: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15.r),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
            ],
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              child: Text('${index + 4}', style: GoogleFonts.outfit(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
            title: Text('${stats.nombre} ${stats.apellido}', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
            subtitle: Text('Promedio: ${TimeUtils.formatMs(stats.promedioTiempo.toInt())}', style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.grey)),
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '${stats.victorias} 🏆',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final RunnerChampionshipStats stats;
  final int position;
  final double height;

  const _PodiumItem({required this.stats, required this.position, required this.height});

  @override
  Widget build(BuildContext context) {
    List<Color> medalGradients;
    if (position == 1) {
      medalGradients = [const Color(0xFFFFD700), const Color(0xFFFFA500)]; // Gold
    } else if (position == 2) {
      medalGradients = [const Color(0xFFE0E0E0), const Color(0xFF9E9E9E)]; // Silver
    } else {
      medalGradients = [const Color(0xFFCD7F32), const Color(0xFF8B4513)]; // Bronze
    }

    return Column(
      children: [
        // Trophy icon with glow
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: medalGradients[0].withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ],
          ),
          child: Icon(
            position == 1 ? Icons.emoji_events : Icons.workspace_premium,
            color: medalGradients[0],
            size: position == 1 ? 55.sp : 45.sp,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          stats.nombre,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13.sp),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 12.h),
        // Podium block
        Container(
          width: 90.w,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                medalGradients[0].withOpacity(0.8),
                medalGradients[1].withOpacity(0.9),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$positionº',
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 32.sp, fontWeight: FontWeight.w900),
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 5.h),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '${stats.victorias} VIC',
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Text(
                  TimeUtils.formatMs(stats.promedioTiempo.toInt()),
                  style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.8), fontSize: 8.sp),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
