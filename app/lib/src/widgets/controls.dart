import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'icons.dart';
import 'shapes.dart';

/// Text field from the mockup (§3 "Pole tekstowe"): label above, slanted
/// right end, outline on the left, top and bottom fading out towards the
/// cut, no colour change on hover or focus.
class AaField extends StatelessWidget {
  const AaField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
    this.autofocus = false,
    this.autofillHints,
    this.onSubmitted,
    this.focusNode,
    this.textInputAction,
    this.keyboardType,
    this.maxLength,
    this.enabled = true,
    this.help,
    this.hint,
    this.error = false,
  });

  /// Short hint under the field, e.g. an example value.
  final String? help;

  /// Grey text in the empty field: what is used when it stays empty (e.g.
  /// a value AdminAxis fills in itself).
  final String? hint;

  /// The field must be filled in (or corrected): red outline.
  final bool error;

  final String label;
  final TextEditingController controller;
  final bool obscure;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AaText.label(p)),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: ClipPath(
            clipper: const SlantClipper(cutRight: 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    error ? AaPalette.err : AaPalette.fieldOutline,
                    error ? AaPalette.err : AaPalette.fieldOutline,
                    p.field,
                  ],
                  stops: const [0, 0.62, 1],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(1, 1, 0, 1),
                child: ClipPath(
                  clipper: const SlantClipper(cutRight: 13.4),
                  child: ColoredBox(
                    color: p.field,
                    child: Center(
                      child: Semantics(
                        label: label,
                        child: TextField(
                          controller: controller,
                          focusNode: focusNode,
                          enabled: enabled,
                          obscureText: obscure,
                          autofocus: autofocus,
                          autofillHints: autofillHints,
                          onSubmitted: onSubmitted,
                          textInputAction: textInputAction,
                          keyboardType: keyboardType,
                          inputFormatters: [if (maxLength != null) LengthLimitingTextInputFormatter(maxLength)],
                          autocorrect: false,
                          enableSuggestions: false,
                          style: TextStyle(fontFamily: bodyFont, fontSize: 15, color: p.ftext),
                          cursorColor: p.acc,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            hintText: hint,
                            hintStyle: const TextStyle(
                              fontFamily: bodyFont,
                              fontSize: 15,
                              color: AaPalette.placeholder,
                            ),
                            contentPadding: const EdgeInsets.fromLTRB(13, 0, 28, 0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (help != null) ...[const SizedBox(height: 6), Text(help!, style: AaText.label(p).copyWith(fontSize: 12))],
      ],
    );
  }
}

enum AaButtonKind { primary, secondary }

/// Button with the slanted right end. Primary: #2563EB, hover #1D4ED8
/// (150 ms), white Chakra Petch 700 capitals aligned left (§3).
///
/// The left edge is straight when the button starts a line; next to a field
/// or another button it starts with the cut ([leadingCut]), parallel to the
/// neighbour's (owner's decision, 21.12.2026). [AaButtonBar] decides it.
class AaButton extends StatefulWidget {
  const AaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AaButtonKind.primary,
    this.busy = false,
    this.busyLabel,
    this.expand = false,
    this.compact = false,
    this.leadingCut = false,
  });

  /// Horizontal gap between the parallel cuts of neighbours.
  static double gapFor(bool compact) => compact ? 6 : 8;

  /// How far a button starting with the cut moves left under its
  /// neighbour's cut, so the gap between the two slants is [gapFor].
  static double overlapFor(bool compact) => cutFor(compact) - gapFor(compact);

  static double cutFor(bool compact) => compact ? 10.5 : 14;

  final String label;
  final VoidCallback? onPressed;
  final AaButtonKind kind;
  final bool busy;
  final String? busyLabel;
  final bool expand;
  final bool compact;
  final bool leadingCut;

  String get shownText => busy ? (busyLabel ?? label) : label;

  EdgeInsets get _padding {
    final base = compact ? 14.0 : 20.0;
    return EdgeInsets.only(left: leadingCut ? base + cutFor(compact) / 2 : base, right: compact ? 26 : 34);
  }

  TextStyle _style(Color fg) => AaText.button(fg).copyWith(fontSize: compact ? 12 : 14);

  /// The width the button takes (not [expand]ed), for laying out a bar.
  double naturalWidth(TextScaler scaler, {bool? leadingCut}) {
    final b = leadingCut == null || leadingCut == this.leadingCut
        ? this
        : AaButton(
            label: label,
            onPressed: onPressed,
            busy: busy,
            busyLabel: busyLabel,
            compact: compact,
            leadingCut: leadingCut,
          );
    final tp = TextPainter(
      text: TextSpan(text: b.shownText.toUpperCase(), style: b._style(Colors.white)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final w = tp.width + b._padding.horizontal;
    tp.dispose();
    return w.ceilToDouble();
  }

  AaButton _withLeadingCut(bool v) => v == leadingCut
      ? this
      : AaButton(
          key: key,
          label: label,
          onPressed: onPressed,
          kind: kind,
          busy: busy,
          busyLabel: busyLabel,
          expand: expand,
          compact: compact,
          leadingCut: v,
        );

  @override
  State<AaButton> createState() => _AaButtonState();
}

/// A row of buttons that wraps like [Wrap]: the first button of each line
/// has a straight left edge, the next ones start with the cut, tucked under
/// the previous button's cut. [leadingCut]: the bar follows a cut element
/// (e.g. a field) on the same line, so its first button starts cut too.
class AaButtonBar extends StatelessWidget {
  const AaButtonBar({super.key, required this.children, this.runSpacing = 12, this.leadingCut = false});

  final List<AaButton> children;
  final double runSpacing;
  final bool leadingCut;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Each line: (button, left, width).
        final lines = <List<(AaButton, double, double)>>[];
        var x = 0.0;
        for (final b in children) {
          if (lines.isNotEmpty) {
            final w = b.naturalWidth(scaler, leadingCut: true);
            final at = x - AaButton.overlapFor(b.compact);
            if (at + w <= box.maxWidth) {
              lines.last.add((b._withLeadingCut(true), at, w));
              x = at + w;
              continue;
            }
          }
          final cut = lines.isEmpty && leadingCut;
          final w = math.min(b.naturalWidth(scaler, leadingCut: cut), box.maxWidth);
          lines.add([(b._withLeadingCut(cut), 0, w)]);
          x = w;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, line) in lines.indexed) ...[if (i > 0) SizedBox(height: runSpacing), _line(line)],
          ],
        );
      },
    );
  }

  /// Positioned by hand: neighbours overlap by the cut. The later button is
  /// on top, but its clip lets taps on the empty triangle through.
  static Widget _line(List<(AaButton, double, double)> line) {
    final height = line.any((e) => !e.$1.compact) ? 48.0 : 36.0;
    final (_, lastAt, lastW) = line.last;
    return SizedBox(
      width: lastAt + lastW,
      height: height,
      child: Stack(
        children: [for (final (b, at, w) in line) Positioned(left: at, bottom: 0, width: w, child: b)],
      ),
    );
  }
}

