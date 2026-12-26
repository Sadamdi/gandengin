import 'package:flutter/material.dart' show DateUtils;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const _monthNames = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', //
  'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String formatMonth(DateTime time) =>
    '${_monthNames[time.month - 1]} ${time.year}';

String shortMonth(int month) => _months[month - 1];

/// 1250000 menjadi "1.250.000".
String formatNumber(int value) => value.toString().replaceAllMapped(
  RegExp(r'(?<=\d)(?=(\d{3})+$)'),
  (_) => '.',
);

String formatRupiah(int value) => 'Rp${formatNumber(value)}';

String formatDay(DateTime time, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final days = today.difference(DateUtils.dateOnly(time)).inDays;
  return switch (days) {
    -1 => 'Besok',
    0 => 'Hari ini',
    1 => 'Kemarin',
    _ when time.year == today.year => '${time.day} ${_months[time.month - 1]}',
    _ => '${time.day} ${_months[time.month - 1]} ${time.year}',
  };
}

String formatClock(DateTime time) =>
    '${'${time.hour}'.padLeft(2, '0')}.${'${time.minute}'.padLeft(2, '0')}';

/// Misalnya "Besok pukul 19.00".
String formatSchedule(DateTime time, {DateTime? now}) =>
    '${formatDay(time, now: now)} pukul ${formatClock(time)}';

/// Jam untuk hari ini, tanggal untuk hari lain.
String formatWhen(DateTime time) {
  final day = formatDay(time);
  return day == 'Hari ini' ? formatClock(time) : day;
}
