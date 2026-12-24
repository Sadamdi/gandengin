import 'package:flutter/widgets.dart';

import '../../core/widgets/planned_page.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlannedPage(
      title: 'Persetujuan',
      plan: 'Email dan aksi lain yang menunggu keputusanmu.',
    );
  }
}
