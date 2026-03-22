import 'package:flutter/material.dart';

extension ColorUtils on Color {
  /// Returns a color with adjusted channels. Use named arguments to change
  /// the alpha (0.0-1.0) or any of the RGB channels. This mirrors the
  /// expected `.withValues(alpha: ...)` usage found across the project.
  Color withValues({double? alpha, int? red, int? green, int? blue}) {
    // Modern Color API uses normalized channel values (.a, .r, .g, .b) in 0.0-1.0.
    final double a = (alpha ?? this.a).clamp(0.0, 1.0);
    final int r = red ?? (this.r * 255.0).round();
    final int g = green ?? (this.g * 255.0).round();
    final int b = blue ?? (this.b * 255.0).round();

    int clampInt(int v) => v < 0 ? 0 : (v > 255 ? 255 : v);

    return Color.fromRGBO(clampInt(r), clampInt(g), clampInt(b), a);
  }
}
