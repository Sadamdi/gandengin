import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import 'data/approval.dart';

/// Satu-satunya kartu jingga di aplikasi: keputusan yang ditunggu.
class WaitingCard extends StatelessWidget {
  const WaitingCard(this.approval, {super.key});

  final Approval approval;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = context.text.bodyMedium!.copyWith(color: c.onAction);
    // Dibacakan sebagai tombol sendiri, tidak menyatu dengan judul di atasnya.
    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: c.action,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/persetujuan/${approval.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.mail_rounded, size: 20, color: c.onAction),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Menunggu keputusanmu',
                        style: context.text.titleSmall!.copyWith(
                          color: c.onAction,
                        ),
                      ),
                    ),
                    Text(formatWhen(approval.createdAt), style: small),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  approval.subject,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge!.copyWith(color: c.onAction),
                ),
                const SizedBox(height: 2),
                Text(approval.to, style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
