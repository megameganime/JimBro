import 'package:flutter/material.dart';

/// The JimBro logo: a barbell that bends into a smile.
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

/// Paints the logo in a square. The app icons are made from this too, see tool/icons.
class LogoPainter extends CustomPainter {
  /// Corner radius of the background as a share of the size, or null for no background.
  final double? corners;

  /// Size of the face compared to the logo.
  final double scale;
  final Color color;

  const LogoPainter({this.corners = 0.26, this.scale = 1, this.color = Colors.white});

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6A48F5), Color(0xFFFF2E7E), Color(0xFFFF8A3D)],
    stops: [0, 0.6, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (corners case final corners?) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(size.width * corners)),
        Paint()..shader = _gradient.createShader(rect),
      );
    }

    // drawn on a 100 x 100 grid
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 100 * scale);
    canvas.translate(-50, -50);
    final fill = Paint()..color = color;

    for (final x in const [39.5, 60.5]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x, 35), width: 9, height: 14), fill);
    }

    // the bar hangs down between the plates
    canvas.drawPath(
      Path()
        ..moveTo(23, 54)
        ..quadraticBezierTo(50, 88, 77, 54),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5,
    );
    for (final (x, width, height) in const [(23.0, 9.5, 34.0), (12.5, 7.5, 21.0)]) {
      for (final center in [Offset(x, 54), Offset(100 - x, 54)]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: width, height: height), const Radius.circular(3.4)),
          fill,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LogoPainter old) => old.corners != corners || old.scale != scale || old.color != color;
}
