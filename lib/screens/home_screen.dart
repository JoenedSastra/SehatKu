import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/health_controller.dart';
import '../services/notification_service.dart';

/// Palet warna Beranda. Mengikuti tema aktif (terang/gelap), jadi tidak
/// ada lagi warna tetap yang membuat Beranda selalu terang.
class _Pal {
  final bool dark;
  const _Pal(this.dark);

  factory _Pal.of(BuildContext context) =>
      _Pal(Theme.of(context).brightness == Brightness.dark);

  Color get ink => dark ? const Color(0xFFE6F1EC) : const Color(0xFF17352E);
  Color get muted => dark ? const Color(0xFF9DB3AA) : const Color(0xFF71847D);
  Color get canvas => dark ? const Color(0xFF101A17) : const Color(0xFFF4F8F5);
  Color get card => dark ? const Color(0xFF1A2A25) : Colors.white;
  Color get border => dark ? const Color(0xFF263B34) : const Color(0xFFEAF0EC);
  Color get track => dark ? const Color(0xFF263B34) : const Color(0xFFF0F3F1);
  Color get ring => dark ? const Color(0xFF263B34) : const Color(0xFFEAF2ED);
  Color get tipBg => dark ? const Color(0xFF17302A) : const Color(0xFFEAF5EF);
  Color get tipIconBg =>
      dark ? const Color(0xFF22403A) : Colors.white.withOpacity(0.85);
  Color get tipText => dark ? const Color(0xFFA9C2B7) : const Color(0xFF5D756A);
  Color get waterTint => dark ? const Color(0xFF1B3446) : const Color(0xFFE8F4FC);
  Color get workoutTint => dark ? const Color(0xFF3A2C1D) : const Color(0xFFFFF1E4);
  Color get emptyIcon => dark ? const Color(0xFF5E7A6F) : const Color(0xFF9AAFA4);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _green = Color(0xFF16866A);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    final p = _Pal.of(context);

    return Scaffold(
      backgroundColor: p.canvas,
      body: Obx(
        () => RefreshIndicator(
          color: _green,
          onRefresh: c.refreshAll,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              _topBar(context, p),
              const SizedBox(height: 22),
              _welcomeCard(context),
              const SizedBox(height: 22),
              _sectionHeading(p, 'Ringkasan hari ini', 'Pantau kebiasaan sehatmu'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      p: p,
                      title: 'Air minum',
                      value: _formatNumber(c.waterToday),
                      unit: 'ml',
                      target: 'Target ${_formatNumber(c.waterTarget.value)} ml',
                      icon: Icons.water_drop_rounded,
                      color: const Color(0xFF398ED0),
                      tint: p.waterTint,
                      progress: c.waterTarget.value <= 0
                          ? 0
                          : c.waterToday / c.waterTarget.value,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metricCard(
                      p: p,
                      title: 'Olahraga',
                      value: '${c.workoutToday}',
                      unit: 'menit',
                      target: 'Target ${c.workoutTarget.value} menit',
                      icon: Icons.directions_run_rounded,
                      color: const Color(0xFFE18A42),
                      tint: p.workoutTint,
                      progress: c.workoutTarget.value <= 0
                          ? 0
                          : c.workoutToday / c.workoutTarget.value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _sectionHeading(p, 'Target kesehatan', 'Sedikit demi sedikit, jadi lebih baik'),
              const SizedBox(height: 12),
              _targetCard(p, c),
              const SizedBox(height: 22),
              _sectionHeading(p, 'Inspirasi hari ini', 'Tips sederhana untuk tubuh lebih sehat'),
              const SizedBox(height: 12),
              _tipCard(p),
              const SizedBox(height: 22),
              _sectionHeading(p, 'Aktivitas terbaru', 'Catatan kesehatanmu'),
              const SizedBox(height: 12),
              _activityCard(p, c),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, _Pal p) {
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SehatKu',
                style: TextStyle(
                  color: p.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Teman hidup sehatmu',
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Material(
          color: p.card,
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
            icon: Icon(Icons.notifications_none_rounded, color: p.ink),
          ),
        ),
      ],
    );
  }

  // Kartu sambutan memakai gradasi hijau dengan teks putih,
  // sudah terbaca baik di mode terang maupun gelap.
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

  Widget _sectionHeading(_Pal p, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: p.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(color: p.muted, fontSize: 11)),
      ],
    );
  }

  Widget _metricCard({
    required _Pal p,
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
        color: p.card,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: p.border),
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
          Text(title, style: TextStyle(color: p.muted, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(unit, style: TextStyle(color: p.muted, fontSize: 10)),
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
            style: TextStyle(color: p.muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _targetCard(_Pal p, HealthController c) {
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
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pencapaianmu',
                      style: TextStyle(color: p.ink, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(total * 100).round()}% dari target harian',
                      style: TextStyle(color: p.muted, fontSize: 11),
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
                      backgroundColor: p.ring,
                      valueColor: const AlwaysStoppedAnimation<Color>(_green),
                    ),
                    Center(
                      child: Text(
                        '${(total * 100).round()}%',
                        style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _targetLine(p, 'Air minum', '${_formatNumber(c.waterToday)} / ${_formatNumber(c.waterTarget.value)} ml', waterProgress, const Color(0xFF398ED0)),
          const SizedBox(height: 14),
          _targetLine(p, 'Olahraga', '${c.workoutToday} / ${c.workoutTarget.value} menit', workoutProgress, const Color(0xFFE18A42)),
        ],
      ),
    );
  }

  Widget _targetLine(_Pal p, String label, String value, double progress, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w600))),
            Text(value, style: TextStyle(color: p.muted, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: p.track,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _tipCard(_Pal p) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: p.tipBg,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: p.tipIconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.wb_sunny_outlined, color: _green, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jaga tubuh tetap terhidrasi', style: TextStyle(color: p.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(
                  'Minum air secara berkala sepanjang hari. Selingi aktivitas dengan berjalan atau peregangan ringan, dan jangan lupa istirahat cukup.',
                  style: TextStyle(color: p.tipText, fontSize: 11, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityCard(_Pal p, HealthController c) {
    if (c.entries.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: p.border),
        ),
        child: Column(
          children: [
            Icon(Icons.event_note_rounded, color: p.emptyIcon, size: 32),
            const SizedBox(height: 8),
            Text('Belum ada aktivitas', style: TextStyle(color: p.ink, fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 4),
            Text('Yuk, mulai catat air minum atau olahraga hari ini.', textAlign: TextAlign.center, style: TextStyle(color: p.muted, fontSize: 11)),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: p.border),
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
                color: isWater ? p.waterTint : p.workoutTint,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                isWater ? Icons.water_drop_rounded : Icons.fitness_center_rounded,
                color: isWater ? const Color(0xFF398ED0) : const Color(0xFFE18A42),
                size: 19,
              ),
            ),
            title: Text(e.title, style: TextStyle(color: p.ink, fontSize: 12, fontWeight: FontWeight.w700)),
            subtitle: Text(isWater ? 'Asupan cairan' : 'Aktivitas olahraga', style: TextStyle(color: p.muted, fontSize: 10)),
            trailing: Text(
              '${e.amount.toInt()} ${e.unit}',
              style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w700),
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
