import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';
import '../app/app_theme.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    final dark = AppTheme.isDark(context);
    Widget sport(String name, IconData icon, Color light) {
      final color = dark ? Color.lerp(light, Colors.black, .7)! : light;
      return Material(
        color: color,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _addWorkout(context, c, name),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 30),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      );
    }

    Widget water(String label, VoidCallback onTap, [Color color = AppTheme.lime]) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: color, foregroundColor: AppTheme.ink, padding: EdgeInsets.zero),
              onPressed: onTap,
              child: Text(label),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Tracker'), actions: [
        TextButton(onPressed: () => _editGoals(context, c), child: const Text('Ubah target')),
        const SizedBox(width: 8),
      ]),
      body: Obx(() {
        final progress = c.waterTarget.value <= 0 ? 0.0 : (c.waterToday / c.waterTarget.value).clamp(0.0, 1.0);
        return ListView(padding: const EdgeInsets.all(18), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(28)),
            child: Column(children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Air minum', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 16),
              Stack(alignment: Alignment.center, children: [
                SizedBox.square(
                  dimension: 180,
                  child: CircularProgressIndicator(
                      value: progress, strokeWidth: 16, strokeCap: StrokeCap.round,
                      color: const Color(0xFF7CC8FF), backgroundColor: Colors.white12),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${c.waterToday}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
                  Text('dari ${c.waterTarget.value} ml', style: const TextStyle(color: Colors.white70)),
                ]),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                for (final ml in [250, 500, 750]) water('+$ml', () => c.addWater(ml)),
                water('Lainnya', () => _addManualWater(context, c), Colors.white),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Olahraga', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${c.workoutToday} / ${c.workoutTarget.value} menit', style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              sport('Jalan kaki', Icons.directions_walk_rounded, const Color(0xFFFFD7B0)),
              sport('Bersepeda', Icons.directions_bike_rounded, const Color(0xFFBFE3FF)),
              sport('Lari', Icons.directions_run_rounded, AppTheme.lime),
              sport('Yoga', Icons.self_improvement_rounded, const Color(0xFFE4D9FF)),
              sport('Workout', Icons.fitness_center_rounded, const Color(0xFFFFD0D0)),
            ],
          ),
        ]);
      }),
    );
  }

  Future<void> _addManualWater(BuildContext context, HealthController c) async {
    final ctrl = TextEditingController();
    final ml = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Jumlah air'),
        content: TextField(
            controller: ctrl, autofocus: true, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Air (ml)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)), child: const Text('Simpan')),
        ],
      ),
    );
    if (ml != null && ml > 0) await c.addWater(ml);
  }

  Future<void> _addWorkout(BuildContext context, HealthController c, String name) async {
    final ctrl = TextEditingController(text: '20');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(name),
        content: TextField(
            controller: ctrl, autofocus: true, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Durasi (menit)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)), child: const Text('Simpan')),
        ],
      ),
    );
    if (result != null && result > 0) await c.addWorkout(name, result);
  }

  Future<void> _editGoals(BuildContext context, HealthController c) async {
    final water = TextEditingController(text: '${c.waterTarget.value}');
    final workout = TextEditingController(text: '${c.workoutTarget.value}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur target harian'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: water, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Air (ml)')),
          const SizedBox(height: 12),
          TextField(
              controller: workout, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Olahraga (menit)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    // Input kosong atau tidak valid tidak lagi mengembalikan target ke 2000/30;
    // nilai lama dipertahankan.
    final w = int.tryParse(water.text);
    final k = int.tryParse(workout.text);
    await c.saveGoals(
      (w != null && w > 0) ? w : c.waterTarget.value,
      (k != null && k > 0) ? k : c.workoutTarget.value,
    );
  }
}
