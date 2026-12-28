import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'trip_detail.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});
  @override
  State<TripsScreen> createState() => _TripsState();
}

class _TripsState extends State<TripsScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final list = s.trips.where((t) => tab == 0 ? !t.archived : t.archived).toList();
    return Scaffold(backgroundColor: p.bg, body: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: TealHeader(title: 'رحلاتي', kicker: '${ar(s.trips.length)} رحلات',
        trailing: Row(children: [HeaderIcon(Icons.add_rounded, onTap: () => go(context, const NewTripScreen()))]),
        bottom: Padding(padding: const EdgeInsets.only(top: 16), child: Row(children: [
          Chip2('القادمة ${ar(s.trips.where((t) => !t.archived).length)}', on: tab == 0, onTap: () => setState(() => tab = 0)),
          const SizedBox(width: 8),
          Chip2('السابقة ${ar(s.trips.where((t) => t.archived).length)}', on: tab == 1, onTap: () => setState(() => tab = 1)),
        ])))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 30), sliver: SliverList(
        delegate: SliverChildListDelegate([
          for (final t in list) ...[
            _TripCard(trip: t, onTap: () => go(context, TripDetailScreen(tripId: t.id))),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 6),
          GradButton('رحلة جديدة', icon: Icons.add_rounded, onTap: () => go(context, const NewTripScreen())),
        ]))),
    ]));
  }
}

class _TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;
  const _TripCard({required this.trip, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final tasks = s.tasksOf(trip.id);
    final done = tasks.where((e) => e.done).length;
    return GestureDetector(onTap: onTap, child: Container(
      decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(22), boxShadow: [softShadow(p)]),
      child: Column(children: [
        ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: SizedBox(height: 128,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(trip.img, fit: BoxFit.cover),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(.05), Colors.black.withOpacity(.72)], stops: const [.4, 1]))),
            Positioned(right: 14, left: 14, bottom: 12, child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${trip.city}، ${trip.country}', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 19,
                  fontWeight: FontWeight.w800, color: Colors.white)),
                Text('${dRange(trip.start, trip.end)} · ${trip.kind}', style: TextStyle(fontFamily: 'Cairo',
                  fontSize: 11.5, color: Colors.white.withOpacity(.9))),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(
                color: Colors.white.withOpacity(.22), borderRadius: BorderRadius.circular(99)),
                child: Text(trip.daysLeft > 0 ? 'بعد ${ar(trip.daysLeft)} يوم' : 'جارية', style: const TextStyle(
                  fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white))),
            ])),
          ]))),
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 14), child: Column(children: [
          Row(children: [
            Icon(Icons.task_alt_rounded, size: 16, color: p.muted),
            const SizedBox(width: 6),
            Text('${frac(ar(done), ar(tasks.length))} مهمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            const SizedBox(width: 16),
            Icon(Icons.account_balance_wallet_rounded, size: 16, color: p.muted),
            const SizedBox(width: 6),
            Text(money(trip.spent), style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            const Spacer(),
            Pill('${ar((tasks.isEmpty ? 0 : done / tasks.length * 100).round())}%', tone: Tone.teal),
          ]),
          const SizedBox(height: 10),
          Progress(tasks.isEmpty ? 0 : done / tasks.length),
        ])),
      ])));
  }
}

class NewTripScreen extends StatefulWidget {
  final int startStep;
  const NewTripScreen({super.key, this.startStep = 0});
  @override
  State<NewTripScreen> createState() => _NewTripState();
}

