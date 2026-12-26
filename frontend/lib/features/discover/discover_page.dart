import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_view.dart';
import '../runs/start_run.dart';
import 'data/program.dart';
import 'own_program_sheet.dart';
import 'program_card.dart';

typedef _Shelf = ({List<Program> own, List<Program> found});

/// Dua cara mencari: menyuruh agent, atau menelusuri daftar sendiri.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String _keyword = '';
  String? _category;

  void _search(String keyword) => setState(() {
    _keyword = keyword.trim();
    _category = null;
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text('Cari program', style: context.text.headlineMedium),
        ),
        Expanded(
          child: LiveQuery<_Shelf>(
            queryKey: _keyword,
            placeholder: Skeleton.cards(),
            load: (services) async {
              final (own, found) = await (
                services.programs.own(),
                services.programs.search(_keyword),
              ).wait;
              return (own: own, found: found);
            },
            builder: _buildList,
          ),
        ),
      ],
    ),
  );

  Widget _buildList(
    BuildContext context,
    _Shelf shelf,
    LiveQueryState<_Shelf> query,
  ) {
    final programs = shelf.found;
    final categories = {for (final program in programs) program.category};
    final shown = [
      for (final program in programs)
        if (_category == null || program.category == _category) program,
    ];
    return RefreshIndicator(
      onRefresh: query.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        itemCount: shown.length + 1 + (shown.isEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == 0) return _header(context, shelf.own, categories);
          if (shown.isEmpty) {
            return StateView(
              art: Art.rak,
              mascotSize: 120,
              title: _keyword.isEmpty
                  ? 'Belum ada program'
                  : 'Tidak ada program "$_keyword"',
              message: 'Coba kata lain, atau suruh agent mencarikan.',
              action: _keyword.isEmpty
                  ? null
                  : OutlinedButton(
                      onPressed: () => _search(''),
                      child: const Text('Tampilkan semua'),
                    ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Appear(
              key: ValueKey(shown[index - 1].id),
              index: index - 1,
              child: ProgramCard(shown[index - 1]),
            ),
          );
        },
      ),
    );
  }

  Widget _header(
    BuildContext context,
    List<Program> own,
    Set<String> categories,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _AgentInvite(),
      const SizedBox(height: 14),
      _OwnShelf(own),
      const SizedBox(height: 24),
      _KeywordField(initial: _keyword, onSubmitted: _search),
      if (categories.length > 1) ...[
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              for (final category in [null, ...categories])
                ChoiceChip(
                  label: Text(category ?? 'Semua'),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
    ],
  );
}

class _AgentInvite extends StatelessWidget {
  const _AgentInvite();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.board,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showSheet<void>(
          context,
          (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Mau promosi apa?', style: context.text.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Sebut produk, topik kontenmu, atau penontonmu.',
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: 16),
              const SearchTask(),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suruh agent mencari',
                      style: context.text.titleLarge!.copyWith(
                        color: c.onBoard,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ia membandingkan komisi dan syarat untukmu',
                      style: context.text.bodyMedium!.copyWith(
                        color: c.onBoardMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Mascot(mood: Mood.ready, size: 92, onBoard: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Produk dari etalase pengguna sendiri, dimulai dengan tempat menambahnya.
class _OwnShelf extends StatelessWidget {
  const _OwnShelf(this.programs);

  final List<Program> programs;

  void _add(BuildContext context) =>
      showSheet<bool>(context, (_) => const OwnProgramSheet());

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (programs.isEmpty) {
      return Semantics(
        button: true,
        child: Pressable(
          onTap: () => _add(context),
          color: c.primarySoft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
            child: Row(
              children: [
                const ArtImage(Art.umum, width: 72, height: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tambah produkmu', style: context.text.titleMedium),
                      Text(
                        'Sudah punya etalase? Masukkan barangnya, lalu buat naskahnya.',
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.add_rounded, color: c.primary),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Produkmu', style: context.text.titleLarge)),
            TextButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Tambah'),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final program in programs)
                SizedBox(
                  width: 132,
                  child: Semantics(
                    container: true,
                    button: true,
                    child: Pressable(
                      onTap: () => openProgram(context, program),
                      color: Colors.transparent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 108,
                            child: ProductStage(
                              program.art,
                              radius: 20,
                              heroTag: programHero(program),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  program.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.titleMedium,
                                ),
                                Text(
                                  program.percent == null
                                      ? program.category
                                      : 'Komisi ${program.commissionLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeywordField extends StatefulWidget {
  const _KeywordField({required this.initial, required this.onSubmitted});

  final String initial;
  final ValueChanged<String> onSubmitted;

  @override
  State<_KeywordField> createState() => _KeywordFieldState();
}

class _KeywordFieldState extends State<_KeywordField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void didUpdateWidget(_KeywordField old) {
    super.didUpdateWidget(old);
    if (old.initial != widget.initial) _controller.text = widget.initial;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Telusuri program',
    child: TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        hintText: 'Telusuri nama atau kategori',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: widget.initial.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => widget.onSubmitted(''),
              ),
      ),
    ),
  );
}
