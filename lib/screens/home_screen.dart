import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';
import '../widgets/section_card.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    return Scaffold(appBar: AppBar(title: const Text('SehatKu'), actions: [IconButton(onPressed: () => NotificationService.instance.showReminder(id: 1, title: 'Waktunya sehat!', body: 'Jangan lupa minum air dan bergerak.'), icon: const Icon(Icons.notifications_outlined))]),
      body: Obx(() => RefreshIndicator(onRefresh: c.refreshAll, child: ListView(padding: const EdgeInsets.all(18), children: [
        Text('Halo, tetap semangat! 👋', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const Text('Kebiasaan kecil, perubahan besar.'), const SizedBox(height: 20),
        Row(children: [Expanded(child: _metric('Air minum', '${c.waterToday} ml', Icons.water_drop, '${c.waterTarget} ml')), const SizedBox(width: 12), Expanded(child: _metric('Olahraga', '${c.workoutToday} menit', Icons.directions_run, '${c.workoutTarget} menit'))]),
        const SizedBox(height: 16), SectionCard(title: 'Target kesehatan', subtitle: 'Progress hari ini', icon: Icons.flag_outlined, child: Column(children: [ _progress('Air minum', c.waterToday, c.waterTarget.value), const SizedBox(height: 12), _progress('Olahraga', c.workoutToday, c.workoutTarget.value)])),
        const SectionCard(title: 'Tips hari ini', subtitle: 'Kebiasaan sehat sederhana', icon: Icons.lightbulb_outline, child: Text('Minum air secara berkala sepanjang hari. Sisihkan waktu untuk berjalan atau melakukan peregangan ringan. Tidur cukup membantu pemulihan tubuh.')),
        SectionCard(title: 'Aktivitas terbaru', subtitle: 'Catatan kesehatan Anda', icon: Icons.history, child: c.entries.isEmpty ? const Text('Belum ada aktivitas. Mulai catat air minum atau olahraga Anda.') : Column(children: c.entries.take(4).map((e) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(e.type == 'water' ? Icons.water_drop : Icons.fitness_center), title: Text(e.title), trailing: Text('${e.amount.toInt()} ${e.unit}'))).toList())),
      ]))));
  }
  Widget _metric(String title, String value, IconData icon, String target) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: Colors.teal), const SizedBox(height: 10), Text(title), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('Target $target', style: const TextStyle(fontSize: 11, color: Colors.grey))])));
  Widget _progress(String label, int value, int target) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text('$value / $target')]), const SizedBox(height: 6), LinearProgressIndicator(value: target <= 0 ? 0 : (value / target).clamp(0, 1), minHeight: 8, borderRadius: BorderRadius.circular(8))]);
}