class _NewTripState extends State<NewTripScreen> {
  int step = 0;
  @override
  void initState() {
    super.initState();
    step = widget.startStep;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ctrl.hasClients) ctrl.jumpToPage(widget.startStep);
    });
  }
  final city = TextEditingController(text: 'دبي');
  final country = TextEditingController(text: 'الإمارات');
  final budget = TextEditingController(text: '6000');
  String kind = 'سياحة';
  DateTime start = DateTime.now().add(const Duration(days: 30));
  DateTime end = DateTime.now().add(const Duration(days: 36));
  final ctrl = PageController();

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('رحلة جديدة'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: kGutter), child: Row(children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(child: Container(height: 5, decoration: BoxDecoration(
            gradient: i <= step ? p.tealButton : null, color: i <= step ? null : p.track,
            borderRadius: BorderRadius.circular(99)))),
          if (i < 2) const SizedBox(width: 6),
        ],
      ])),
      const SizedBox(height: 6),
      Padding(padding: const EdgeInsets.symmetric(horizontal: kGutter), child: Row(children: [
        Text(['١. التفاصيل', '٢. التواريخ', '٣. المراجعة'][step], style: TextStyle(fontFamily: 'Cairo',
          fontSize: 12, fontWeight: FontWeight.w700, color: p.primary)),
        const Spacer(),
        Text('خطوة ${ar(step + 1)} من ٣', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
      Expanded(child: PageView(controller: ctrl, physics: const NeverScrollableScrollPhysics(), children: [
        ListView(padding: const EdgeInsets.all(kGutter), children: [
          FieldTile(label: 'المدينة', value: city.text),
          const SizedBox(height: 12),
          FieldTile(label: 'الدولة', value: country.text),
          const SizedBox(height: 12),
          FieldTile(label: 'نوع الرحلة', value: kind),
          const SizedBox(height: 12),
          FieldTile(label: 'الميزانية التقديرية', value: money(double.tryParse(budget.text) ?? 0)),
          const SizedBox(height: 18),
          Text('النوع', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ['سياحة', 'عمل', 'عائلية', 'زيارة'].map((k) =>
            Chip2(k, on: kind == k, onTap: () => setState(() => kind = k))).toList()),
        ]),
        ListView(padding: const EdgeInsets.all(kGutter), children: [
          TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تاريخ السفر', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            const SizedBox(height: 4),
            Text(dFull(start), style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 8),
            Row(children: [
              for (final d in [-7, 7, 30]) Padding(padding: const EdgeInsets.only(left: 6), child: Chip2('+${ar(d)} يوم',
                on: false, onTap: () => setState(() => start = DateTime.now().add(Duration(days: d))))),
            ]),
          ])),
          const SizedBox(height: 12),
          TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تاريخ العودة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            const SizedBox(height: 4),
            Text(dFull(end), style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 8),
            Row(children: [
              for (final d in [3, 5, 10]) Padding(padding: const EdgeInsets.only(left: 6), child: Chip2('${ar(d)} أيام',
                on: false, onTap: () => setState(() => end = start.add(Duration(days: d))))),
            ]),
          ])),
          const SizedBox(height: 12),
          TmCard(color: p.primary.withOpacity(.08), child: Row(children: [
            Icon(Icons.info_outline_rounded, size: 18, color: p.primary),
            const SizedBox(width: 8),
            Expanded(child: Text('المدة: ${ar(end.difference(start).inDays + 1)} أيام. تقدر تعدّل أي وقت.',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.ink))),
          ])),
        ]),
        ListView(padding: const EdgeInsets.all(kGutter), children: [
          TmCard(child: Column(children: [
            _row(p, 'الوجهة', '${city.text}، ${country.text}'),
            const Divider1(),
            _row(p, 'النوع', kind),
            const Divider1(),
            _row(p, 'التواريخ', '${dFull(start)} → ${dFull(end)}'),
            const Divider1(),
            _row(p, 'المدة', '${ar(end.difference(start).inDays + 1)} أيام'),
            const Divider1(),
            _row(p, 'الميزانية', money(double.tryParse(budget.text) ?? 0)),
          ])),
          const SizedBox(height: 14),
          TmCard(color: p.okBg, child: Row(children: [
            Icon(Icons.auto_awesome_rounded, size: 18, color: p.ok),
            const SizedBox(width: 8),
            Expanded(child: Text('بنشئ لك تلقائياً: مهام السفر، حجوزات، ميزانية، وجدول يومي.',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.ink))),
          ])),
        ]),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: Row(children: [
        if (step > 0) ...[
          Expanded(child: GradButton('السابق', ghost: true, onTap: () { setState(() => step--); ctrl.previousPage(duration: const Duration(milliseconds: 240), curve: Curves.easeOut); })),
          const SizedBox(width: 10),
        ],
        Expanded(flex: 2, child: GradButton(step == 2 ? 'إنشاء الرحلة' : 'التالي', onTap: () {
          if (step < 2) {
            setState(() => step++);
            ctrl.nextPage(duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
          } else {
            s.addTrip(Trip(id: 't${DateTime.now().millisecondsSinceEpoch}', title: 'رحلة ${city.text}',
              city: city.text, country: country.text, img: 'assets/img/ist1.jpg', start: start, end: end,
              spent: 0, budget: double.tryParse(budget.text) ?? 5000, kind: kind));
            Navigator.of(context).pop();
          }
        })),
      ])),
    ]));
  }

  Widget _row(Palette p, String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Text(k, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
      const Spacer(),
      Flexible(child: Text(v, textAlign: TextAlign.left, style: TextStyle(fontFamily: 'Cairo',
        fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink))),
    ]));
}
