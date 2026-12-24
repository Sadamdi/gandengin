import 'package:flutter/material.dart';

import '../../core/api/api_scope.dart';
import '../../core/widgets/async_view.dart';
import 'data/program.dart';
import 'data/program_repository.dart';

/// Contoh pola fitur: layar, repository, dan model yang tersambung ke API.
/// Tampilannya sengaja polos dan diganti sesuai desain tim.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  late final _repository = ProgramRepository(ApiScope.of(context));
  late Future<List<Program>> _programs = _repository.search('');
  String _keyword = '';

  void _search(String keyword) {
    setState(() {
      _keyword = keyword.trim();
      _programs = _repository.search(_keyword);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Cari produk atau niche',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
          ),
        ),
        Expanded(
          child: AsyncView(
            future: _programs,
            onRetry: () => _search(_keyword),
            isEmpty: (programs) => programs.isEmpty,
            emptyMessage: 'Program tidak ditemukan. Coba kata lain.',
            builder: (context, programs) => ListView.builder(
              itemCount: programs.length,
              itemBuilder: (context, index) => _ProgramTile(programs[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgramTile extends StatelessWidget {
  const _ProgramTile(this.program);

  final Program program;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(program.name),
      subtitle: Text(
        [
          'Komisi: ${program.commissionLabel}',
          program.category,
          if (program.isSample) 'Data contoh',
        ].join(' · '),
      ),
    );
  }
}
