import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'appear.dart';
import 'motion.dart';

enum LinkState { done, active, failed, idle }

class ChainStep {
  const ChainStep({
    required this.title,
    required this.state,
    this.detail,
    this.tool,
  });

  final String title;
  final LinkState state;
  final String? detail;
  final String? tool;
}

/// Langkah agent sebagai mata rantai. Langkah selesai tersambung ke berikutnya.
class StepChain extends StatelessWidget {
  const StepChain({required this.steps, super.key});

  final List<ChainStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, step) in steps.indexed)
        // Langkah baru masuk saat server menambahkannya.
        Appear(
          key: ValueKey(index),
          index: 0,
          child: _LinkRow(step: step, isLast: index == steps.length - 1),
        ),
    ],
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.step, required this.isLast});

  final ChainStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final done = step.state == LinkState.done;
    final status = switch (step.state) {
      LinkState.done => 'selesai',
      LinkState.active => 'sedang berjalan',
      LinkState.failed => 'gagal',
      LinkState.idle => 'belum mulai',
    };
    return MergeSemantics(
      child: Semantics(
        label: status,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    _Link(state: step.state),
                    if (!isLast) Expanded(child: _Connector(joined: done)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.title, style: context.text.titleMedium),
                      if (step.detail case final detail?)
                        Text(detail, style: context.text.bodyMedium),
                      if (step.tool case final tool?)
                        Text('Alat: $tool', style: context.text.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Batang penyambung. Hijaunya mengalir turun begitu langkahnya selesai.
class _Connector extends StatelessWidget {
  const _Connector({required this.joined});

  final bool joined;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 6,
      margin: const EdgeInsets.symmetric(vertical: 1),
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(3),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: joined ? 1 : 0),
        duration: context.stillMotion ? Duration.zero : Motion.slow,
        curve: Motion.curve,
        builder: (context, value, child) => Transform.scale(
          scaleY: value,
          alignment: Alignment.topCenter,
          child: child,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(3),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.state});

  final LinkState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget circle(Color color, IconData icon, Color iconColor) => Container(
      key: ValueKey(state),
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: iconColor),
    );
    return SizedBox.square(
      dimension: 32,
      child: AnimatedSwitcher(
        duration: context.stillMotion ? Duration.zero : Motion.standard,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: switch (state) {
          LinkState.done => Pop(
            key: ValueKey(state),
            from: 0.4,
            child: circle(c.primary, Icons.check_rounded, c.onPrimary),
          ),
          LinkState.failed => circle(
            c.danger,
            Icons.close_rounded,
            c.background,
          ),
          LinkState.active => Padding(
            key: ValueKey(state),
            padding: const EdgeInsets.all(3),
            child: CircularProgressIndicator(
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: c.primarySoft,
              value: context.stillMotion ? 0.3 : null,
            ),
          ),
          LinkState.idle => Container(
            key: ValueKey(state),
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.line, width: 4),
            ),
          ),
        },
      ),
    );
  }
}