class _AaButtonState extends State<AaButton> {
  bool _hover = false;
  bool _focus = false;

  bool get _enabled => widget.onPressed != null && !widget.busy;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final primary = widget.kind == AaButtonKind.primary;
    final height = widget.compact ? 36.0 : 48.0;
    final cut = AaButton.cutFor(widget.compact);
    final lead = widget.leadingCut ? cut : 0.0;
    Color bg = primary ? (_hover && _enabled ? AaPalette.primaryHover : AaPalette.primary) : p.segOffBg;
    if (!primary && _hover && _enabled) bg = p.line;
    final fg = primary ? Colors.white : p.body;
    final text = widget.shownText;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: text,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call())},
        child: GestureDetector(
          onTap: _enabled ? widget.onPressed : null,
          child: CustomPaint(
            foregroundPainter: SlantFocusPainter(visible: _focus, color: p.acc, cutLeft: lead, cutRight: cut),
            child: Opacity(
              opacity: _enabled || widget.busy ? 1 : 0.5,
              child: ClipPath(
                clipper: SlantClipper(cutLeft: lead, cutRight: cut),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: height,
                  width: widget.expand ? double.infinity : null,
                  color: bg,
                  padding: widget._padding,
                  // Full width only when asked; otherwise as wide as the text.
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: widget.expand ? null : 1,
                    child: Text(text.toUpperCase(), style: widget._style(fg)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// DARK | LIGHT switch (§5): two parallelograms, cut 8 px, height 32.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key, required this.dark, required this.onChanged});

  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Motyw',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(label: 'DARK', active: dark, onTap: () => onChanged(true)),
          const SizedBox(width: 4),
          _Segment(label: 'LIGHT', active: !dark, onTap: () => onChanged(false)),
        ],
      ),
    );
  }
}

