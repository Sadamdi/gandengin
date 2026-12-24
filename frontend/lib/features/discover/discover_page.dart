import 'package:flutter/widgets.dart';

import '../../core/widgets/planned_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlannedPage(
      title: 'Cari produk',
      plan: 'Pencarian program afiliasi yang cocok dengan niche.',
    );
  }
}
