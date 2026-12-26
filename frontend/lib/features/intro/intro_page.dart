import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/status_bar.dart';
import 'chain_progress.dart';
import 'intro_scenes.dart';

/// Tiga hal yang perlu diketahui sebelum memakai Gandengin. Adegan keduanya
/// bisa dicoba langsung, karena geseran itu yang paling sering dipakai nanti.
class IntroPage extends StatefulWidget {
  const IntroPage({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  static const _scenes = [SearchScene.new, DecideScene.new, ScriptScene.new];

  final _pages = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _isLast => _current == _scenes.length - 1;

  void _next() {
    if (_isLast) return widget.onDone();
    if (context.stillMotion) return _pages.jumpToPage(_current + 1);
    _pages.nextPage(duration: Motion.slow, curve: Motion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final boardHeight = constraints.maxHeight * 0.6;
          return Stack(
            children: [
              // Papannya diam. Hanya isinya yang bergeser.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: boardHeight,
                child: StatusBarStyle(
                  onDark: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.board,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (page) => setState(() => _current = page),
                      children: [
                        for (final (index, scene) in _scenes.indexed)
                          scene(
                            boardHeight: boardHeight,
                            active: index == _current,
                          ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Row(
                        children: [
                          ChainProgress(
                            pages: _pages,
                            count: _scenes.length,
                            current: _current,
                          ),
                          const Spacer(),
                          FilledButton(
                            onPressed: _next,
                            child: Swap(
                              alignment: Alignment.center,
                              child: Text(
                                _isLast ? 'Mulai pakai' : 'Lanjut',
                                key: ValueKey(_isLast),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                right: 8,
                top: MediaQuery.paddingOf(context).top + 4,
                child: TextButton(
                  onPressed: widget.onDone,
                  style: TextButton.styleFrom(foregroundColor: c.onBoard),
                  child: const Text('Lewati'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
