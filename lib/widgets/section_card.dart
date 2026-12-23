import 'package:flutter/material.dart';
class SectionCard extends StatelessWidget {
  final String title; final String subtitle; final IconData icon; final Widget? trailing; final Widget? child; final Color? color;
  const SectionCard({super.key, required this.title, required this.subtitle, required this.icon, this.trailing, this.child, this.color});
  @override Widget build(BuildContext context) => Card(color: color, margin: const EdgeInsets.only(bottom: 14), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text(subtitle, style: const TextStyle(fontSize: 12))])), if (trailing != null) trailing!]),
    if (child != null) ...[const SizedBox(height: 14), child!],
  ])));
}
