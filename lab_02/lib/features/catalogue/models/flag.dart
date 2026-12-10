/// The `flags` object of a country. A nested object with its own fromJson (R13).
final class Flag {
  const Flag({required this.pngUrl, this.alt});

  factory Flag.fromJson(Map<String, Object?> json) => Flag(
        pngUrl: json['png'] as String,
        alt: json['alt'] as String?,
      );

  final String pngUrl;
  final String? alt;

  Map<String, Object?> toJson() => {'png': pngUrl, 'alt': alt};
}
