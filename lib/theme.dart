import 'package:flutter/material.dart';

class Palette {
  final Color bg, surface, ink, muted, primary, primary2, lightTeal, accent;
  final Color line, line2, chip, track, danger, dangerBg, warn, warnBg, ok, okBg;
  final bool dark;
  const Palette({
    required this.bg, required this.surface, required this.ink, required this.muted,
    required this.primary, required this.primary2, required this.lightTeal, required this.accent,
    required this.line, required this.line2, required this.chip, required this.track,
    required this.danger, required this.dangerBg, required this.warn, required this.warnBg,
    required this.ok, required this.okBg, required this.dark,
  });

  static const light = Palette(
    bg: Color(0xFFF4F6F7), surface: Color(0xFFFFFFFF), ink: Color(0xFF152A3D),
    muted: Color(0xFF8B98A6), primary: Color(0xFF05AEB1), primary2: Color(0xFF068C90),
    lightTeal: Color(0xFF3ACBC8), accent: Color(0xFFF2A63B),
    line: Color(0xFFEDF1F3), line2: Color(0xFFDDE5E9), chip: Color(0xFFEFF6F7),
    track: Color(0xFFE3EDEF), danger: Color(0xFFDD5449), dangerBg: Color(0xFFFDECEB),
    warn: Color(0xFFC08214), warnBg: Color(0xFFFFF4DF), ok: Color(0xFF0A8F80),
    okBg: Color(0xFFE4F7F4), dark: false,
  );

  static const night = Palette(
    bg: Color(0xFF0B1F26), surface: Color(0xFF122C34), ink: Color(0xFFEAF4F5),
    muted: Color(0xFF8FA6AF), primary: Color(0xFF3ACBC8), primary2: Color(0xFF05AEB1),
    lightTeal: Color(0xFF3ACBC8), accent: Color(0xFFF2A63B),
    line: Color(0xFF1B3A43), line2: Color(0xFF264A54), chip: Color(0xFF14323B),
    track: Color(0xFF1B3A43), danger: Color(0xFFFFA79B), dangerBg: Color(0xFF3A2320),
    warn: Color(0xFFF7D08A), warnBg: Color(0xFF3A3120), ok: Color(0xFF6FE0CE),
    okBg: Color(0xFF113330), dark: true,
  );

  LinearGradient get headerGradient => dark
      ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF12474B), Color(0xFF0C3538), Color(0xFF08292C)])
      : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF3ACBC8), Color(0xFF09B4B6), Color(0xFF068C90)]);
  LinearGradient get tealButton => const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF3ACBC8), Color(0xFF059FA2)]);
  LinearGradient get accentButton => const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFFFFC06A), Color(0xFFF2A63B)]);
}

class TM extends InheritedWidget {
  final Palette p;
  final AppTheme mode;
  const TM({super.key, required this.p, required this.mode, required super.child});
  static Palette of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<TM>()!.p;
  static bool isDark(BuildContext c) => c.dependOnInheritedWidgetOfExactType<TM>()!.p.dark;
  @override
  bool updateShouldNotify(TM old) => old.p != p;
}

enum AppTheme { light, night }

TextTheme buildText(Palette p) {
  TextStyle s(double size, FontWeight w, {Color? c, double h = 1.35}) => TextStyle(
      fontFamily: 'Cairo', fontSize: size, fontWeight: w, color: c ?? p.ink, height: h);
  return TextTheme(
    displayLarge: TextStyle(fontFamily: 'Tajawal', fontSize: 32, fontWeight: FontWeight.w800, color: p.ink, height: 1.15),
    headlineMedium: TextStyle(fontFamily: 'Tajawal', fontSize: 24, fontWeight: FontWeight.w800, color: p.ink, height: 1.2),
    titleLarge: s(18, FontWeight.w700),
    titleMedium: s(15, FontWeight.w700),
    bodyLarge: s(14, FontWeight.w400),
    bodyMedium: s(13, FontWeight.w400, c: p.muted),
    bodySmall: s(11.5, FontWeight.w400, c: p.muted),
    labelLarge: s(13, FontWeight.w700),
  );
}

ThemeData buildTheme(Palette p) {
  final base = p.dark ? ThemeData.dark() : ThemeData.light();
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    textTheme: buildText(p),
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.primary, brightness: p.dark ? Brightness.dark : Brightness.light,
    ).copyWith(primary: p.primary, secondary: p.accent, surface: p.surface, error: p.danger),
    appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, elevation: 0,
        iconTheme: IconThemeData(color: p.ink), titleTextStyle: TextStyle(
            fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
    splashFactory: InkSparkle.splashFactory,
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: p.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.primary, width: 1.4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted),
    ),
  );
}
