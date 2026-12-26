import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Ilustrasi buatan sendiri. Sumbernya ada di design/ilustrasi.
enum Art {
  kios,
  studio,
  surat,
  komisi,
  putus,
  rak,
  caption,
  dapur,
  kulit,
  olahraga,
  makanan,
  fesyen,
  elektronik,
  rumah,
  bayi,
  buku,
  digital,
  umum;

  String get path => 'assets/ilustrasi/$name.webp';

  /// Kata yang menandai tiap jenis produk. Registri memakai bahasa Inggris,
  /// pengguna menulis dalam bahasa Indonesia.
  static final _words = <Art, RegExp>{
    makanan: _pattern(
      r'makan|minum|sambal|keripik|kue|kopi|teh\b|camilan|jajan|frozen|food|snack|coffee|tea\b|beverage|grocer',
    ),
    dapur: _pattern(
      r'dapur|masak|wajan|panci|bekal|kitchen|cook|pan\b|bakeware',
    ),
    kulit: _pattern(
      r'kulit|skin|kosmetik|rias|makeup|serum|sabun|sampo|parfum|kecantikan|beauty|hair|cosmetic',
    ),
    olahraga: _pattern(
      r'olahraga|lari|sepatu|gym|sepeda|yoga|sport|fitness|run|shoe|health|wellness|supplement',
    ),
    bayi: _pattern(r'bayi|anak|mainan|ibu\b|baby|kid|toy|parent'),
    fesyen: _pattern(
      r'fesyen|fashion|baju|kaus|kaos|tas\b|topi|hijab|celana|jaket|cloth|apparel|bags?\b|jewel',
    ),
    elektronik: _pattern(
      r'elektronik|headphone|earphone|charger|kabel|gawai|gadget|electronic|audio|camera|kamera|phone|hardware',
    ),
    rumah: _pattern(
      r'rumah|kamar|lampu|tanaman|furnitur|dekor|home|garden|furniture|decor|pets?\b',
    ),
    buku: _pattern(
      r'buku|novel|tulis|belajar|kursus|sekolah|book|education|course|learn',
    ),
    digital: _pattern(
      r'aplikasi|perangkat lunak|digital|software|saas|hosting|domain|ai\b|vpn|email|marketing|crm|analytics|developer|web|cloud|finance|crypto|design|seo|automation|productivity|security',
    ),
  };

  static RegExp _pattern(String words) =>
      RegExp('(?:^|[^a-z])(?:$words)', caseSensitive: false);

  /// Gambar untuk satu produk. Kategorinya dibaca lebih dulu karena lebih
  /// jelas daripada namanya.
  static Art forProduct(String category, [String name = '']) {
    for (final text in [category, name]) {
      for (final MapEntry(key: art, value: words) in _words.entries) {
        if (words.hasMatch(text)) return art;
      }
    }
    return umum;
  }
}

class ArtImage extends StatelessWidget {
  const ArtImage(
    this.art, {
    this.width,
    this.height,
    this.alignment = Alignment.center,
    super.key,
  });

  final Art art;
  final double? width, height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    art.path,
    width: width,
    height: height,
    fit: BoxFit.contain,
    alignment: alignment,
    filterQuality: FilterQuality.medium,
    // Hanya memperindah. Artinya selalu ada di teks di dekatnya.
    excludeFromSemantics: true,
  );
}

/// Panggung kecil berisi gambar produk. [heroTag] membuatnya ikut berpindah
/// dari daftar ke halaman detail.
class ProductStage extends StatelessWidget {
  const ProductStage(
    this.art, {
    this.size,
    this.radius = 16,
    this.heroTag,
    super.key,
  });

  final Art art;

  /// Kosongkan untuk mengisi ruang yang ada.
  final double? size;
  final double radius;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final image = ArtImage(art);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size == null ? 12 : size! * 0.05),
      decoration: BoxDecoration(
        color: context.colors.stage,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: heroTag == null ? image : Hero(tag: heroTag!, child: image),
    );
  }
}
