import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Pixel maps  (each string = one row, each character = one pixel)
// ' ' = transparent
// ─────────────────────────────────────────────────────────────────────────────

// HAL — male scientist  (16 cols × 22 rows)
const _halMap = [
  '    HHHHHHHH    ', // 0  hair
  '   HHHHHHHHHH   ', // 1  hair
  '  HHHSSSSSSHHH  ', // 2  hair + face sides
  '  HSSSSSSSSSSSH ', // 3  face
  '  HSgGSSSSgGSSH ', // 4  glasses (g=frame, G=lens)
  '  HSSGgSSGgSSH  ', // 5  glasses lower
  '  HSSSSSSSSSH   ', // 6  face
  '  HSSSrSSrSSSH  ', // 7  cheeks (r=blush)
  '  HSSSsSSSSSH   ', // 8  mouth (s=dark lip)
  '   HHSSSSSHHH   ', // 9  chin
  '   BBWWWWWWBB   ', // 10 collar (B=blue shirt peek)
  '  WWWWWWWWWWWW  ', // 11 coat shoulders
  '  WwWWWWWWWwWW  ', // 12 coat body
  '  WwMWWWWWWwWW  ', // 13 coat + flask
  '  WwMMWWWWwwWW  ', // 14 flask detail
  '  WwWWWWWWWwWW  ', // 15 coat lower
  '   wKKKKKKwwW   ', // 16 waist / belt
  '  KKKKKKKKKKkk  ', // 17 pants
  '  KKkKKKKkKKkk  ', // 18 pants
  '  KKkKKKKkKKkk  ', // 19 pants lower
  '  AAAAAAAAAAaaa  ', // 20 shoes
  '  AAAAAAAAAAAAaa ', // 21 shoes
];

// YKKO — female doctor  (16 cols × 22 rows)
const _ykkoMap = [
  '   nYYYYYYYYn   ', // 0  hair + golden pins (n=pin)
  '  YYYYYYYYYYYYYY ', // 1  hair
  '  YYYSSSSSSYYY   ', // 2  hair + face
  '  YSSSSSSSSSSYY  ', // 3  face
  '  YSeSSSSSSeSYY  ', // 4  eyes (e=pupil)
  '  YSSSSSSSSSSYy  ', // 5  face
  '  YSSsSSSSSSSYy  ', // 6  mouth
  '  YYSSSSSSSSYYy  ', // 7  chin
  '   TWWWWWWWWT    ', // 8  collar (T=teal)
  '  WWWWWWWWWWWWW  ', // 9  coat shoulders
  '  WwWRWWWWWWwWW  ', // 10 coat + red cross (R)
  ' rWWWWWWWWWWWWWr ', // 11 stethoscope (r=gray)
  ' rWwWWWWWWWWwWWr ', // 12 stethoscope
  '  WwWWWWWWWWwWW  ', // 13 coat
  '  TTwKKKKKwwTTT  ', // 14 teal waist band
  '  KKKKKKKKKKKkk  ', // 15 skirt/pants
  '  KKkKKKKkKKKkk  ', // 16
  '  KKkKKKKkKKKkk  ', // 17
  '  AAAAAAAAAAAAAa  ', // 18 shoes
  '  AAAAAAAAAAAAAa  ', // 19 shoes
];

// ─────────────────────────────────────────────────────────────────────────────
// Color palettes
// ─────────────────────────────────────────────────────────────────────────────

const _halColors = <String, Color>{
  'H': Color(0xFF2C1B0E), // dark brown hair
  'S': Color(0xFFF4C6A0), // skin
  'e': Color(0xFF1A1A1A), // eye pupil
  'g': Color(0xFF424242), // glasses frame
  'G': Color(0xFFB3E5FC), // glasses lens
  'r': Color(0xFFEF9A9A), // cheek blush
  's': Color(0xFFB06060), // mouth
  'W': Color(0xFFF8F6EE), // white coat (warm white)
  'w': Color(0xFFDDD8CC), // coat shadow
  'B': Color(0xFF1565C0), // blue shirt
  'K': Color(0xFF37474F), // dark pants
  'k': Color(0xFF263238), // pants shadow
  'A': Color(0xFF212121), // shoes
  'a': Color(0xFF1A1A1A), // shoe shadow
  'M': Color(0xFF66BB6A), // flask body
  'm': Color(0xFF388E3C), // flask detail
};

const _ykkoColors = <String, Color>{
  'Y': Color(0xFF1A1A1A), // black hair
  'y': Color(0xFF2A2A2A), // hair shadow
  'n': Color(0xFFFFAB00), // golden hair pin
  'S': Color(0xFFF4C6A0), // skin
  'e': Color(0xFF1A1A1A), // eye pupil
  'W': Color(0xFFF8F6EE), // white coat
  'w': Color(0xFFDDD8CC), // coat shadow
  'T': Color(0xFF00BCD4), // teal accent
  'R': Color(0xFFE53935), // red cross
  'r': Color(0xFF9E9E9E), // stethoscope
  'K': Color(0xFF37474F), // pants/skirt
  'k': Color(0xFF263238), // shadow
  'A': Color(0xFF212121), // shoes
  'a': Color(0xFF1A1A1A), // shoe shadow
};

// ─────────────────────────────────────────────────────────────────────────────
// Public widget
// ─────────────────────────────────────────────────────────────────────────────

class PixelCharacter extends StatelessWidget {
  final CharacterType type;
  final double size; // rendered width; height = size * (rows/cols)

  const PixelCharacter({
    super.key,
    required this.type,
    this.size = 128,
  });

  @override
  Widget build(BuildContext context) {
    final map = type == CharacterType.hal ? _halMap : _ykkoMap;
    final colors = type == CharacterType.hal ? _halColors : _ykkoColors;
    final cols = map.map((r) => r.length).fold(0, math.max);
    final rows = map.length;
    final height = size * rows / cols;

    return SizedBox(
      width: size,
      height: height,
      child: CustomPaint(
        painter: _PixelPainter(map, colors, cols, rows),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Painter
// ─────────────────────────────────────────────────────────────────────────────

class _PixelPainter extends CustomPainter {
  final List<String> pixels;
  final Map<String, Color> colorMap;
  final int cols;
  final int rows;

  const _PixelPainter(this.pixels, this.colorMap, this.cols, this.rows);

  @override
  void paint(Canvas canvas, Size size) {
    if (rows == 0 || cols == 0) return;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final paint = Paint()..style = PaintingStyle.fill;

    for (int r = 0; r < rows; r++) {
      final row = pixels[r];
      for (int c = 0; c < row.length; c++) {
        final ch = row[c];
        if (ch == ' ') continue;
        final color = colorMap[ch];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(c * cellW, r * cellH, cellW + 0.5, cellH + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelPainter old) =>
      old.pixels != pixels || old.cols != cols;
}
