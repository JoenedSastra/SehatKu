import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/health_controller.dart';
import '../app/app_theme.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    const bold = FontWeight.w800;
    return Scaffold(appBar: AppBar(title: const Text('Booking Konsultasi'), actions: [IconButton(onPressed: () => _create(context, c), icon: const Icon(Icons.add))]), body: Obx(() => ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(28)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Butuh saran ahli?', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: bold)),
          const SizedBox(height: 6),
          const Text('Pilih konsultan dan tanggal. Jadwal tersimpan di perangkat dan disinkronkan ke cloud ketika tersedia.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.lime, foregroundColor: AppTheme.ink),
            onPressed: () => _create(context, c), icon: const Icon(Icons.calendar_month), label: const Text('Buat jadwal')),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('Pilih konsultan', style: TextStyle(fontSize: 18, fontWeight: bold)),
      const SizedBox(height: 10),
      for (final k in const {'Konsultan Gizi': Icons.restaurant, 'Konsultan Kebugaran': Icons.fitness_center, 'Konsultan Kesehatan': Icons.medical_services_outlined}.entries)
        Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: AppTheme.workout(context), child: Icon(k.value)),
          title: Text(k.key, style: const TextStyle(fontWeight: bold)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _create(context, c, k.key),
        )),
      const SizedBox(height: 20),
      const Text('Jadwal saya', style: TextStyle(fontSize: 18, fontWeight: bold)),
      const SizedBox(height: 10),
      if (c.bookings.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada jadwal konsultasi.'))),
      for (final b in c.bookings)
        Card(color: AppTheme.water(context), child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(Icons.event_available),
          title: Text('${b['consultant']}', style: const TextStyle(fontWeight: bold)),
          subtitle: Text(_date('${b['date']}')),
          trailing: Chip(label: Text('${b['status']}')),
        )),
    ])));
  }

  String _date(String raw) {
    final d = DateTime.tryParse(raw);
    return d == null ? raw : DateFormat('dd MMM yyyy').format(d);
  }

  Future<void> _create(BuildContext context, HealthController c, [String initial = 'Konsultan Gizi']) async {
    final note = TextEditingController(); DateTime date = DateTime.now().add(const Duration(days: 1)); String consultant = initial;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setState) => AlertDialog(title: const Text('Booking konsultasi'), content: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField<String>(initialValue: consultant, items: const [DropdownMenuItem(value: 'Konsultan Gizi', child: Text('Konsultan Gizi')), DropdownMenuItem(value: 'Konsultan Kebugaran', child: Text('Konsultan Kebugaran')), DropdownMenuItem(value: 'Konsultan Kesehatan', child: Text('Konsultan Kesehatan'))], onChanged: (v) => setState(() => consultant = v ?? consultant)), const SizedBox(height: 12), OutlinedButton.icon(onPressed: () async { final picked = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 180)), initialDate: date); if (picked != null) setState(() => date = picked); }, icon: const Icon(Icons.date_range), label: Text(DateFormat('dd MMM yyyy').format(date))), TextField(controller: note, decoration: const InputDecoration(labelText: 'Catatan / keluhan (opsional)'))]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () async { await c.addBooking(consultant, date, note.text); if (ctx.mounted) Navigator.pop(ctx); }, child: const Text('Simpan'))])));
  }
}
