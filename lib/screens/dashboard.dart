import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'trip_detail.dart';
import 'tasks.dart';
import 'notifications.dart';
import 'assistant.dart';
import 'trips.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.trips.isEmpty ? null : s.activeTrip;
    final now = DateTime.now();
    final open = s.tasks.where((e) => !e.done).length;
    final done = s.tasks.where((e) => e.done).length;
    final docsReady = s.docs.where((d) => d.status == 'جاهز').length;

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(child: TealHeader(
        kicker: '${arDays[now.weekday - 1]} ${dShort(now)}',
        title: 'أهلاً ${s.name}',
        search: true,
        trailing: Row(children: [
          HeaderIcon(Icons.notifications_none_rounded, onTap: () => go(context, const NotificationsScreen())),
          HeaderIcon(Icons.auto_awesome_rounded, onTap: () => go(context, const AssistantScreen())),
          const Avatar('محمد'),
        ]),
        bottom: const SizedBox(height: 26),
      )),
      if (t == null)
        SliverFillRemaining(hasScrollBody: false, child: Padding(padding: const EdgeInsets.all(24),
          child: EmptyState(icon: Icons.flight_takeoff_rounded, title: 'ما عندك رحلة بعد',
            body: 'أنشئ رحلتك الأولى وأنا أجهز لك المهام والحجوزات والميزانية والجدول.',
            action: 'إنشاء رحلة جديدة', onAction: () => go(context, const NewTripScreen()))))
      else ...[
        SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0), sliver: SliverList(delegate: SliverChildListDelegate([
          Transform.translate(offset: Offset.zero, child: GestureDetector(
            onTap: () => go(context, TripDetailScreen(tripId: t.id)),
            child: ClipRRect(borderRadius: BorderRadius.circular(24), child: SizedBox(height: 176,
              child: Stack(fit: StackFit.expand, children: [
                Image.asset(t.img, fit: BoxFit.cover),
                DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(.1), Colors.black.withOpacity(.75)], stops: const [.35, 1]))),
                Positioned(right: 16, left: 16, bottom: 14, child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('الرحلة القادمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
                      color: Colors.white.withOpacity(.92), fontWeight: FontWeight.w600)),
                    Text('${t.city}، ${t.country}', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 21,
                      fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('${dRange(t.start, t.end)} · ${ar(t.days)} أيام', style: TextStyle(fontFamily: 'Cairo',
                      fontSize: 11.5, color: Colors.white.withOpacity(.92))),
                  ])),
                ])),
                Positioned(left: 14, top: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(.55), borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(.28))),
                  child: Text('بعد ${ar(t.daysLeft)} يوم', style: const TextStyle(fontFamily: 'Cairo',
                    fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)))),
              ])))),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: StatTile(label: 'المهام', value: frac(ar(done), ar(s.tasksOf(t.id).length)),
              note: '${ar(open)} مفتوحة')),
            const SizedBox(width: 10),
            Expanded(child: StatTile(label: 'الميزانية', value: '${ar((t.spent / t.budget * 100).round())}%',
              note: money(t.spent))),
            const SizedBox(width: 10),
            Expanded(child: StatTile(label: 'الوثائق', value: frac(ar(docsReady), ar(s.docsOf(t.id).length)),
              note: 'جاهزة', accent: true)),
          ]),
          const SizedBox(height: 22),
          SecTitle('مهام اليوم', trailing: 'الكل', onTrailing: () => go(context, const TasksScreen())),
          TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
            for (final task in s.tasksOf(t.id).where((e) => !e.done).take(3).toList()) ...[
              ListRow(checked: task.done, title: task.title, meta: task.note,
                trailing: task.priority == 'عاجل' ? const Pill('عاجل', tone: Tone.danger) : null,
                onTap: () => go(context, TaskDetailScreen(taskId: task.id))),
              if (task != s.tasksOf(t.id).where((e) => !e.done).take(3).last) const Divider1(),
            ],
          ])),
          const SizedBox(height: 22),
          SecTitle('رحلتك القادمة', trailing: 'التفاصيل', onTrailing: () => go(context, TripDetailScreen(tripId: t.id))),
          TmCard(onTap: () => go(context, TripDetailScreen(tripId: t.id)), child: Column(children: [
            Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(15)),
                child: Icon(Icons.flight_takeoff_rounded, size: 22, color: p.primary)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t.city}، ${t.country}', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                Text('${dFull(t.start)} · ${ar(t.days)} أيام', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              ])),
              const Pill('مؤكدة', tone: Tone.ok),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Text('التقدم', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              const SizedBox(width: 10),
              Expanded(child: Progress(s.tasksOf(t.id).isEmpty ? 0 : done / s.tasksOf(t.id).length)),
              const SizedBox(width: 10),
              Text('${ar((done / (s.tasksOf(t.id).isEmpty ? 1 : s.tasksOf(t.id).length) * 100).round())}%',
                style: TextStyle(fontFamily: 'Tajawal', fontSize: 12, fontWeight: FontWeight.w800, color: p.primary)),
            ]),
          ])),
          const SizedBox(height: 20),
        ]))),
      ],
    ]);
  }
}
