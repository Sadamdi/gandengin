import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/rupiah_field.dart';

/// Hitungan kasar komisi. Harga dan jumlahnya diisi pengguna, jadi tidak ada
/// angka penjualan yang dikarang.
class EarningEstimate extends StatefulWidget {
  const EarningEstimate({
    required this.percent,
    required this.label,
    super.key,
  });

  final double percent;
  final String label;

  @override
  State<EarningEstimate> createState() => _EarningEstimateState();
}

class _EarningEstimateState extends State<EarningEstimate> {
  final _price = RupiahController(100000);
  double _sold = 10;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.text;
    final sold = _sold.round();
    final total = (_price.amount * sold * widget.percent / 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Kira-kira dapat berapa?', style: text.titleLarge),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Harga barangnya', style: text.titleSmall)),
            SizedBox(
              width: 168,
              child: Semantics(
                label: 'Harga barang',
                child: RupiahField(_price, onChanged: (_) => setState(() {})),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Kalau laku', style: text.titleSmall)),
            Text('$sold barang', style: text.titleMedium),
          ],
        ),
        Slider(
          value: _sold,
          min: 1,
          max: 100,
          divisions: 99,
          semanticFormatterCallback: (value) => '${value.round()} barang',
          onChanged: (value) => setState(() => _sold = value),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(end: total.toDouble()),
          duration: context.stillMotion ? Duration.zero : Motion.standard,
          curve: Motion.curve,
          builder: (context, value, _) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(value.round()),
              semanticsLabel: formatRupiah(total),
              style: text.headlineMedium!.copyWith(
                color: c.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        Text(
          '${widget.label} dari $sold barang, sebelum potongan apa pun.',
          style: text.bodyMedium,
        ),
      ],
    );
  }
}
