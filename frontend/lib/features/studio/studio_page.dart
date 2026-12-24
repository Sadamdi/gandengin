import 'package:flutter/widgets.dart';

import '../../core/widgets/planned_page.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlannedPage(
      title: 'Studio',
      plan: 'Naskah konten, cek klaim, dan video sederhana.',
    );
  }
}
