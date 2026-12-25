typedef Json = Map<String, Object?>;

/// Membaca `{items: [...]}` dari jawaban API.
List<T> readItems<T>(Object? data, T Function(Json json) read) => [
  for (final item in (data! as Json)['items']! as List<Object?>)
    read(item! as Json),
];

DateTime readTime(Object? value) => DateTime.parse(value! as String).toLocal();
