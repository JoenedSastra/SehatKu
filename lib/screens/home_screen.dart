import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/health_controller.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _green = Color(0xFF16866A);
  static const Color _dark = Color(0xFF17352E);
  static const Color _muted = Color(0xFF71847D);
  static const Color _canvas = Color(0xFFF4F8F5);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HealthController>();

    return Scaffold(
      backgroundColor: _canvas,
      body: Obx(
        () => RefreshIndicator(
          color: _green,
          onRefresh: c.refreshAll,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              _topBar(context),
              const SizedBox(height: 22),
              _welcomeCard(context),
              const SizedBox(height: 22),
              _sectionHeading('Ringkasan hari ini', 'Pantau kebiasaan sehatmu'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      title: 'Air minum',
                      value: _formatNumber(c.waterToday),
                      unit: 'ml',
                      target: 'Target ${_formatNumber(c.waterTarget.value)} ml',
                      icon: Icons.water_drop_rounded,
                      color: const Color(0xFF398ED0),
                      tint: const Color(0xFFE8F4FC),
                      progress: c.waterTarget.value <= 0
                          ? 0
                          : c.waterToday / c.waterTarget.value,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metricCard(
                      title: 'Olahraga',
                      value: '${c.workoutToday}',
                      unit: 'menit',
                      target: 'Target ${c.workoutTarget.value} menit',
                      icon: Icons.directions_run_rounded,
                      color: const Color(0xFFE18A42),
                      tint: const Color(0xFFFFF1E4),
                      progress: c.workoutTarget.value <= 0
                          ? 0
                          : c.workoutToday / c.workoutTarget.value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _sectionHeading('Target kesehatan', 'Sedikit demi sedikit, jadi lebih baik'),
              const SizedBox(height: 12),
              _targetCard(c),
              const SizedBox(height: 22),
              _sectionHeading('Inspirasi hari ini', 'Tips sederhana untuk tubuh lebih sehat'),
              const SizedBox(height: 12),
              _tipCard(),
              const SizedBox(height: 22),
              _sectionHeading('Aktivitas terbaru', 'Catatan kesehatanmu'),
              const SizedBox(height: 12),
              _activityCard(c),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: _green.withOpacity(0.11),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.favorite_rounded, color: _green, size: 25),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SehatKu',
                style: TextStyle(
                  color: _dark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Teman hidup sehatmu',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: IconButton(
            tooltip: 'Kirim pengingat',
            onPressed: () => NotificationService.instance.showReminder(
              id: 1,
              title: 'Waktunya sehat!',
              body: 'Jangan lupa minum air dan bergerak.',
            ),
            icon: const Icon(Icons.notifications_none_rounded, color: _dark),
          ),
        ),
      ],
    );
  }

  Widget _welcomeCard(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 11
        ? 'Selamat pagi'
        : hour < 15
            ? 'Selamat siang'
            : hour < 18
                ? 'Selamat sore'
                : 'Selamat malam';

    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16866A), Color(0xFF35A987)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: _green.withOpacity(0.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -22,
            top: -28,
            child: Icon(
              Icons.spa_rounded,
              size: 142,
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.17),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'HEALTHY LIFESTYLE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                '$greeting! 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Siap menjalani hari yang lebih sehat?\nMulai dari satu kebiasaan kecil hari ini.',
                style: TextStyle(
                  color: Colors.white,
                  height: 1.45,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Konsisten, bukan harus sempurna',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Icon(Icons.arrow_forward_rounded,
                      color: Colors.white.withOpacity(0.9), size: 16),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _dark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
      ],
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String unit,
    required String target,
    required IconData icon,
    required Color color,
    required Color tint,
    required double progress,
  }) {
    final normalized = progress.clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFEAF0EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 39,
            width: 39,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 13),
          Text(title, style: const TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: _dark,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(unit, style: const TextStyle(color: _muted, fontSize: 10)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: normalized,
              minHeight: 6,
              backgroundColor: tint,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            target,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _targetCard(HealthController c) {
    final waterProgress = c.waterTarget.value <= 0
        ? 0.0
        : (c.waterToday / c.waterTarget.value).clamp(0.0, 1.0);
    final workoutProgress = c.workoutTarget.value <= 0
        ? 0.0
        : (c.workoutToday / c.workoutTarget.value).clamp(0.0, 1.0);
    final total = (waterProgress + workoutProgress) / 2;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEAF0EC)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pencapaianmu',
                      style: TextStyle(color: _dark, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(total * 100).round()}% dari target harian',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 54,
                width: 54,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: total,
                      strokeWidth: 6,
                      backgroundColor: const Color(0xFFEAF2ED),
                      valueColor: const AlwaysStoppedAnimation<Color>(_green),
                    ),
                    Center(
                      child: Text(
                        '${(total * 100).round()}%',
                        style: const TextStyle(color: _dark, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _targetLine('Air minum', '${_formatNumber(c.waterToday)} / ${_formatNumber(c.waterTarget.value)} ml', waterProgress, const Color(0xFF398ED0)),
          const SizedBox(height: 14),
          _targetLine('Olahraga', '${c.workoutToday} / ${c.workoutTarget.value} menit', workoutProgress, const Color(0xFFE18A42)),
        ],
      ),
    );
  }

  Widget _targetLine(String label, String value, double progress, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: _dark, fontSize: 11, fontWeight: FontWeight.w600))),
            Text(value, style: const TextStyle(color: _muted, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: const Color(0xFFF0F3F1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _tipCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EF),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.wb_sunny_outlined, color: _green, size: 23),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jaga tubuh tetap terhidrasi', style: TextStyle(color: _dark, fontSize: 13, fontWeight: FontWeight.w800)),
                SizedBox(height: 5),
                Text(
                  'Minum air secara berkala sepanjang hari. Selingi aktivitas dengan berjalan atau peregangan ringan, dan jangan lupa istirahat cukup.',
                  style: TextStyle(color: Color(0xFF5D756A), fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityCard(HealthController c) {
    if (c.entries.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFEAF0EC)),
        ),
        child: const Column(
          children: [
            Icon(Icons.event_note_rounded, color: Color(0xFF9AAFA4), size: 32),
            SizedBox(height: 8),
            Text('Belum ada aktivitas', style: TextStyle(color: _dark, fontWeight: FontWeight.w700, fontSize: 13)),
            SizedBox(height: 4),
            Text('Yuk, mulai catat air minum atau olahraga hari ini.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 11)),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFEAF0EC)),
      ),
      child: Column(
        children: c.entries.take(4).map((e) {
          final isWater = e.type == 'water';
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
            leading: Container(
              height: 39,
              width: 39,
              decoration: BoxDecoration(
                color: isWater ? const Color(0xFFE8F4FC) : const Color(0xFFFFF1E4),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isWater ? Icons.water_drop_rounded : Icons.fitness_center_rounded,
                color: isWater ? const Color(0xFF398ED0) : const Color(0xFFE18A42),
                size: 19,
              ),
            ),
            title: Text(e.title, style: const TextStyle(color: _dark, fontSize: 12, fontWeight: FontWeight.w700)),
            subtitle: Text(isWater ? 'Asupan cairan' : 'Aktivitas olahraga', style: const TextStyle(color: _muted, fontSize: 10)),
            trailing: Text(
              '${e.amount.toInt()} ${e.unit}',
              style: const TextStyle(color: _dark, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }
}
