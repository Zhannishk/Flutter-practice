import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';

/// The nested object of a product (R13): parsed by its own fromJson.
@immutable
class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  /// R14: numbers come as num (the server may send 23 or 23.17) → toDouble().
  factory Dimensions.fromJson(Map<String, dynamic> json) => Dimensions(
        width: json.read<num>('width').toDouble(),
        height: json.read<num>('height').toDouble(),
        depth: json.read<num>('depth').toDouble(),
      );

  final double width;
  final double height;
  final double depth;

  /// R16: derived value lives in the model, not in build().
  String get label =>
      '${width.toStringAsFixed(1)} × ${height.toStringAsFixed(1)} × '
      '${depth.toStringAsFixed(1)} cm';

  Map<String, dynamic> toJson() =>
      {'width': width, 'height': height, 'depth': depth};

  Dimensions copyWith({double? width, double? height, double? depth}) =>
      Dimensions(
        width: width ?? this.width,
        height: height ?? this.height,
        depth: depth ?? this.depth,
      );

  @override
  bool operator ==(Object other) =>
      other is Dimensions &&
      other.width == width &&
      other.height == height &&
      other.depth == depth;

  @override
  int get hashCode => Object.hash(width, height, depth);
}
