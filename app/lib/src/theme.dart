import 'package:flutter/material.dart';

/// Colours of one theme. Every value comes from the brand book or from the
/// approved mockups (docs/design/mockupy/README.md §6): add none.
@immutable
class AaPalette {
  const AaPalette({
    required this.dark,
    required this.bg,
    required this.field,
    required this.head,
    required this.body,
    required this.muted,
    required this.ftext,
    required this.acc,
    required this.line,
    required this.sel,
    required this.card,
    required this.stripes,
    required this.segOnBg,
    required this.segOnFg,
    required this.segOffBg,
    required this.segOffFg,
    required this.success,
  });

  final bool dark;
  final Color bg; // page background
  final Color field; // text field background
  final Color head; // headings, ADMIN
  final Color body; // body text
  final Color muted; // labels, user name, icons
  final Color ftext; // text typed into fields
  final Color acc; // sygnet, AXIS, accent bar, focus
  final Color line; // separators, card border
  final Color sel; // outline of the selected tile
  final Color card; // panels on the page
  final List<Color> stripes; // login decoration, top to bottom
  final Color segOnBg, segOnFg, segOffBg, segOffFg; // theme switch
  final Color success;

  static const Color err = Color(0xFFE11D48);
  static const Color fieldOutline = Color(0xFF64748B);

  /// Grey text in an empty field (a value filled in automatically).
  static const Color placeholder = Color(0xFF94A3B8);
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryHover = Color(0xFF1D4ED8);
  static const Color warning = Color(0xFFD97706);

  static const night = AaPalette(
    dark: true,
    bg: Color(0xFF040B1A),
    field: Color(0xFF060F24),
    head: Color(0xFFFFFFFF),
    body: Color(0xFFE2E8F0),
    muted: Color(0xFF94A3B8),
    ftext: Color(0xFFCBD5E1),
    acc: Color(0xFF38BDF8),
    line: Color(0xFF1E293B),
    sel: Color(0xFFFFFFFF),
    card: Color(0xFF09152E),
    stripes: [Color(0xFF2563EB), Color(0xFF38BDF8), Color(0xFF22D3EE), Color(0xFF112759)],
    segOnBg: Color(0xFF38BDF8),
    segOnFg: Color(0xFF040B1A),
    segOffBg: Color(0xFF0F172A),
    segOffFg: Color(0xFF94A3B8),
    success: Color(0xFF34D399),
  );

  static const light = AaPalette(
    dark: false,
    bg: Color(0xFFE2E8F0),
    field: Color(0xFFFFFFFF),
    head: Color(0xFF0F172A),
    body: Color(0xFF0F172A),
    muted: Color(0xFF334155),
    ftext: Color(0xFF0F172A),
    acc: Color(0xFF0284C7),
    line: Color(0xFFCBD5E1),
    sel: Color(0xFF0F172A),
    card: Color(0xFFFFFFFF),
    stripes: [Color(0xFF112759), Color(0xFF2563EB), Color(0xFF0284C7), Color(0xFF38BDF8)],
    segOnBg: Color(0xFF0F172A),
    segOnFg: Color(0xFFFFFFFF),
    segOffBg: Color(0xFFFFFFFF),
    segOffFg: Color(0xFF334155),
    success: Color(0xFF059669),
  );
}

/// Gives the current palette to the widgets below it.
class AaTheme extends InheritedWidget {
  const AaTheme({super.key, required this.palette, required super.child});

  final AaPalette palette;

  static AaPalette of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AaTheme>()!.palette;

  @override
  bool updateShouldNotify(AaTheme old) => old.palette != palette;
}

const String display = 'ChakraPetch';
const String bodyFont = 'Sora';

/// Text styles from the design system (§3) and the mockups.
class AaText {
  static TextStyle h1(AaPalette p) =>
      TextStyle(fontFamily: display, fontWeight: FontWeight.w700, fontSize: 28, color: p.head, height: 1.2);
  static TextStyle h2(AaPalette p) =>
      TextStyle(fontFamily: display, fontWeight: FontWeight.w700, fontSize: 22, color: p.head, height: 1.2);
  static TextStyle section(AaPalette p) =>
      TextStyle(fontFamily: display, fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 1.5, color: p.acc);
  static TextStyle label(AaPalette p) => TextStyle(fontFamily: bodyFont, fontSize: 13, color: p.muted);
  static TextStyle body(AaPalette p) => TextStyle(fontFamily: bodyFont, fontSize: 14, color: p.body, height: 1.45);
  static TextStyle value(AaPalette p) => TextStyle(fontFamily: bodyFont, fontSize: 15, color: p.body);
  static TextStyle error() => const TextStyle(fontFamily: bodyFont, fontSize: 13, color: AaPalette.err, height: 1.4);
  static TextStyle button(Color c) =>
      TextStyle(fontFamily: display, fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 1, color: c);
}

/// Material theme for the parts Flutter draws itself (selection, scrollbars).
ThemeData materialTheme(AaPalette p) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AaPalette.primary,
    brightness: p.dark ? Brightness.dark : Brightness.light,
  ).copyWith(primary: p.acc, surface: p.bg, onSurface: p.body, error: AaPalette.err);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: bodyFont,
    scaffoldBackgroundColor: p.bg,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.acc,
      selectionColor: p.acc.withValues(alpha: 0.3),
      selectionHandleColor: p.acc,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: p.segOffBg,
        border: Border.all(color: p.line),
      ),
      textStyle: TextStyle(fontFamily: bodyFont, fontSize: 12, color: p.body),
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
  );
}
