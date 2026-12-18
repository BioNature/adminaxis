import 'package:flutter/widgets.dart';

/// Thin outline icons in the style of the mockup (24×24 grid, round caps).
enum LineIcon { user, users, logout, back, forward, refresh, check, chevronDown }

class LineIconView extends StatelessWidget {
  const LineIconView(this.icon, {super.key, required this.size, required this.color, this.stroke = 2});

  final LineIcon icon;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LineIconPainter(icon, color, stroke));
}

class _LineIconPainter extends CustomPainter {
  _LineIconPainter(this.icon, this.color, this.stroke);

  final LineIcon icon;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    const r2 = Radius.circular(2), r4 = Radius.circular(4);
    switch (icon) {
      case LineIcon.user:
        canvas.drawCircle(const Offset(12, 7), 4, p);
        canvas.drawPath(
          Path()
            ..moveTo(19, 21)
            ..lineTo(19, 19)
            ..arcToPoint(const Offset(15, 15), radius: r4, clockwise: false)
            ..lineTo(9, 15)
            ..arcToPoint(const Offset(5, 19), radius: r4, clockwise: false)
            ..lineTo(5, 21),
          p,
        );
      case LineIcon.users: // the mockup's "Użytkownicy" tile
        canvas.drawCircle(const Offset(9, 8), 4, p);
        canvas.drawPath(
          Path()
            ..moveTo(2, 21)
            ..lineTo(2, 20)
            ..arcToPoint(const Offset(8, 14), radius: const Radius.circular(6))
            ..lineTo(10, 14)
            ..arcToPoint(const Offset(16, 20), radius: const Radius.circular(6))
            ..lineTo(16, 21)
            ..moveTo(16, 4)
            ..arcToPoint(const Offset(16, 12), radius: r4)
            ..moveTo(22, 21)
            ..lineTo(22, 20)
            ..arcToPoint(const Offset(18, 14.3), radius: const Radius.circular(6), clockwise: false),
          p,
        );
      case LineIcon.chevronDown:
        canvas.drawPath(
          Path()
            ..moveTo(6, 9)
            ..lineTo(12, 15)
            ..lineTo(18, 9),
          p,
        );
      case LineIcon.check:
        canvas.drawPath(
          Path()
            ..moveTo(5, 12.5)
            ..lineTo(10, 17.5)
            ..lineTo(19.5, 7),
          p,
        );
      case LineIcon.logout:
        canvas.drawPath(
          Path()
            ..moveTo(9, 21)
            ..lineTo(5, 21)
            ..arcToPoint(const Offset(3, 19), radius: r2)
            ..lineTo(3, 5)
            ..arcToPoint(const Offset(5, 3), radius: r2)
            ..lineTo(9, 3),
          p,
        );
        canvas.drawPath(
          Path()
            ..moveTo(16, 17)
            ..lineTo(21, 12)
            ..lineTo(16, 7)
            ..moveTo(21, 12)
            ..lineTo(9, 12),
          p,
        );
      case LineIcon.back:
        canvas.drawPath(
          Path()
            ..moveTo(12, 19)
            ..lineTo(5, 12)
            ..lineTo(12, 5)
            ..moveTo(19, 12)
            ..lineTo(5, 12),
          p,
        );
      case LineIcon.forward:
        canvas.drawPath(
          Path()
            ..moveTo(12, 5)
            ..lineTo(19, 12)
            ..lineTo(12, 19)
            ..moveTo(5, 12)
            ..lineTo(19, 12),
          p,
        );
      case LineIcon.refresh:
        canvas.drawPath(
          Path()
            ..moveTo(21, 12)
            ..arcToPoint(const Offset(12, 3), radius: const Radius.circular(9), largeArc: true)
            ..cubicTo(14.52, 3, 16.93, 4, 18.74, 5.74)
            ..lineTo(21, 8)
            ..moveTo(21, 3)
            ..lineTo(21, 8)
            ..lineTo(16, 8),
          p,
        );
    }
  }

  @override
  bool shouldRepaint(_LineIconPainter old) => old.icon != icon || old.color != color || old.stroke != stroke;
}
