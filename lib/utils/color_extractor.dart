import 'package:flutter/material.dart';

import 'constants.dart';

class ColorExtractor {
  const ColorExtractor._();

  static Color fallbackForTitle(String title) {
    final palette = <Color>[
      AppColors.primary,
      const Color(0xFF4FC3F7),
      const Color(0xFFFFB74D),
      const Color(0xFFBA68C8),
      const Color(0xFF81C784),
    ];

    if (title.isEmpty) {
      return AppColors.primary;
    }

    return palette[title.codeUnits.fold<int>(0, (sum, code) => sum + code) %
        palette.length];
  }
}
