import 'package:flutter/widgets.dart';

/// The slanted cut taken from the logotype (mockupy/README.md §2): the top
/// edge starts [cutLeft] in from the left, the bottom edge ends [cutRight]
/// before the right. Button and field: cutRight 14 at 48 px height.
class SlantClipper extends CustomClipper<Path> {
  const SlantClipper({this.cutLeft = 0, this.cutRight = 0});

  final double cutLeft;
  final double cutRight;

  static Path pathFor(Rect r, {double cutLeft = 0, double cutRight = 0}) => Path()
    ..moveTo(r.left + cutLeft, r.top)
    ..lineTo(r.right, r.top)
    ..lineTo(r.right - cutRight, r.bottom)
    ..lineTo(r.left, r.bottom)
    ..close();

  @override
  Path getClip(Size size) => pathFor(Offset.zero & size, cutLeft: cutLeft, cutRight: cutRight);

  @override
  bool shouldReclip(SlantClipper old) => old.cutLeft != cutLeft || old.cutRight != cutRight;
}

/// Keyboard focus ring that follows the slanted shape, [gap] px outside it.
class SlantFocusPainter extends CustomPainter {
  SlantFocusPainter({required this.visible, required this.color, this.cutLeft = 0, this.cutRight = 0, this.gap = 3});

  final bool visible;
  final Color color;
  final double cutLeft, cutRight, gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;
    final r = (Offset.zero & size).inflate(gap);
    final scale = r.height / size.height;
    canvas.drawPath(
      SlantClipper.pathFor(r, cutLeft: cutLeft * scale, cutRight: cutRight * scale),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(SlantFocusPainter old) => old.visible != visible || old.color != color;
}
