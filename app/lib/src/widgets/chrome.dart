import 'package:flutter/material.dart';

import '../theme.dart';
import 'brand.dart';
import 'controls.dart';
import 'icons.dart';

/// Horizontal page padding: clamp(20px, 3.3vw, 64px) from the mockup.
double sidePadding(BuildContext context) => (MediaQuery.sizeOf(context).width * 0.033).clamp(20.0, 64.0);

/// The narrowest layout the panel is drawn for (small phones). A narrower
/// window does not squeeze the interface: the page keeps this width and
/// scrolls sideways.
const double minAppWidth = 360;

class MinAppWidth extends StatefulWidget {
  const MinAppWidth({super.key, required this.child});

  final Widget child;

  @override
  State<MinAppWidth> createState() => _MinAppWidthState();
}

class _MinAppWidthState extends State<MinAppWidth> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth >= minAppWidth) return widget.child;
      final mq = MediaQuery.of(context);
      return Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: minAppWidth,
            height: box.maxHeight,
            child: MediaQuery(
              data: mq.copyWith(size: Size(minAppWidth, mq.size.height)),
              child: widget.child,
            ),
          ),
        ),
      );
    },
  );
}

/// Top bar after login (§4): logo on the left; theme switch, user name and
/// log out on the right.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.userName,
    required this.dark,
    required this.onTheme,
    required this.onLogout,
    this.onHome,
  });

  final String userName;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final VoidCallback onLogout;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final side = sidePadding(context);
    Widget logo = const LogoInline();
    if (onHome != null) {
      logo = Semantics(
        button: true,
        label: 'Menu główne',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(onTap: onHome, child: logo),
        ),
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          logo,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThemeSwitch(dark: dark, onChanged: onTheme),
              const SizedBox(width: 16),
              Text(
                userName,
                style: TextStyle(fontFamily: bodyFont, fontSize: 14, color: p.muted),
              ),
              const SizedBox(width: 8),
              AaIconButton(icon: LineIcon.logout, tooltip: 'Wyloguj', onPressed: onLogout),
            ],
          ),
        ],
      ),
    );
  }
}

/// Menu tile (§4): blue, radius 4, icon at the top, title at the bottom;
/// on hover or focus it rises 4 px and gets a 3 px outline 4 px away.
class MenuTile extends StatefulWidget {
  const MenuTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.compact = false,
    this.warning,
  });

  /// Height of a [compact] tile (phones: one column of bars).
  static const double compactHeight = 88;

  final String title;
  final LineIcon icon;
  final VoidCallback onTap;

  /// A low bar: icon and title in one row instead of a 260 px square.
  final bool compact;

  /// A warning about the module (e.g. an unencrypted connection): shown as
  /// a warning badge in the tile's corner, with this text as its tooltip
  /// and read out by screen readers.
  final String? warning;

  @override
  State<MenuTile> createState() => _MenuTileState();
}

class _MenuTileState extends State<MenuTile> {
  bool _hover = false;
  bool _focus = false;

  Widget _title(double size) => Text(
    widget.title,
    style: TextStyle(fontFamily: display, fontWeight: FontWeight.w700, fontSize: size, height: 1, color: Colors.white),
  );

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final lifted = _hover || _focus;
    const curve = Cubic(0.2, 0.8, 0.2, 1);
    const duration = Duration(milliseconds: 180);
    return Semantics(
      button: true,
      label: widget.warning == null ? widget.title : '${widget.title}. Uwaga: ${widget.warning}',
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedSlide(
            duration: duration,
            curve: curve,
            offset: Offset(0, lifted ? -4 / (widget.compact ? MenuTile.compactHeight : 260) : 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    padding: widget.compact ? const EdgeInsets.symmetric(horizontal: 24) : const EdgeInsets.all(26),
                    decoration: BoxDecoration(color: AaPalette.primary, borderRadius: BorderRadius.circular(4)),
                    child: widget.compact
                        ? Row(
                            children: [
                              LineIconView(widget.icon, size: 34, color: Colors.white, stroke: 1.8),
                              const SizedBox(width: 18),
                              Expanded(child: _title(24)),
                              if (widget.warning != null) const SizedBox(width: 44), // room for the badge
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              LineIconView(widget.icon, size: 40, color: Colors.white, stroke: 1.8),
                              _title(30),
                            ],
                          ),
                  ),
                ),
                if (widget.warning != null)
                  Positioned(
                    top: widget.compact ? 0 : 20,
                    right: 20,
                    child: widget.compact
                        ? SizedBox(
                            height: MenuTile.compactHeight,
                            child: Center(child: _WarningBadge(message: widget.warning!, size: 36)),
                          )
                        : _WarningBadge(message: widget.warning!, size: 44),
                  ),
                // Outline 3 px, 4 px outside the tile; it takes no space.
                Positioned(
                  left: -7,
                  top: -7,
                  right: -7,
                  bottom: -7,
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      duration: duration,
                      curve: curve,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: lifted ? p.sel : p.sel.withValues(alpha: 0), width: 3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Warning badge on a menu tile: a warning-coloured square (radius 4, like
/// the tile) with a white warning sign; the message is its tooltip.
class _WarningBadge extends StatelessWidget {
  const _WarningBadge({required this.message, required this.size});

  final String message;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AaPalette.warning, borderRadius: BorderRadius.circular(4)),
      child: LineIconView(LineIcon.warning, size: size * 0.6, color: Colors.white, stroke: 2),
    ),
  );
}

/// A section of a page: card background, 1 px border, radius 10 (§4),
/// section label in accent capitals.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title.toUpperCase(), style: AaText.section(p))),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

/// Status pill: radius 99, background at ~15 % opacity, text in full colour.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
    child: Text(
      text,
      style: TextStyle(fontFamily: bodyFont, fontWeight: FontWeight.w600, fontSize: 12, color: color),
    ),
  );
}
