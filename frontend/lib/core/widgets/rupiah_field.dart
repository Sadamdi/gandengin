import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../theme/app_colors.dart';

/// Isian rupiah. Titik ribuannya ditambahkan sendiri selama diketik.
class RupiahController extends TextEditingController {
  RupiahController([int? value])
    : super(text: value == null || value == 0 ? '' : formatNumber(value));

  /// 0 kalau kosong.
  int get amount => int.tryParse(text.replaceAll('.', '')) ?? 0;
}

class RupiahField extends StatelessWidget {
  const RupiahField(
    this.controller, {
    this.hint = '50.000',
    this.problem,
    this.onChanged,
    super.key,
  });

  final RupiahController controller;
  final String hint;
  final String? problem;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: const [_ThousandsFormatter()],
    onChanged: (_) => onChanged?.call(controller.amount),
    decoration: InputDecoration(
      hintText: hint,
      errorText: problem,
      prefixIcon: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 6, 0),
        child: Text('Rp', style: context.text.bodyLarge),
      ),
      prefixIconConstraints: const BoxConstraints(),
    ),
  );
}

class _ThousandsFormatter extends TextInputFormatter {
  const _ThousandsFormatter();

  /// Sebelas angka, sama dengan batas server.
  static const _maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > _maxDigits) return oldValue;
    if (digits.isEmpty) return TextEditingValue.empty;
    final text = formatNumber(int.parse(digits));
    // Kursor dihitung dari kanan, jadi tidak lompat saat titiknya bertambah.
    final fromEnd = newValue.text.length - newValue.selection.end;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: (text.length - fromEnd).clamp(0, text.length),
      ),
    );
  }
}
