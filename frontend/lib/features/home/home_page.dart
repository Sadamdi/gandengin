import 'package:flutter/widgets.dart';

import '../../core/widgets/planned_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlannedPage(
      title: 'Beranda',
      plan: 'Ringkasan tugas agen dan tenggat terdekat.',
    );
  }
}
