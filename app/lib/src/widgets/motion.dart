import 'package:flutter/widgets.dart';

/// Shows [child] with the same motion as the login form: it fades in
/// quickly while sliding down a little. When [child]'s key changes, the
/// shown one fades out first, then the new one comes in. Still when the
/// system turns animations off.
class PanelSwitcher extends StatefulWidget {
  const PanelSwitcher({super.key, required this.child, this.alignment = Alignment.topLeft});

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  State<PanelSwitcher> createState() => _PanelSwitcherState();
}

class _PanelSwitcherState extends State<PanelSwitcher> with SingleTickerProviderStateMixin {
  static const _in = Duration(milliseconds: 520), _out = Duration(milliseconds: 180);
  static const _curve = Cubic(0.2, 0.8, 0.2, 1);
  late final AnimationController _c = AnimationController(vsync: this, duration: _in, reverseDuration: _out);
  late Widget _shown = widget.child;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void didUpdateWidget(PanelSwitcher old) {
    super.didUpdateWidget(old);
    if (_switching) return; // the newest child is taken when the old one is gone
    if (Widget.canUpdate(_shown, widget.child)) {
      _shown = widget.child;
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown = widget.child;
      return;
    }
    _switching = true;
    _c.reverse().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _switching = false;
        _shown = widget.child;
      });
      _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = _c.value;
        final leaving = _c.status == AnimationStatus.reverse;
        final fade = leaving ? v : Curves.easeOut.transform((v / 0.6).clamp(0.0, 1.0));
        final dy = leaving ? -10 * (1 - v) : -28 * (1 - _curve.transform(v));
        return Opacity(
          opacity: fade,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: IgnorePointer(ignoring: _switching, child: _shown),
    );
  }
}
