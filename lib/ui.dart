import 'package:flutter/material.dart';
import 'theme.dart';
import 'store.dart';

class Scope extends InheritedNotifier<AppState> {
  const Scope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}

const double kGutter = 18;

BoxShadow softShadow(Palette p) => BoxShadow(
  color: p.dark ? Colors.black.withOpacity(.45) : const Color(0xFF0A2D32).withOpacity(.10),
  blurRadius: 22, offset: const Offset(0, 8), spreadRadius: -12);

// ---------------- header ----------------
class TealHeader extends StatelessWidget {
  final String kicker, title;
  final Widget? trailing;
  final bool search;
  final String? searchHint;
  final Widget? bottom;
  final double bottomPad;
  const TealHeader({super.key, this.kicker = '', required this.title, this.trailing,
    this.search = false, this.searchHint, this.bottom, this.bottomPad = 22});

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(kGutter, MediaQuery.of(context).padding.top + 10, kGutter, bottomPad),
      decoration: BoxDecoration(
        gradient: p.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [BoxShadow(color: p.primary2.withOpacity(.28), blurRadius: 26, offset: const Offset(0, 10), spreadRadius: -14)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (kicker.isNotEmpty) Text(kicker, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5,
                color: Colors.white.withOpacity(.86), fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 22,
                fontWeight: FontWeight.w800, color: Colors.white, height: 1.2)),
          ])),
          if (trailing != null) trailing!,
        ]),
        if (search) ...[
          const SizedBox(height: 14),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: p.dark ? p.surface : Colors.white, borderRadius: BorderRadius.circular(99)),
            child: Row(children: [
              Icon(Icons.search_rounded, size: 19, color: p.muted),
              const SizedBox(width: 8),
              Text(searchHint ?? 'ابحث عن رحلة أو حجز…',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
            ]),
          ),
        ],
        if (bottom != null) bottom!,
      ]),
    );
  }
}

class HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const HeaderIcon(this.icon, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(99),
      child: Container(width: 36, height: 36,
        decoration: BoxDecoration(color: Colors.white.withOpacity(.2), shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: Colors.white))),
  );
}

class Avatar extends StatelessWidget {
  final String name;
  const Avatar(this.name, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 36, height: 36, alignment: Alignment.center,
    decoration: BoxDecoration(color: Colors.white.withOpacity(.26), shape: BoxShape.circle),
    child: Text(name.characters.first, style: const TextStyle(fontFamily: 'Tajawal',
        fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)));
}

// ---------------- cards ----------------
class TmCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;
  final bool tight;
  const TmCard({super.key, required this.child, this.padding = const EdgeInsets.all(16),
    this.color, this.onTap, this.tight = false});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final c = Container(
      padding: padding,
      decoration: BoxDecoration(color: color ?? p.surface,
        borderRadius: BorderRadius.circular(tight ? 16 : 20), boxShadow: [softShadow(p)]),
      child: child);
    if (onTap == null) return c;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: c);
  }
}

class SecTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;
  const SecTitle(this.title, {super.key, this.trailing, this.onTrailing});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Padding(padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(children: [
        Text(title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w800, color: p.ink)),
        const Spacer(),
        if (trailing != null) GestureDetector(onTap: onTrailing,
          child: Text(trailing!, style: TextStyle(fontFamily: 'Cairo', fontSize: 12,
              fontWeight: FontWeight.w700, color: p.primary))),
      ]));
  }
}

// ---------------- pills ----------------
enum Tone { none, danger, warn, ok, teal, ghost }
class Pill extends StatelessWidget {
  final String text;
  final Tone tone;
  const Pill(this.text, {super.key, this.tone = Tone.none});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    Color bg, fg;
    switch (tone) {
      case Tone.danger: bg = p.dangerBg; fg = p.danger; break;
      case Tone.warn: bg = p.warnBg; fg = p.warn; break;
      case Tone.ok: bg = p.okBg; fg = p.ok; break;
      case Tone.teal: bg = p.primary.withOpacity(.12); fg = p.primary; break;
      case Tone.ghost: bg = p.chip; fg = p.muted; break;
      default: bg = p.chip; fg = p.ink;
    }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)));
  }
}

class StatTile extends StatelessWidget {
  final String label, value;
  final String? note;
  final bool accent;
  const StatTile({super.key, required this.label, required this.value, this.note, this.accent = false});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: accent ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF0ABDBF), Color(0xFF068C90)]) : null,
        color: accent ? null : p.surface, borderRadius: BorderRadius.circular(18), boxShadow: [softShadow(p)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
            color: accent ? Colors.white.withOpacity(.85) : p.muted)),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800,
            color: accent ? Colors.white : p.ink)),
        if (note != null) Text(note!, style: TextStyle(fontFamily: 'Cairo', fontSize: 10,
            color: accent ? Colors.white.withOpacity(.8) : p.muted)),
      ]));
  }
}