class _Segment extends StatefulWidget {
  const _Segment({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Semantics(
      button: true,
      toggled: widget.active,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
        child: GestureDetector(
          onTap: widget.onTap,
          child: CustomPaint(
            foregroundPainter: SlantFocusPainter(visible: _focus, color: p.acc, cutLeft: 8, cutRight: 8),
            child: ClipPath(
              clipper: const SlantClipper(cutLeft: 8, cutRight: 8),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                color: widget.active ? p.segOnBg : p.segOffBg,
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: display,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1,
                    color: widget.active ? p.segOnFg : p.segOffFg,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon button 44×44 (log out, back): muted, header colour on hover.
class AaIconButton extends StatefulWidget {
  const AaIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final LineIcon icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<AaIconButton> createState() => _AaIconButtonState();
}

class _AaIconButtonState extends State<AaIconButton> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        excludeSemantics: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (v) => setState(() => _hover = v),
          onShowFocusHighlight: (v) => setState(() => _focus = v),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed())},
          child: GestureDetector(
            onTap: widget.onPressed,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(border: _focus ? Border.all(color: p.acc, width: 2) : null),
              alignment: Alignment.center,
              child: LineIconView(widget.icon, size: 20, color: _hover ? p.head : p.muted),
            ),
          ),
        ),
      ),
    );
  }
}

/// Error line (Sora 13, #E11D48), announced to screen readers.
class AaError extends StatelessWidget {
  const AaError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(liveRegion: true, child: Text(text, style: AaText.error()));
}

/// Confirmation line after a successful change.
class AaSuccess extends StatelessWidget {
  const AaSuccess(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: TextStyle(fontFamily: bodyFont, fontSize: 13, color: p.success, height: 1.4),
      ),
    );
  }
}

/// Tab bar (docs/design/do-dodania-w-ksiedze-znaku.md, item 4): the active
/// tab is a parallelogram in the "selected" pattern (accent at 14 % with
/// accent text); the others are plain text. A line under the bar.
class AaTabs extends StatelessWidget {
  const AaTabs({super.key, required this.tabs, required this.selected, required this.onSelect});

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    // Narrow screens: tighter tabs in one line that scrolls sideways when
    // it still does not fit (never a second row).
    final narrow = MediaQuery.sizeOf(context).width < 520;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Semantics(
                button: true,
                selected: i == selected,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onSelect(i),
                    child: ClipPath(
                      clipper: const SlantClipper(cutLeft: 8, cutRight: 8),
                      child: Container(
                        height: 40,
                        padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 22),
                        color: i == selected ? p.acc.withValues(alpha: 0.14) : null,
                        child: Align(
                          widthFactor: 1,
                          child: Text(
                            tabs[i].toUpperCase(),
                            style: TextStyle(
                              fontFamily: display,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: narrow ? 0.6 : 1.2,
                              color: i == selected ? p.acc : p.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Label and value side by side (label column [labelWidth]); when the panel
/// is too narrow for both, the label goes above the value.
class AaInfoRow extends StatelessWidget {
  const AaInfoRow({
    super.key,
    required this.label,
    this.value = '',
    this.valueWidget,
    this.labelWidth = 160,
    this.gap = 10,
  });

  final String label;
  final String value;

  /// Shown instead of value (e.g. a coloured state).
  final Widget? valueWidget;
  final double labelWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final l = Text(label, style: AaText.label(p).copyWith(height: 1.6));
    final v = valueWidget ?? SelectableText(value, style: AaText.value(p));
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < labelWidth + 170
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [l, v])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: labelWidth, child: l),
                  Expanded(child: v),
                ],
              ),
      ),
    );
  }
}

/// Check box with a label and an optional note under it. A null onChanged
/// shows it as unavailable.
class AaCheck extends StatelessWidget {
  const AaCheck({super.key, required this.value, required this.label, this.note, this.onChanged});

