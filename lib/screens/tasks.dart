import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'extra.dart';

class TasksScreen extends StatefulWidget {
  final String? tripId;
  const TasksScreen({super.key, this.tripId});
  @override
  State<TasksScreen> createState() => _TasksState();
}

class _TasksState extends State<TasksScreen> {
  int filter = 0; // 0 الكل 1 اليوم 2 المتأخرة 3 المكتملة
  static const filters = ['الكل', 'اليوم', 'متأخرة', 'مكتملة'];

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final all = widget.tripId == null ? s.tasks : s.tasksOf(widget.tripId!);
    final now = DateTime.now();
    final list = all.where((t) {
      switch (filter) {
        case 1: return t.due != null && t.due!.day == now.day && t.due!.month == now.month && !t.done;
        case 2: return t.due != null && t.due!.isBefore(now) && !t.done;
        case 3: return t.done;
        default: return true;
      }
    }).toList();
    final done = all.where((e) => e.done).length;

    return Scaffold(backgroundColor: p.bg, body: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: TealHeader(title: 'المهام', kicker: '${ar(all.length)} مهمة · ${ar(done)} مكتملة',
        trailing: Row(children: [
          HeaderIcon(Icons.list_alt_rounded, onTap: () => go(context, const ListsScreen())),
          HeaderIcon(Icons.add_rounded, onTap: () => go(context, TaskEditScreen(tripId: widget.tripId ?? s.activeTrip.id))),
        ]),
        bottom: Padding(padding: const EdgeInsets.only(top: 16), child: Row(children: [
          for (var i = 0; i < filters.length; i++) ...[
            Chip2(filters[i], on: filter == i, onTap: () => setState(() => filter = i)),
            const SizedBox(width: 8),
          ],
        ])))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0), sliver: SliverToBoxAdapter(child:
        TmCard(padding: const EdgeInsets.all(16), child: Column(children: [
          Row(children: [
            Text('نسبة الإنجاز', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
            const Spacer(),
            Text('${ar(all.isEmpty ? 0 : (done / all.length * 100).round())}%',
              style: TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w800, color: p.primary)),
          ]),
          const SizedBox(height: 10),
          Progress(all.isEmpty ? 0 : done / all.length),
        ])))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 30), sliver: SliverList(
        delegate: SliverChildListDelegate([
          for (final t in list) ...[
            TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), onTap: () => go(context, TaskDetailScreen(taskId: t.id)),
              child: ListRow(checked: t.done, title: t.title, meta: '${t.list} · ${t.note}',
                trailing: t.priority == 'عاجل' ? const Pill('عاجل', tone: Tone.danger)
                  : t.priority == 'متوسط' ? const Pill('متوسط', tone: Tone.warn) : null,
                onTap: () { s.toggleTask(t); setState(() {}); })),
            const SizedBox(height: 10),
          ],
          if (list.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(child: Text('ما في مهام في هذا التصنيف', style: TextStyle(fontFamily: 'Cairo', color: p.muted)))),
        ]))),
    ]));
  }
}

class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});
  @override
  State<TaskDetailScreen> createState() => _TaskDetailState();
}

class _TaskDetailState extends State<TaskDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.tasks.firstWhere((e) => e.id == widget.taskId, orElse: () => s.tasks.first);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تفاصيل المهمة', action: 'حذف', onAction: () { s.deleteTask(t); Navigator.of(context).pop(); }),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(t.title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 19,
              fontWeight: FontWeight.w800, color: p.ink))),
            Pill(t.priority, tone: t.priority == 'عاجل' ? Tone.danger : t.priority == 'متوسط' ? Tone.warn : Tone.ghost),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.folder_rounded, size: 16, color: p.muted), const SizedBox(width: 6),
            Text(t.list, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            const SizedBox(width: 14),
            Icon(Icons.schedule_rounded, size: 16, color: p.muted), const SizedBox(width: 6),
            Text(t.due == null ? 'بدون موعد' : dFull(t.due!), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
          ]),
        ])),
        const SizedBox(height: 14),
        SecTitle('الملاحظات'),
        TmCard(child: Text(t.note.isEmpty ? 'لا ملاحظات' : t.note, style: TextStyle(fontFamily: 'Cairo',
          fontSize: 13, height: 1.8, color: p.ink))),
        const SizedBox(height: 14),
        SecTitle('المرفقات', trailing: '٢'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(icon: Icons.image_rounded, title: 'صورة شخصية.jpg', meta: '١٢٤ كيلوبايت'),
          const Divider1(),
          ListRow(icon: Icons.picture_as_pdf_rounded, title: 'كشف حساب.pdf', meta: '٢٠٨ كيلوبايت'),
        ])),
        const SizedBox(height: 20),
        GradButton(t.done ? 'إرجاع كغير مكتملة' : 'تم إنجاز المهمة', accent: !t.done,
          onTap: () { s.toggleTask(t); setState(() {}); }),
      ])),
    ]));
  }
}

class TaskEditScreen extends StatefulWidget {
  final String tripId;
  const TaskEditScreen({super.key, required this.tripId});
  @override
  State<TaskEditScreen> createState() => _TaskEditState();
}

class _TaskEditState extends State<TaskEditScreen> {
  final title = TextEditingController();
  final note = TextEditingController();
  String list = 'سفر', priority = 'عادي';
  DateTime? due = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مهمة جديدة'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
          child: TextField(controller: title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(hintText: 'اسم المهمة', border: InputBorder.none, contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted)))),
        const SizedBox(height: 14),
        Text('القائمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['سفر', 'وثائق', 'حجوزات', 'ميزانية'].map((k) =>
          Chip2(k, on: list == k, onTap: () => setState(() => list = k))).toList()),
        const SizedBox(height: 18),
        Text('الأولوية', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['عادي', 'متوسط', 'عاجل'].map((k) =>
          Chip2(k, on: priority == k, onTap: () => setState(() => priority = k))).toList()),
        const SizedBox(height: 18),
        FieldTile(label: 'الموعد', value: due == null ? 'بدون موعد' : dFull(due!), icon: Icons.calendar_month_rounded),
        const SizedBox(height: 14),
        Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
          child: TextField(controller: note, maxLines: 3, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink),
            decoration: InputDecoration(hintText: 'ملاحظات', border: InputBorder.none, contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted)))),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: GradButton('حفظ المهمة', onTap: () {
        if (title.text.trim().isEmpty) return;
        s.addTask(Task(id: 'k${DateTime.now().millisecondsSinceEpoch}', tripId: widget.tripId,
          title: title.text.trim(), note: note.text.trim(), list: list, priority: priority, due: due));
        Navigator.of(context).pop();
      })),
    ]));
  }
}