class Progress extends StatelessWidget {
  final double value;
  final Color? color;
  final double h;
  const Progress(this.value, {super.key, this.color, this.h = 6});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return ClipRRect(borderRadius: BorderRadius.circular(99),
      child: Stack(children: [
        Container(height: h, color: p.track),
        FractionallySizedBox(widthFactor: value.clamp(0, 1),
          child: Container(height: h, decoration: BoxDecoration(
            gradient: color == null ? p.tealButton : null, color: color,
            borderRadius: BorderRadius.circular(99)))),
      ]));
  }
}

// ---------------- rows ----------------
class ListRow extends StatelessWidget {
  final IconData? icon;
  final bool? checked;
  final String title, meta;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;
  final Color? iconColor, iconBg;
  const ListRow({super.key, this.icon, this.checked, required this.title, this.meta = '',
    this.trailing, this.chevron = false, this.onTap, this.iconColor, this.iconBg});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    Widget lead = const SizedBox.shrink();
    if (checked != null) {
      lead = Container(width: 22, height: 22, margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: checked! ? p.primary : Colors.transparent,
          border: Border.all(color: checked! ? p.primary : p.line2, width: 1.6),
          borderRadius: BorderRadius.circular(7)),
        child: checked! ? const Icon(Icons.check_rounded, size: 15, color: Colors.white) : null);
    } else if (icon != null) {
      lead = Container(width: 38, height: 38, margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(color: iconBg ?? p.primary.withOpacity(.10),
          borderRadius: BorderRadius.circular(13)),
        child: Icon(icon, size: 19, color: iconColor ?? p.primary));
    }
    return InkWell(onTap: onTap, child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600,
              color: p.ink, decoration: (checked ?? false) ? TextDecoration.lineThrough : null)),
          if (meta.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2),
            child: Text(meta, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted))),
        ])),
        if (trailing != null) trailing!,
        if (chevron) Padding(padding: const EdgeInsets.only(right: 6),
          child: Icon(Icons.chevron_left_rounded, size: 20, color: p.muted)),
        lead,
      ]),
    ));
  }
}

class Divider1 extends StatelessWidget {
  const Divider1({super.key});
  @override
  Widget build(BuildContext context) => Container(height: 1, color: TM.of(context).line);
}

// ---------------- buttons ----------------
class GradButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool accent, ghost;
  final IconData? icon;
  final Widget? leading;
  final bool expand;
  const GradButton(this.label, {super.key, this.onTap, this.accent = false, this.ghost = false,
    this.icon, this.leading, this.expand = true});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final child = Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
      if (leading != null) ...[leading!, const SizedBox(width: 8)],
      if (icon != null) ...[Icon(icon, size: 18, color: ghost ? p.primary : Colors.white), const SizedBox(width: 8)],
      Text(label, style: TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w800,
          color: ghost ? p.primary : (accent ? const Color(0xFF3D2603) : Colors.white))),
    ]);
    return SizedBox(width: expand ? double.infinity : null, child: Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(99),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 22),
          decoration: BoxDecoration(
            gradient: ghost ? null : (accent ? p.accentButton : p.tealButton),
            color: ghost ? Colors.transparent : null,
            border: ghost ? Border.all(color: p.line2, width: 1.2) : null,
            borderRadius: BorderRadius.circular(99),
            boxShadow: ghost ? null : [BoxShadow(color: (accent ? p.accent : p.primary2).withOpacity(.35),
                blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -8)],
          ),
          child: child))));
  }
}

// ---------------- misc ----------------
class FieldTile extends StatelessWidget {
  final String label, value;
  final IconData? icon;
  const FieldTile({super.key, required this.label, required this.value, this.icon});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted)),
        const SizedBox(height: 3),
        Row(children: [
          if (icon != null) ...[Icon(icon, size: 16, color: p.muted), const SizedBox(width: 6)],
          Expanded(child: Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5,
              fontWeight: FontWeight.w600, color: p.ink))),
        ]),
      ]));
  }
}

class Chip2 extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback? onTap;
  const Chip2(this.label, {super.key, this.on = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return GestureDetector(onTap: onTap, child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: on ? p.primary : p.surface, borderRadius: BorderRadius.circular(99),
        boxShadow: on ? null : [softShadow(p)]),
      child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
          color: on ? Colors.white : p.ink))));
  }
}

