import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'extra.dart';

class ScheduleScreen extends StatelessWidget {
  final String tripId;
  const ScheduleScreen({super.key, required this.tripId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final list = s.activitiesOf(tripId);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('جدول الرحلة', action: 'التقويم', onAction: () => go(context, CalendarScreen(tripId: tripId))),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        SizedBox(height: 150, child: Stack(fit: StackFit.expand, children: [
          ClipRRect(borderRadius: BorderRadius.circular(20), child: Container(color: p.chip)),
          Positioned(right: 24, top: 34, child: Transform.rotate(angle: -.18, child: Container(width: 130, height: 7,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.55), borderRadius: BorderRadius.circular(4))))),
          Positioned(right: 40, top: 62, child: Transform.rotate(angle: .42, child: Container(width: 150, height: 5,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.4), borderRadius: BorderRadius.circular(4))))),
          Positioned(left: 18, bottom: 44, child: Transform.rotate(angle: .12, child: Container(width: 120, height: 6,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.5), borderRadius: BorderRadius.circular(4))))),
          Positioned(left: 40, top: 26, child: Transform.rotate(angle: -.6, child: Container(width: 90, height: 4,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.32), borderRadius: BorderRadius.circular(4))))),
          Positioned(left: 96, bottom: 18, child: Transform.rotate(angle: .95, child: Container(width: 80, height: 4,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.32), borderRadius: BorderRadius.circular(4))))),
          Positioned(right: 150, bottom: 26, child: Container(width: 46, height: 30,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.22), borderRadius: BorderRadius.circular(6)))),
          Positioned(right: 30, top: 20, child: Container(width: 34, height: 24,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(6)))),
          Positioned(right: 112, top: 54, child: Icon(Icons.location_on_rounded, size: 26, color: p.primary)),
          Positioned(left: 22, bottom: 16, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(6)),
            child: Text('الفندق', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: p.ink)))),
        ])),
        const SizedBox(height: 18),
        SecTitle('أنشطة اليوم', trailing: '${ar(list.length)}'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          for (var i = 0; i < list.length; i++) ...[
            ListRow(icon: list[i].status == 'تذكرة' ? Icons.local_activity_rounded : Icons.schedule_rounded,
              title: '${list[i].time} — ${list[i].title}', meta: list[i].place,
              trailing: list[i].status == 'تذكرة' ? const Pill('تذكرة', tone: Tone.warn) : const Pill('مؤكد', tone: Tone.ok)),
            if (i < list.length - 1) const Divider1(),
          ],
        ])),
      ])),
    ]));
  }
}

class AddActivityScreen extends StatefulWidget {
  final String tripId;
  const AddActivityScreen({super.key, required this.tripId});
  @override
  State<AddActivityScreen> createState() => _AddActivityState();
}

class _AddActivityState extends State<AddActivityScreen> {
  final title = TextEditingController();
  final place = TextEditingController();
  final time = TextEditingController(text: '١٠:٠٠');
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('نشاط جديد'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        FieldTile(label: 'النشاط', value: title.text.isEmpty ? 'زيارة آيا صوفيا' : title.text),
        const SizedBox(height: 12),
        FieldTile(label: 'الوقت', value: time.text, icon: Icons.schedule_rounded),
        const SizedBox(height: 12),
        FieldTile(label: 'المكان', value: place.text.isEmpty ? 'الفاتح' : place.text, icon: Icons.location_on_rounded),
        const SizedBox(height: 18),
        Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
          child: TextField(controller: title, onChanged: (_) => setState(() {}), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(hintText: 'اسم النشاط', border: InputBorder.none, contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted)))),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: GradButton('إضافة للجدول', onTap: () {
        s.addActivity(Activity(id: 'a${DateTime.now().millisecondsSinceEpoch}', tripId: widget.tripId,
          title: title.text.isEmpty ? 'نشاط جديد' : title.text, time: time.text,
          place: place.text.isEmpty ? 'إسطنبول' : place.text));
        Navigator.of(context).pop();
      })),
    ]));
  }
}