  final bool value;
  final String label;
  final String? note;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final enabled = onChanged != null;
    final box = Container(
      width: 18,
      height: 18,
      margin: const EdgeInsets.only(top: 1),
      decoration: BoxDecoration(
        color: value ? AaPalette.primary : p.field,
        border: Border.all(color: value ? AaPalette.primary : AaPalette.fieldOutline),
        borderRadius: BorderRadius.circular(3),
      ),
      child: value
          ? const Center(child: LineIconView(LineIcon.check, size: 14, color: Color(0xFFFFFFFF), stroke: 2.6))
          : null,
    );
    return Semantics(
      checked: value,
      enabled: enabled,
      label: label,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: enabled ? () => onChanged!(!value) : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: AaText.value(p).copyWith(fontWeight: FontWeight.w600)),
                        if (note != null) ...[
                          const SizedBox(height: 2),
                          Text(note!, style: AaText.label(p).copyWith(fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choice from a list, drawn like a text field (label, 48 px box, slant cut
/// on the right) with the options in a menu.
class AaSelect<T> extends StatelessWidget {
  const AaSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.help,
  });

  final String label;
  final T value;

  /// Value and its text.
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final text = options.where((o) => o.$1 == value).map((o) => o.$2).firstOrNull ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AaText.label(p)),
        const SizedBox(height: 6),
        PopupMenuButton<T>(
          enabled: onChanged != null,
          tooltip: '',
          onSelected: onChanged,
          position: PopupMenuPosition.under,
          color: p.card,
          itemBuilder: (_) => [
            for (final o in options)
              PopupMenuItem<T>(
                value: o.$1,
                child: Text(
                  o.$2,
                  style: AaText.value(p).copyWith(
                    fontWeight: o.$1 == value ? FontWeight.w600 : FontWeight.w400,
                    color: o.$1 == value ? p.acc : p.body,
                  ),
                ),
              ),
          ],
          child: ClipPath(
            clipper: const SlantClipper(cutRight: 13.4),
            child: Container(
              height: 48,
              padding: const EdgeInsets.only(left: 14, right: 28),
              decoration: BoxDecoration(
                color: p.field,
                border: Border.all(color: AaPalette.fieldOutline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: AaText.value(p).copyWith(color: p.ftext),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  LineIconView(LineIcon.chevronDown, size: 18, color: p.muted),
                ],
              ),
            ),
          ),
        ),
        if (help != null) ...[const SizedBox(height: 6), Text(help!, style: AaText.label(p).copyWith(fontSize: 12))],
      ],
    );
  }
}

/// Multi-line text field (e.g. the text of an SMS): drawn like the list box
/// – label above, field background, 1 px field outline, slant cut on the
/// right (docs/design/do-dodania-w-ksiedze-znaku.md, item 12).
class AaTextArea extends StatelessWidget {
  const AaTextArea({
    super.key,
    required this.label,
    required this.controller,
    this.lines = 5,
    this.maxLength,
    this.onChanged,
    this.hint,
    this.help,
    this.error = false,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final int lines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final String? help;
  final bool error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AaText.label(p)),
        const SizedBox(height: 6),
        ClipPath(
          clipper: const SlantClipper(cutRight: 13.4),
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 10, 28, 10),
            decoration: BoxDecoration(
              color: p.field,
              border: Border.all(color: error ? AaPalette.err : AaPalette.fieldOutline),
            ),
            child: Semantics(
              label: label,
              child: TextField(
                controller: controller,
                enabled: enabled,
                minLines: lines,
                maxLines: lines,
                onChanged: onChanged,
                keyboardType: TextInputType.multiline,
                inputFormatters: [if (maxLength != null) LengthLimitingTextInputFormatter(maxLength)],
                style: TextStyle(fontFamily: bodyFont, fontSize: 15, color: p.ftext, height: 1.4),
                cursorColor: p.acc,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: const TextStyle(fontFamily: bodyFont, fontSize: 15, color: AaPalette.placeholder),
                ),
              ),
            ),
          ),
        ),
        if (help != null) ...[const SizedBox(height: 6), Text(help!, style: AaText.label(p).copyWith(fontSize: 12))],
      ],
    );
  }
}
