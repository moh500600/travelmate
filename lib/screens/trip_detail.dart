import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'tasks.dart';
import 'bookings.dart';
import 'documents.dart';
import 'budget.dart';
import 'schedule.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});
  @override
  State<TripDetailScreen> createState() => _TripDetailState();
}

class _TripDetailState extends State<TripDetailScreen> {
  int tab = 0;
  static const tabs = ['نظرة عامة', 'المهام', 'الحجوزات', 'الوثائق'];

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.byId(widget.tripId)!;
    final tasks = s.tasksOf(t.id);
    final done = tasks.where((e) => e.done).length;
    final pendingDocs = s.docsOf(t.id).where((d) => d.status != 'جاهز').length;
    final openTasks = tasks.where((e) => !e.done).length;
    final bk = s.bookingsOf(t.id);
    final flight = bk.where((b) => b.type == 'طيران').toList();
    final hotel = bk.where((b) => b.type == 'فندق').toList();
    final flightText = flight.isEmpty ? 'ما فيه حجز طيران' : '${flight.first.ref} · ${flight.first.title}';
    final hotelText = hotel.isEmpty ? 'ما فيه حجز فندق' : '${hotel.first.ref} · ${hotel.first.title}';

    return Scaffold(backgroundColor: p.bg, body: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: PhotoHero(image: t.img, kicker: 'الرحلة القادمة', title: '${t.city}، ${t.country}',
        meta: '${dRange(t.start, t.end)} · ${ar(t.days)} أيام', days: t.daysLeft, height: 250,
        onBack: () => Navigator.of(context).maybePop())),
      SliverToBoxAdapter(child: Transform.translate(
        offset: const Offset(0, -26),
        child: Container(
          decoration: BoxDecoration(color: p.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
          padding: const EdgeInsets.fromLTRB(kGutter, 34, kGutter, 0),
          child: Column(children: [_tabBar(p), const SizedBox(height: 16)]),
        ),
      )),
      SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 30), sliver: SliverList(
        delegate: SliverChildListDelegate([
          if (tab == 0) ...[
            Row(children: [
              Expanded(child: StatTile(label: 'المهام', value: frac(ar(done), ar(tasks.length)))),
              const SizedBox(width: 10),
              Expanded(child: StatTile(label: 'الميزانية', value: moneyNum(t.spent), note: 'من ${money(t.budget)}')),
              const SizedBox(width: 10),
              Expanded(child: StatTile(label: 'الأيام', value: ar(t.days), accent: true)),
            ]),
            const SizedBox(height: 18),
            SecTitle('ملخص الرحلة'),
            TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Column(children: [
              _info(p, Icons.flight_takeoff_rounded, 'الطيران', flightText),
              const Divider1(),
              _info(p, Icons.hotel_rounded, 'الفندق', hotelText),
              const Divider1(),
              _info(p, Icons.account_balance_wallet_rounded, 'الميزانية', '${moneyNum(t.spent)} من ${money(t.budget)}'),
              const Divider1(),
              _info(p, Icons.task_alt_rounded, 'المهام', '${ar(done)} من ${ar(tasks.length)} مكتملة'),
              const Divider1(),
              _info(p, Icons.person_rounded, 'المسافر', 'محمد الاغبري'),
            ])),
            const SizedBox(height: 14),
            TmCard(color: p.primary.withOpacity(.08), child: Row(children: [
              Container(width: 38, height: 38, decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.verified_rounded, size: 19, color: p.primary)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pendingDocs > 0 ? 'وثيقة قيد الإجراء' : (openTasks > 0 ? 'مهام مفتوحة' : 'جاهز للسفر'),
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
                Text(pendingDocs > 0
                    ? '${ar(pendingDocs)} وثيقة ناقصة · ${ar(openTasks)} مهمة مفتوحة'
                    : (openTasks > 0 ? '${ar(openTasks)} مهمة مفتوحة قبل السفر' : 'كل الوثائق والحجوزات مكتملة'),
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted)),
              ])),
            ])),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: _quick(p, Icons.task_alt_rounded, 'المهام', () => go(context, TasksScreen(tripId: t.id)))),
              const SizedBox(width: 10),
              Expanded(child: _quick(p, Icons.confirmation_number_rounded, 'الحجوزات', () => go(context, BookingsScreen(tripId: t.id)))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _quick(p, Icons.folder_rounded, 'الوثائق', () => go(context, DocumentsScreen(tripId: t.id)))),
              const SizedBox(width: 10),
              Expanded(child: _quick(p, Icons.account_balance_wallet_rounded, 'الميزانية', () => go(context, BudgetScreen(tripId: t.id)))),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _quick(p, Icons.calendar_month_rounded, 'الجدول', () => go(context, ScheduleScreen(tripId: t.id)))),
              const SizedBox(width: 10),
              const Expanded(child: SizedBox()),
            ]),
          ],
          if (tab == 1) ...[
            for (final task in tasks) TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: ListRow(checked: task.done, title: task.title, meta: task.note,
                trailing: task.priority == 'عاجل' ? const Pill('عاجل', tone: Tone.danger) : null,
                onTap: () { s.toggleTask(task); setState(() {}); })),
            const SizedBox(height: 14),
            GradButton('إضافة مهمة', icon: Icons.add_rounded, onTap: () => go(context, TasksScreen(tripId: t.id))),
          ],
          if (tab == 2) ...[
            for (final b in s.bookingsOf(t.id)) ...[
              BookingCard(booking: b), const SizedBox(height: 12),
            ],
            GradButton('حجز جديد', icon: Icons.add_rounded, onTap: () => go(context, BookingsScreen(tripId: t.id))),
          ],
          if (tab == 3) ...[
            for (final d in s.docsOf(t.id)) ...[
              DocCard(doc: d, onTap: () => go(context, DocDetailScreen(docId: d.id))), const SizedBox(height: 12),
            ],
            GradButton('إضافة وثيقة', icon: Icons.add_rounded, onTap: () => go(context, DocumentsScreen(tripId: t.id))),
          ],
        ]))),
    ]));
  }

  Widget _tabBar(Palette p) => Row(children: [
    for (var i = 0; i < tabs.length; i++)
      Expanded(child: GestureDetector(
        onTap: () => setState(() => tab = i),
        child: Column(children: [
          Text(tabs[i], style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5,
            fontWeight: i == tab ? FontWeight.w800 : FontWeight.w500,
            color: i == tab ? p.primary : p.muted)),
          const SizedBox(height: 6),
          Container(height: 3, decoration: BoxDecoration(
            color: i == tab ? p.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(99))),
        ]),
      )),
  ]);

  Widget _info(Palette p, IconData i, String k, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Icon(i, size: 18, color: p.muted),
      const SizedBox(width: 10),
      Text(k, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
      const Spacer(),
      Flexible(child: Text(v, textAlign: TextAlign.left, style: TextStyle(fontFamily: 'Cairo',
        fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink))),
    ]));

  Widget _quick(Palette p, IconData i, String label, VoidCallback onTap) => TmCard(onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16), child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(i, size: 18, color: p.primary)),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
    ]));
}
