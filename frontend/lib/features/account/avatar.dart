import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';

String initialOf(String? name) => name == null || name.trim().isEmpty
    ? '?'
    : name.trim().characters.first.toUpperCase();

/// Pintu ke halaman Akun, berisi huruf depan nama pengguna.
class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final session = AppScope.of(context).session;
    return Semantics(
      container: true,
      button: true,
      label: 'Akun',
      child: Tooltip(
        message: 'Akun',
        child: InkWell(
          onTap: () => context.push('/akun'),
          borderRadius: BorderRadius.circular(14),
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.boardInner,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListenableBuilder(
                  listenable: session,
                  builder: (context, _) => ExcludeSemantics(
                    child: Text(
                      initialOf(session.user?.name),
                      style: context.text.titleMedium!.copyWith(
                        color: c.onBoard,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
