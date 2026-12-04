import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/health_controller.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});
  @override Widget build(BuildContext context) {
    final c = Get.find<HealthController>();
    return Scaffold(appBar: AppBar(title: const Text('Booking Konsultasi'), actions: [IconButton(onPressed: () => _create(context, c), icon: const Icon(Icons.add))]), body: Obx(() => ListView(padding: const EdgeInsets.all(18), children: [
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Konsultasi sederhana', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 8), const Text('Pilih konsultan dan tanggal yang Anda inginkan. Booking tersimpan di perangkat dan disinkronkan ke cloud ketika tersedia.'), const SizedBox(height: 12), FilledButton.icon(onPressed: () => _create(context, c), icon: const Icon(Icons.calendar_month), label: const Text('Buat jadwal'))]))),
      const SizedBox(height: 12), Text('Jadwal saya', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      if (c.bookings.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('Belum ada jadwal konsultasi.')),
      ...c.bookings.map((b) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.medical_services_outlined)), title: Text('${b['consultant']}'), subtitle: Text('${b['date']}'), trailing: Text('${b['status']}')))),
    ])));
  }
  Future<void> _create(BuildContext context, HealthController c) async {
    final note = TextEditingController(); DateTime date = DateTime.now().add(const Duration(days: 1)); String consultant = 'Konsultan Gizi';
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setState) => AlertDialog(title: const Text('Booking konsultasi'), content: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField<String>(initialValue: consultant, items: const [DropdownMenuItem(value: 'Konsultan Gizi', child: Text('Konsultan Gizi')), DropdownMenuItem(value: 'Konsultan Kebugaran', child: Text('Konsultan Kebugaran')), DropdownMenuItem(value: 'Konsultan Kesehatan', child: Text('Konsultan Kesehatan'))], onChanged: (v) => setState(() => consultant = v ?? consultant)), const SizedBox(height: 12), OutlinedButton.icon(onPressed: () async { final picked = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 180)), initialDate: date); if (picked != null) setState(() => date = picked); }, icon: const Icon(Icons.date_range), label: Text(DateFormat('dd MMM yyyy').format(date))), TextField(controller: note, decoration: const InputDecoration(labelText: 'Catatan / keluhan (opsional)'))]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () async { await c.addBooking(consultant, date, note.text); if (ctx.mounted) Navigator.pop(ctx); }, child: const Text('Simpan'))])));
  }
}
