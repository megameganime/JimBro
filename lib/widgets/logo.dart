import 'package:flutter/material.dart';

/// The JimBro logo: a J hanging from a loaded barbell.
class Logo extends StatelessWidget {
  final double size;

  const Logo({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'JimBro logo',
        image: true,
        child: CustomPaint(size: Size.square(size), painter: const LogoPainter()),
      );
}

/// Paints the logo in a square. The app icons are made from this too, see tool/generate_icons.dart.
class LogoPainter extends CustomPainter {
  /// Corner radius of the background as a share of the size, or null for no background.
  final double? corners;

  /// Size of the J and the barbell compared to the logo.
  final double scale;

  /// One color for the J and the barbell instead of the gradient.
  final Color? color;

  const LogoPainter({this.corners = 0.26, this.scale = 1, this.color});

  /// Also in android/app/src/main/res/drawable/ic_launcher_background.xml.
  static const background = Color(0xFF14151F);

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C5CFF), Color(0xFFFF2E7E), Color(0xFFFF8A3D)],
    stops: [0, 0.55, 1],
  );

  // the bar, then the plates, on a grid of 100 x 100
  static const _barbell = [
    Rect.fromLTWH(9, 27.5, 82, 8),
    Rect.fromLTWH(20, 15, 10.5, 33),
    Rect.fromLTWH(69.5, 15, 10.5, 33),
    Rect.fromLTWH(9.5, 21, 7.5, 21),
    Rect.fromLTWH(83, 21, 7.5, 21),
  ];

  static const _j = [
    Offset(42, 31),
    Offset(59, 31),
    Offset(59, 75),
    Offset(47.5, 87),
    Offset(29, 87),
    Offset(18.5, 76.5),
    Offset(18.5, 62),
    Offset(34.5, 62),
    Offset(34.5, 69.5),
    Offset(36.5, 71.5),
    Offset(40, 71.5),
    Offset(42, 69.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (corners case final corners?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * corners)),
        Paint()..color = background,
      );
    }

    var shape = Path()..addPolygon(_j, true);
    for (final part in _barbell) {
      final piece = Path()..addRRect(RRect.fromRectAndRadius(part, const Radius.circular(2)));
      shape = Path.combine(PathOperation.union, shape, piece);
    }
    final paint = Paint();
    if (color case final color?) {
      paint.color = color;
    } else {
      paint.shader = _gradient.createShader(shape.getBounds());
    }

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 100 * 0.84 * scale);
    canvas.translate(-50, -51);
    canvas.drawPath(shape, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LogoPainter old) => old.corners != corners || old.scale != scale || old.color != color;
}
