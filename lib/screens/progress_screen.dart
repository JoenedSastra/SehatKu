import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';
import '../app/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    return Scaffold(appBar: AppBar(title: const Text('Riwayat & Progress')), body: Obx(() {
      final water = c.entries.where((e) => e.type == 'water').toList();
      final workouts = c.entries.where((e) => e.type == 'workout').toList();
      return ListView(padding: const EdgeInsets.all(18), children: [
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Ringkasan 7 catatan terakhir', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 18), SizedBox(height: 190, child: BarChart(BarChartData(borderData: FlBorderData(show: false), gridData: const FlGridData(show: false), titlesData: const FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))), barGroups: List.generate(7, (i) { final amount = i < water.length ? water[i].amount / 100 : 0.0; return BarChartGroupData(x: i, barRods: [BarChartRodData(toY: amount, width: 22, borderRadius: BorderRadius.circular(11), color: Theme.of(context).colorScheme.primary)]); }))))]))),
        const SizedBox(height: 12), Text('Riwayat aktivitas', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        if (c.entries.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('Riwayat masih kosong. Catatan Anda akan muncul di sini.'))),
        ...c.entries.map((e) => Card(child: ListTile(leading: CircleAvatar(backgroundColor: e.type == 'water' ? AppTheme.water(context) : AppTheme.workout(context), child: Icon(e.type == 'water' ? Icons.water_drop : Icons.directions_run)), title: Text(e.title), subtitle: Text('${e.createdAt.day}/${e.createdAt.month}/${e.createdAt.year}'), trailing: Text('${e.amount.toInt()} ${e.unit}')))),
      const SizedBox(height: 8), Text('Total catatan: ${water.length + workouts.length}', style: const TextStyle(color: Colors.grey)),
    ]);
    }));
  }
}
