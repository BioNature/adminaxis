import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'shapes.dart';

/// The single-colour sygnet (ui-design-system.md §5), drawn from the same
/// geometry as the SVG (viewBox 32 32 140 140).
class Sygnet extends StatelessWidget {
  const Sygnet({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _SygnetPainter(color)),
  );
}

class _SygnetPainter extends CustomPainter {
  _SygnetPainter(this.color);

  final Color color;
  static const _node = Offset(76.56, 115.4);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 140);
    canvas.translate(-32, -32);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;

    canvas.drawCircle(const Offset(110, 96), 56, stroke..strokeWidth = 5.2);

    // The two axes, with a hole around the node (the SVG mask).
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 200, 200), Paint());
    final axis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.8
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawPath(
      Path()
        ..moveTo(117, 158)
        ..cubicTo(109, 167, 90.5, 165, 81.5, 141)
        ..cubicTo(78.62, 133.32, 76.81, 124.72, 76.56, 115.4)
        ..cubicTo(76.07, 95.88, 82.64, 73.44, 101, 51),
      axis,
    );
    canvas.drawPath(
      Path()
        ..moveTo(48, 84)
        ..cubicTo(39, 89, 38, 100, 58, 110)
        ..cubicTo(63.14, 112.57, 69.47, 114.41, 76.56, 115.4)
        ..cubicTo(97.01, 117.83, 123.71, 112.32, 146, 93),
      axis,
    );
    canvas.drawCircle(_node, 7.5, Paint()..blendMode = BlendMode.clear);
    canvas.restore();

    final fill = Paint()..color = color;
    for (final (at, deg) in [(const Offset(101, 51), -50.7), (const Offset(146, 93), -40.9)]) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(deg * math.pi / 180);
      canvas.drawPath(
        Path()
          ..moveTo(13, 0)
          ..lineTo(-7, -8.5)
          ..lineTo(-3, 0)
          ..lineTo(-7, 8.5)
          ..close(),
        fill,
      );
      canvas.restore();
    }
    canvas.drawCircle(_node, 7.5, stroke..strokeWidth = 3.2);
    canvas.drawCircle(_node, 2.8, fill);
  }

  @override
  bool shouldRepaint(_SygnetPainter old) => old.color != color;
}

/// Logo V3 for the login screen: sygnet 56 + ADMIN over AXIS.
class LogoStacked extends StatelessWidget {
  const LogoStacked({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Semantics(
      label: 'AdminAxis',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Sygnet(size: 56, color: p.acc),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ADMIN',
                style: TextStyle(
                  fontFamily: display,
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                  letterSpacing: 1,
                  height: 1,
                  color: p.head,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'AXIS',
                style: TextStyle(
                  fontFamily: bodyFont,
                  fontWeight: FontWeight.w200,
                  fontSize: 15,
                  letterSpacing: 5,
                  height: 1,
                  color: p.acc,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Logo for the top bar: sygnet 36 + ADMINAXIS in one line.
class LogoInline extends StatelessWidget {
  const LogoInline({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Semantics(
      label: 'AdminAxis',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Sygnet(size: 36, color: p.acc),
          const SizedBox(width: 12),
          Text.rich(
            TextSpan(
              text: 'ADMIN',
              style: TextStyle(
                fontFamily: display,
                fontWeight: FontWeight.w700,
                fontSize: 22,
                letterSpacing: 1,
                color: p.head,
              ),
              children: [
                TextSpan(
                  text: 'AXIS',
                  style: TextStyle(fontFamily: bodyFont, fontWeight: FontWeight.w200, letterSpacing: 3, color: p.acc),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Accent bar 48×6 above a heading.
class AccentBar extends StatelessWidget {
  const AccentBar({super.key});

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const SlantClipper(cutRight: 6),
    child: Container(width: 48, height: 6, color: AaTheme.of(context).acc),
  );
}

/// Four decorative stripes on the right of the login screen. They slide in
/// once, when the screen appears (not on a theme change).
///
/// All four are one length, cut on both ends; their left ends are staggered
/// and the rest runs past the right edge of the screen, so the right cuts
/// come into view only when the stripes fly out to the left.
class Stripes extends StatefulWidget {
  const Stripes({super.key, this.delay = Duration.zero, this.leaving = false, this.onLeft});

  /// Wait before sliding in (the entry form arrives first).
  final Duration delay;

  /// Fly out to the left, top stripe first, then call [onLeft].
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<Stripes> createState() => _StripesState();
}

class _StripesState extends State<Stripes> with TickerProviderStateMixin {
  // In: 900 ms each, delays 0 / 110 / 220 / 330 ms (mockupy/README.md §3).
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 1230));
  // Out: 650 ms each, same delays, accelerating to the left.
  late final AnimationController _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 980));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted && !widget.leaving) _in.forward();
    });
    if (widget.leaving) _leave();
  }

  @override
  void didUpdateWidget(Stripes old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) _leave();
  }

  Future<void> _leave() async {
    await _out.forward();
    widget.onLeft?.call();
  }

  @override
  void dispose() {
    _in.dispose();
    _out.dispose();
    super.dispose();
  }

  static double _stage(double v, int i, int each, int total) {
    final start = i * 110 / total, end = start + each / total;
    return ((v - start) / (end - start)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    const widths = [1.0, 0.84, 0.68, 0.52]; // visible part of the box width
    const cut = 54.0;
    const curve = Cubic(0.2, 0.8, 0.2, 1);
    final screen = MediaQuery.sizeOf(context).width;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          // Long enough for the top stripe's right cut to start past the edge.
          final length = box.maxWidth + cut + 24;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(height: 22),
                AnimatedBuilder(
                  animation: Listenable.merge([_in, _out]),
                  builder: (context, child) {
                    final t = curve.transform(_stage(_in.value, i, 900, 1230));
                    final o = Curves.easeInCubic.transform(_stage(_out.value, i, 650, 980));
                    return Opacity(
                      opacity: t * (1 - Curves.easeIn.transform(o)),
                      child: Transform.translate(offset: Offset(80 * (1 - t) - (screen + length) * o, 0), child: child),
                    );
                  },
                  child: SizedBox(
                    width: box.maxWidth,
                    height: cut,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: box.maxWidth * (1 - widths[i]),
                          top: 0,
                          width: length,
                          height: cut,
                          child: ClipPath(
                            clipper: const SlantClipper(cutLeft: cut, cutRight: cut),
                            child: ColoredBox(color: p.stripes[i]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
