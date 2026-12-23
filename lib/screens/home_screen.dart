import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/app_theme.dart';
import '../controllers/health_controller.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenTracker;
  const HomeScreen({super.key, this.onOpenTracker});

  static const _blue = Color(0xFF7CC8FF);
  static const _orange = Color(0xFFFFB36B);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final water = c.waterTarget.value <= 0 ? 0.0 : (c.waterToday / c.waterTarget.value).clamp(0.0, 1.0);
          final workout = c.workoutTarget.value <= 0 ? 0.0 : (c.workoutToday / c.workoutTarget.value).clamp(0.0, 1.0);
          return RefreshIndicator(
            onRefresh: c.refreshAll,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _header(),
                const SizedBox(height: 16),
                _hero(c, water, workout),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _quick(AppTheme.water(context), '+250 ml', 'Catat minum', () => c.addWater(250))),
                  const SizedBox(width: 12),
                  Expanded(child: _quick(AppTheme.workout(context), '+ Gerak', 'Catat olahraga', onOpenTracker)),
                ]),
                const SizedBox(height: 12),
                const Card(
                  color: AppTheme.lime,
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: EdgeInsets.all(18),
                    textColor: AppTheme.ink,
                    title: Text('Jaga tubuh tetap terhidrasi', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('Minum air secara berkala sepanjang hari. Selingi aktivitas dengan berjalan atau peregangan ringan, dan jangan lupa istirahat cukup.'),
                  ),
                ),
                const SizedBox(height: 12),
                _activity(context, c),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _header() {
    final hour = DateTime.now().hour;
    final greeting = hour < 11 ? 'Selamat pagi' : hour < 15 ? 'Selamat siang' : hour < 18 ? 'Selamat sore' : 'Selamat malam';
    final name = Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.displayName;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$greeting,'),
          Text(name == null || name.isEmpty ? 'Sobat Sehat' : name,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ]),
      ),
      IconButton.filledTonal(
        tooltip: 'Kirim pengingat',
        onPressed: () => NotificationService.instance.showReminder(
            id: 1, title: 'Waktunya sehat!', body: 'Jangan lupa minum air dan bergerak.'),
        icon: const Icon(Icons.notifications_none_rounded),
      ),
    ]);
  }

  Widget _hero(HealthController c, double water, double workout) {
    final total = ((water + workout) * 50).round();
    Widget ring(double size, double value, Color color) => SizedBox.square(
          dimension: size,
          child: CircularProgressIndicator(
              value: value, strokeWidth: 12, strokeCap: StrokeCap.round,
              color: color, backgroundColor: Colors.white12),
        );
    Widget legend(String label, String value, Color color) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(28)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Target hari ini', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        Row(children: [
          Stack(alignment: Alignment.center, children: [
            ring(120, water, _blue),
            ring(84, workout, _orange),
            Text('$total%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ]),
          const SizedBox(width: 24),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              legend('Air minum', '${_formatNumber(c.waterToday)} / ${_formatNumber(c.waterTarget.value)} ml', _blue),
              const SizedBox(height: 14),
              legend('Olahraga', '${c.workoutToday} / ${c.workoutTarget.value} menit', _orange),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _quick(Color color, String title, String subtitle, VoidCallback? onTap) => Card(
        color: color,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text(subtitle, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );

  Widget _activity(BuildContext context, HealthController c) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(children: [
            const ListTile(title: Text('Aktivitas terbaru', style: TextStyle(fontWeight: FontWeight.w800))),
            if (c.entries.isEmpty)
              const ListTile(title: Text('Belum ada aktivitas. Yuk, mulai catat hari ini.')),
            ...c.entries.take(4).map((e) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: e.type == 'water' ? AppTheme.water(context) : AppTheme.workout(context),
                    child: Icon(e.type == 'water' ? Icons.water_drop_rounded : Icons.fitness_center_rounded, size: 20),
                  ),
                  title: Text(e.title),
                  trailing: Text('${e.amount.toInt()} ${e.unit}', style: const TextStyle(fontWeight: FontWeight.w800)),
                )),
          ]),
        ),
      );

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }
}
