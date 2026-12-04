import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';
import '../widgets/section_card.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    return Scaffold(appBar: AppBar(title: const Text('Tracker Harian')), body: Obx(() => ListView(padding: const EdgeInsets.all(18), children: [
      SectionCard(title: 'Tracker air minum', subtitle: 'Catat konsumsi air dalam mililiter', icon: Icons.water_drop, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('${c.waterToday} ml / ${c.waterTarget} ml', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)), const SizedBox(height: 12), Wrap(spacing: 8, children: [250, 500, 750].map((ml) => ActionChip(label: Text('+$ml ml'), onPressed: () => c.addWater(ml))).toList())])),
      SectionCard(title: 'Tracker olahraga', subtitle: 'Tambahkan durasi aktivitas', icon: Icons.fitness_center, child: Wrap(spacing: 8, runSpacing: 8, children: ['Jalan kaki', 'Bersepeda', 'Lari', 'Yoga', 'Workout'].map((name) => ActionChip(label: Text(name), onPressed: () => _addWorkout(context, c, name))).toList())),
      SectionCard(title: 'Target harian', subtitle: 'Atur target kebiasaan sehat', icon: Icons.flag, child: Column(children: [ListTile(title: const Text('Target air (ml)'), subtitle: Text('${c.waterTarget} ml'), trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => _editGoals(context, c))), ListTile(title: const Text('Target olahraga (menit)'), subtitle: Text('${c.workoutTarget} menit'), trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () => _editGoals(context, c))) ])),
    ])));
  }
  Future<void> _addWorkout(BuildContext context, HealthController c, String name) async {
    final ctrl = TextEditingController(text: '20');
    final result = await showDialog<int>(context: context, builder: (_) => AlertDialog(title: Text(name), content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Durasi (menit)')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(ctrl.text)), child: const Text('Simpan'))]));
    if (result != null && result > 0) await c.addWorkout(name, result);
  }
  Future<void> _editGoals(BuildContext context, HealthController c) async {
    final water = TextEditingController(text: '${c.waterTarget}'); final workout = TextEditingController(text: '${c.workoutTarget}');
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Atur target harian'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: water, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Air (ml)')), TextField(controller: workout, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Olahraga (menit)'))]), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan'))]));
    if (ok == true) await c.saveGoals(int.tryParse(water.text) ?? 2000, int.tryParse(workout.text) ?? 30);
  }
}
