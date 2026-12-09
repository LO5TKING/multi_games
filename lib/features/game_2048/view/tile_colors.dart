import 'package:flutter/material.dart';

/// Classic 2048 tile background and text color mapping.
class TileColors {
  const TileColors._();

  static const Color boardBackground = Color(0xFFBBADA0);
  static const Color emptyCell = Color(0xFFCDC1B4);
  static const Color darkText = Color(0xFF776E65);
  static const Color lightText = Color(0xFFF9F6F2);

  static const Map<int, Color> _tileBackgrounds = {
    2: Color(0xFFEEE4DA),
    4: Color(0xFFEDE0C8),
    8: Color(0xFFF2B179),
    16: Color(0xFFF59563),
    32: Color(0xFFF67C5F),
    64: Color(0xFFF65E3B),
    128: Color(0xFFEDCF72),
    256: Color(0xFFEDCC61),
    512: Color(0xFFEDC850),
    1024: Color(0xFFEDC53F),
    2048: Color(0xFFEDC22E),
  };

  static Color backgroundFor(int value) {
    if (value == 0) {
      return emptyCell;
    }
    return _tileBackgrounds[value] ?? const Color(0xFF3C3A32);
  }

  static Color textColorFor(int value) {
    return value <= 4 ? darkText : lightText;
  }

  static double fontSizeFor(int value, double tileSize) {
    final digits = value.toString().length;
    if (digits <= 2) return tileSize * 0.44;
    if (digits == 3) return tileSize * 0.36;
    if (digits == 4) return tileSize * 0.29;
    return tileSize * 0.24;
  }
}