class PhotoHero extends StatelessWidget {
  final String image, kicker, title, meta;
  final int? days;
  final double height;
  final Widget? overlayTopRight;
  final VoidCallback? onBack;
  const PhotoHero({super.key, required this.image, required this.title, this.kicker = '',
    this.meta = '', this.days, this.height = 230, this.overlayTopRight, this.onBack});
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height, width: double.infinity, child: Stack(fit: StackFit.expand, children: [
      Image.asset(image, fit: BoxFit.cover),
      DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.black.withOpacity(.18), Colors.black.withOpacity(.08), Colors.black.withOpacity(.82)],
        stops: const [0, .45, 1]))),
      Positioned(right: kGutter, left: kGutter, bottom: 26, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (kicker.isNotEmpty) Text(kicker, style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
            color: Colors.white.withOpacity(.92), fontWeight: FontWeight.w600)),
        Text(title, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 26, fontWeight: FontWeight.w800,
            color: Colors.white, height: 1.15)),
        if (meta.isNotEmpty) Text(meta, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.92))),
      ])),
      if (days != null) Positioned(left: kGutter, top: MediaQuery.of(context).padding.top + 12,
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.black.withOpacity(.55), borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(.3))),
          child: Column(children: [
            Text(ar(days!), style: const TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
            Text('يوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: Colors.white.withOpacity(.9))),
          ]))),
      if (onBack != null) Positioned(right: kGutter, top: MediaQuery.of(context).padding.top + 12,
        child: RoundIcon(Icons.arrow_forward_rounded, onTap: onBack)),
      if (overlayTopRight != null) Positioned(left: kGutter, top: MediaQuery.of(context).padding.top + 62, child: overlayTopRight!),
    ]));
  }
}

class RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  const RoundIcon(this.icon, {super.key, this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(99), child: Container(
      width: 38, height: 38, decoration: BoxDecoration(color: color ?? p.surface, shape: BoxShape.circle,
        boxShadow: [softShadow(p)]), child: Icon(icon, size: 19, color: p.ink)));
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.title, required this.body,
    this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 96, height: 96, decoration: BoxDecoration(color: p.surface, shape: BoxShape.circle,
        boxShadow: [softShadow(p)]), child: Icon(icon, size: 42, color: p.primary)),
      const SizedBox(height: 22),
      Text(title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 19, fontWeight: FontWeight.w800, color: p.ink)),
      const SizedBox(height: 8),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Text(body, textAlign: TextAlign.center,
        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.7, color: p.muted))),
      if (action != null) ...[const SizedBox(height: 22), Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40), child: GradButton(action!, onTap: onAction))],
    ]);
  }
}

// ---------------- bottom nav ----------------
class BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const BottomBar({super.key, required this.index, required this.onTap});
  static const items = [
    (Icons.home_rounded, 'الرئيسية'),
    (Icons.task_alt_rounded, 'المهام'),
    (Icons.flight_takeoff_rounded, 'الرحلات'),
    (Icons.more_horiz_rounded, 'المزيد'),
  ];
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, 12 + MediaQuery.of(context).padding.bottom),
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.primary.withOpacity(.14), width: 1),
          boxShadow: [BoxShadow(color: const Color(0xFF0A4F52).withOpacity(p.dark ? .45 : .22),
            blurRadius: 26, offset: const Offset(0, 12), spreadRadius: -8)],
        ),
        child: Row(children: List.generate(items.length, (i) {
          final on = i == index;
          return Expanded(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => onTap(i),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.max, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: on ? p.chip : Colors.transparent, borderRadius: BorderRadius.circular(12)),
              child: Icon(items[i].$1, size: 22, color: on ? p.primary2 : p.muted)),
            const SizedBox(height: 2),
            Text(items[i].$2, style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5,
              fontWeight: on ? FontWeight.w700 : FontWeight.w600, color: on ? p.primary2 : p.muted)),
          ])));
        })),
      ),
    );
  }
}

class PagePad extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  final ScrollPhysics? physics;
  const PagePad({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 28), this.physics});
  @override
  Widget build(BuildContext context) => ListView(padding: padding, physics: physics, children: children);
}

class BackBar extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const BackBar(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Container(padding: EdgeInsets.fromLTRB(kGutter, MediaQuery.of(context).padding.top + 8, kGutter, 12),
      decoration: BoxDecoration(color: p.bg),
      child: Row(children: [
        InkWell(onTap: () => Navigator.of(context).maybePop(), borderRadius: BorderRadius.circular(99),
          child: Container(width: 40, height: 40, decoration: BoxDecoration(color: p.surface, shape: BoxShape.circle,
            boxShadow: [softShadow(p)]), child: Icon(Icons.arrow_forward_rounded, size: 20, color: p.ink))),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 18,
            fontWeight: FontWeight.w800, color: p.ink))),
        if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: TextStyle(
            fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: p.primary))),
      ]));
  }
}

void go(BuildContext c, Widget page) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => page));
void goRepl(BuildContext c, Widget page) => Navigator.of(c).pushReplacement(MaterialPageRoute(builder: (_) => page));
