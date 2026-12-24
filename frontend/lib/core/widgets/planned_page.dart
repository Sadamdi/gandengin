import 'package:flutter/material.dart';

/// Penanda layar yang belum dibuat. Hapus pemakaiannya begitu layar asli jadi,
/// supaya fitur rencana tidak terlihat seperti fitur selesai.
class PlannedPage extends StatelessWidget {
  const PlannedPage({required this.title, required this.plan, super.key});

  final String title;
  final String plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: text.headlineMedium),
        const SizedBox(height: 16),
        Text('Belum dibuat', style: text.titleMedium),
        const SizedBox(height: 4),
        Text(plan, style: text.bodyLarge),
      ],
    );
  }
}
