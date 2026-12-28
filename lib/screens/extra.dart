import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../store.dart';
import '../services.dart';
import '../ui.dart';

// ============================================================ archive
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final list = s.trips.where((t) => t.archived).toList();
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('المؤرشفة', action: 'استعادة الكل'),
      Expanded(child: list.isEmpty
        ? EmptyState(icon: Icons.inventory_2_outlined, title: 'لا رحلات مؤرشفة',
            body: 'الرحلات التي تنتهي وتؤرشفها تبقى هنا، تقدر تستعيدها أو تحذفها في أي وقت.')
        : ListView(padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 28), children: [
            for (final t in list) ...[
              TmCard(padding: const EdgeInsets.all(14), child: Column(children: [
                Row(children: [
                  Container(width: 48, height: 48, decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14), image: DecorationImage(image: AssetImage(t.img), fit: BoxFit.cover))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${t.city}، ${t.country}', style: TextStyle(fontFamily: 'Tajawal',
                      fontSize: 15.5, fontWeight: FontWeight.w800, color: p.ink)),
                    const SizedBox(height: 2),
                    Text('${dRange(t.start, t.end)} · ${ar(t.days)} أيام', style: TextStyle(
                      fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
                  ])),
                  Pill('مؤرشفة', tone: Tone.ghost),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: GradButton('استعادة', ghost: true, onTap: () {
                    s.setArchived(t, false);
                    Navigator.of(context).maybePop();
                  })),
                  const SizedBox(width: 10),
                  Expanded(child: GradButton('حذف', ghost: true, onTap: () {
                    s.removeTrip(t);
                    Navigator.of(context).maybePop();
                  })),
                ]),
              ])),
              const SizedBox(height: 12),
            ],
          ])),
    ]));
  }
}

// ============================================================ manage trip
class ManageTripScreen extends StatelessWidget {
  final String tripId;
  const ManageTripScreen({super.key, required this.tripId});

  void _edit(BuildContext context, AppState s, Trip t) {
    final title = TextEditingController(text: t.title);
    final city = TextEditingController(text: t.city);
    final country = TextEditingController(text: t.country);
    final budget = TextEditingController(text: t.budget.toStringAsFixed(0));
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('تعديل الرحلة', style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'اسم الرحلة')),
        const SizedBox(height: 10),
        TextField(controller: city, decoration: const InputDecoration(labelText: 'المدينة')),
        const SizedBox(height: 10),
        TextField(controller: country, decoration: const InputDecoration(labelText: 'الدولة')),
        const SizedBox(height: 10),
        TextField(controller: budget, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'الميزانية (ر.س)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        TextButton(onPressed: () {
          s.updateTrip(t, title: title.text, city: city.text, country: country.text,
            budget: double.tryParse(budget.text));
          Navigator.pop(ctx);
        }, child: const Text('حفظ')),
      ]));
  }

  void _share(BuildContext context, AppState s, Trip t) {
    final text = s.sharePayload(t);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('مشاركة الرحلة', style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800)),
      content: SizedBox(width: 360, child: SingleChildScrollView(
        child: SelectableText(text, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.7)))),
      actions: [
        TextButton(onPressed: () {
          Clipboard.setData(ClipboardData(text: text));
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النسخ')));
        }, child: const Text('نسخ')),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.byId(tripId)!;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('إدارة الرحلة'),
      Expanded(child: PagePad(children: [
        TmCard(padding: const EdgeInsets.all(14), child: Row(children: [
          Container(width: 54, height: 54, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            image: DecorationImage(image: AssetImage(t.img), fit: BoxFit.cover))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t.city}، ${t.country}', style: TextStyle(fontFamily: 'Tajawal', fontSize: 16,
              fontWeight: FontWeight.w800, color: p.ink)),
            Text('${dRange(t.start, t.end)} · ${t.kind}', style: TextStyle(fontFamily: 'Cairo',
              fontSize: 11.5, color: p.muted)),
          ])),
        ])),
        const SizedBox(height: 18),
        SecTitle('خيارات'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(icon: Icons.edit_rounded, title: 'تعديل بيانات الرحلة', meta: 'الاسم، المدينة، الميزانية',
            chevron: true, onTap: () => _edit(context, s, t)),
          const Divider1(),
          ListRow(icon: Icons.share_rounded, title: 'مشاركة الرحلة', meta: 'نص جاهز للنسخ أو الإرسال',
            chevron: true, onTap: () => _share(context, s, t)),
          const Divider1(),
          ListRow(icon: Icons.copy_all_rounded, title: 'نسخ الرحلة', meta: 'نفس المهام كرحلة جديدة',
            chevron: true, onTap: () {
              final copy = s.duplicateTrip(t);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('أُنشئت «${copy.title}»')));
            }),
          const Divider1(),
          ListRow(icon: Icons.inventory_2_outlined, title: 'أرشفة الرحلة', meta: 'تختفي من الرئيسية', chevron: true,
            onTap: () { s.setArchived(t, true); Navigator.of(context).maybePop(); }),
        ])),
        const SizedBox(height: 18),
        SecTitle('منطقة الخطر'),
        TmCard(color: p.danger.withOpacity(.07), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListRow(icon: Icons.delete_outline_rounded, title: 'حذف الرحلة', meta: 'لا يمكن الرجوع بعد الحذف',
            iconColor: p.danger, onTap: () { s.removeTrip(t); Navigator.of(context).maybePop(); })),
      ])),
    ]));
  }
}

// ============================================================ lists
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  void _newList(BuildContext context, AppState s) {
    final c = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('قائمة جديدة', style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800)),
      content: TextField(controller: c, autofocus: true,
        decoration: const InputDecoration(hintText: 'اسم القائمة')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        TextButton(onPressed: () { s.addList(c.text); Navigator.pop(ctx); }, child: const Text('إضافة')),
      ]));
  }

  void _edit(BuildContext context, AppState s, String name) {
    final c = TextEditingController(text: name);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(name, style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800)),
      content: TextField(controller: c, autofocus: true,
        decoration: const InputDecoration(hintText: 'الاسم الجديد')),
      actions: [
        TextButton(onPressed: () { s.deleteList(name); Navigator.pop(ctx); },
          child: const Text('حذف', style: TextStyle(color: Color(0xFFD64545)))),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        TextButton(onPressed: () { s.renameList(name, c.text); Navigator.pop(ctx); }, child: const Text('حفظ')),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final icons = {'سفر': Icons.luggage_rounded, 'وثائق': Icons.badge_rounded,
      'حجوزات': Icons.confirmation_number_rounded, 'ميزانية': Icons.account_balance_wallet_rounded};
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('قوائم وفئات', action: 'قائمة جديدة', onAction: () => _newList(context, s)),
      Expanded(child: PagePad(children: [
        for (final name in s.lists) ...[
          GestureDetector(
            onLongPress: () => _edit(context, s, name),
            child: TmCard(child: Column(children: [
              Row(children: [
                RoundIcon(icons[name] ?? Icons.list_alt_rounded),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: TextStyle(fontFamily: 'Tajawal', fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
                  Text('${ar(s.tasks.where((x) => x.list == name && x.done).length)} من ${ar(s.tasks.where((x) => x.list == name).length)} مكتملة',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
                ])),
                Text('${ar(((s.tasks.where((x) => x.list == name && x.done).length / (s.tasks.where((x) => x.list == name).length == 0 ? 1 : s.tasks.where((x) => x.list == name).length)) * 100).round())}٪',
                  style: TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w800, color: p.primary)),
              ]),
              const SizedBox(height: 12),
              Progress(s.tasks.where((x) => x.list == name && x.done).length /
                (s.tasks.where((x) => x.list == name).length == 0 ? 1 : s.tasks.where((x) => x.list == name).length)),
            ])),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 6),
        GradButton('قائمة جديدة', onTap: () => _newList(context, s)),
        const SizedBox(height: 8),
        Text('اضغط مطوّلاً على أي قائمة لتغيير اسمها أو حذفها',
          textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ============================================================ attachments + repeat
class AttachmentsScreen extends StatefulWidget {
  const AttachmentsScreen({super.key});
  @override
  State<AttachmentsScreen> createState() => _AttachState();
}
class _AttachState extends State<AttachmentsScreen> {
  bool daily = true, reminder = false;
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('مرفقات وتكرار'),
      Expanded(child: PagePad(children: [
        SecTitle('المرفقات'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: const [
          ListRow(icon: Icons.picture_as_pdf_rounded, title: 'تأشيرة-تركيا.pdf', meta: '٢٤٠ كيلوبايت · أمس'),
          Divider1(),
          ListRow(icon: Icons.image_rounded, title: 'جواز-السفر.jpg', meta: '٨١٠ كيلوبايت · ٢٤ ديسمبر'),
          Divider1(),
          ListRow(icon: Icons.description_rounded, title: 'خطة-الرحلة.docx', meta: '٦٤ كيلوبايت · ٢١ ديسمبر'),
        ])),
        const SizedBox(height: 12),
        GradButton('إضافة مرفق', ghost: true, onTap: () async {
          final path = await pickAttachmentPath();
          if (path == null) return;
          final id = s.activeTrip.id;
          s.attachTo('trip:$id', path);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('أُضيف: ${path.split('/').last}')));
          }
        }),
        if (s.attachments['trip:${s.activeTrip.id}'] != null) ...[
          const SizedBox(height: 10),
          for (final f in s.attachments['trip:${s.activeTrip.id}']!) ...[
            TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: ListRow(icon: Icons.attach_file_rounded, title: f.split('/').last, meta: f,
                trailing: IconButton(icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
                  onPressed: () => s.detachFrom('trip:${s.activeTrip.id}', f)))),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 22),
        SecTitle('التكرار'),
        TmCard(child: Column(children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تكرار يومي', style: TextStyle(fontFamily: 'Tajawal', fontSize: 14.5, fontWeight: FontWeight.w800, color: p.ink)),
              Text('تُنشأ نسخة كل يوم حتى تاريخ السفر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            ])),
            Switch(value: daily, activeColor: p.primary, onChanged: (v) => setState(() => daily = v)),
          ]),
          const Divider1(),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تذكير قبل الموعد', style: TextStyle(fontFamily: 'Tajawal', fontSize: 14.5, fontWeight: FontWeight.w800, color: p.ink)),
              Text('إشعار قبل ساعتين من كل مهمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            ])),
            Switch(value: reminder, activeColor: p.primary, onChanged: (v) => setState(() => reminder = v)),
          ]),
        ])),
      ])),
    ]));
  }
}

// ============================================================ booking detail
class BookingDetailScreen extends StatelessWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    Booking b = s.bookings.first;
    for (final x in s.bookings) {
      if (x.id == bookingId) b = x;
    }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('تفاصيل الحجز', action: 'تعديل'),
      Expanded(child: PagePad(children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
          gradient: p.tealButton, borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: p.primary2.withOpacity(.32), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -12)]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(b.type == 'طيران' ? Icons.flight_takeoff_rounded : b.type == 'فندق'
                ? Icons.hotel_rounded : Icons.verified_user_rounded, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              Text(b.type, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
              const Spacer(),
              Pill(b.status, tone: Tone.ok),
            ]),
            const SizedBox(height: 10),
            Text(b.title, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 22,
              fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 4),
            Text('${dFull(b.date)} · ${b.ref}', style: TextStyle(fontFamily: 'Cairo',
              fontSize: 12, color: Colors.white.withOpacity(.9))),
            const SizedBox(height: 16),
            Row(children: [
              Text(money(b.price), style: const TextStyle(fontFamily: 'Tajawal', fontSize: 20,
                fontWeight: FontWeight.w800, color: Colors.white)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.2), borderRadius: BorderRadius.circular(10)),
                child: const Text('عرض التذكرة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11,
                  fontWeight: FontWeight.w700, color: Colors.white))),
            ]),
          ])),
        const SizedBox(height: 18),
        SecTitle('التفاصيل'),
        TmCard(padding: const EdgeInsets.all(14), child: Column(children: [
          FieldTile(label: 'رقم الحجز', value: '#${b.ref}', icon: Icons.tag_rounded),
          const SizedBox(height: 10),
          FieldTile(label: 'التاريخ', value: dFull(b.date), icon: Icons.event_rounded),
          const SizedBox(height: 10),
          FieldTile(label: 'الحالة', value: b.status, icon: Icons.verified_rounded),
        ])),
        const SizedBox(height: 18),
        SecTitle('الملفات'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: const [
          ListRow(icon: Icons.picture_as_pdf_rounded, title: 'تذكرة-الطيران.pdf', meta: '٢٤٠ كيلوبايت', chevron: true),
          Divider1(),
          ListRow(icon: Icons.receipt_long_rounded, title: 'فاتورة-الفندق.pdf', meta: '١٨٠ كيلوبايت', chevron: true),
        ])),
        const SizedBox(height: 18),
        GradButton('إضافة إلى التقويم', onTap: () async {
          await addBookingToCalendar(b);
        }),
      ])),
    ]));
  }
}

// ============================================================ calendar
class CalendarScreen extends StatelessWidget {
  final String tripId;
  const CalendarScreen({super.key, required this.tripId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.byId(tripId)!;
    final acts = s.activitiesOf(tripId);
    final daysInMonth = DateTime(t.start.year, t.start.month + 1, 0).day;
    final firstWeekday = DateTime(t.start.year, t.start.month, 1).weekday;
    final busy = <int>{for (final a in acts) ...{t.start.day, t.start.day + 1, t.start.day + 3}};
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('التقويم · ${arMonths[t.start.month - 1]}'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(children: [
          Row(children: [
            for (final d in const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'])
              Expanded(child: Center(child: Text(d, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5,
                fontWeight: FontWeight.w700, color: p.muted)))),
          ]),
          const SizedBox(height: 10),
          GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 7, childAspectRatio: 1, children: [
              for (var i = 1; i < firstWeekday; i++) const SizedBox(),
              for (var d = 1; d <= daysInMonth; d++)
                Container(margin: const EdgeInsets.all(2), decoration: BoxDecoration(
                  color: busy.contains(d) ? p.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(11)),
                  child: Center(child: Text(ar(d), style: TextStyle(fontFamily: 'Cairo', fontSize: 12,
                    fontWeight: busy.contains(d) ? FontWeight.w700 : FontWeight.w500,
                    color: busy.contains(d) ? Colors.white : p.ink)))),
            ]),
        ])),
        const SizedBox(height: 18),
        SecTitle('أيام فيها أنشطة', trailing: '${ar(acts.length)}'),
        for (final a in acts) ...[
          TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: ListRow(
            icon: Icons.schedule_rounded, title: a.title, meta: '${a.time} · ${a.place}')),
          const SizedBox(height: 10),
        ],
      ])),
    ]));
  }
}

// ============================================================ proposed plan
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final items = <(String, String, String)>[
      ('اليوم ١', 'الوصول وتسجيل الدخول', 'مطار إسطنبول · ٩:٣٠ ص'),
      ('اليوم ٢', 'السلطان أحمد وآيا صوفيا', '٨:٠٠ ص – ١:٠٠ م'),
      ('اليوم ٣', 'البوسفور والغرافاتا', '٤:٠٠ م – ٩:٠٠ م'),
      ('اليوم ٤', 'بازار الكبير وجولة داخل المدينة', '١٠:٠٠ ص – ٤:٠٠ م'),
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('خطة مقترحة', action: 'تعديل'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary.withOpacity(.08), child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.auto_awesome_rounded, size: 20, color: p.primary)),
          const SizedBox(width: 12),
          Expanded(child: Text('خطة ${ar(t.days)} أيام لـ${t.city}، جاهزة للتعديل. أضفها كمهام أو عدّل الأيام قبل الحفظ.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.7, color: p.ink))),
        ])),
        const SizedBox(height: 18),
        SecTitle('الأيام'),
        for (final it in items) ...[
          TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: ListRow(
            icon: Icons.place_rounded, title: it.$2, meta: '${it.$1} · ${it.$3}', chevron: true)),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        SecTitle('الميزانية المقترحة'),
        TmCard(child: Column(children: [
          Row(children: [
            Text('الإجمالي', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink)),
            const Spacer(),
            Text(money(t.budget), style: TextStyle(fontFamily: 'Tajawal', fontSize: 15,
              fontWeight: FontWeight.w800, color: p.primary)),
          ]),
          const SizedBox(height: 10),
          Progress(.62),
        ])),
        const SizedBox(height: 18),
        GradButton('إضافة الخطة للرحلة', onTap: () => Navigator.of(context).maybePop()),
      ])),
    ]));
  }
}

// ============================================================ compare trips
class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final trips = s.trips.where((t) => !t.archived).toList();
    final maxv = trips.fold<double>(1, (m, t) => t.budget > m ? t.budget : m);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('مقارنة الرحلات'),
      Expanded(child: PagePad(children: [
        SecTitle('الميزانية مقابل المصروف'),
        for (final t in trips) ...[
          TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('${t.city}، ${t.country}', style: TextStyle(fontFamily: 'Tajawal', fontSize: 14.5,
                fontWeight: FontWeight.w800, color: p.ink)),
              const Spacer(),
              Text('${ar(((t.spent / t.budget) * 100).round())}٪', style: TextStyle(fontFamily: 'Tajawal',
                fontSize: 13, fontWeight: FontWeight.w800, color: t.spent > t.budget ? p.danger : p.primary)),
            ]),
            const SizedBox(height: 10),
            Stack(children: [
              Container(height: 10, decoration: BoxDecoration(color: p.track, borderRadius: BorderRadius.circular(99))),
              FractionallySizedBox(widthFactor: (t.budget / maxv).clamp(0.02, 1.0), child: Container(height: 10,
                decoration: BoxDecoration(color: p.primary.withOpacity(.25), borderRadius: BorderRadius.circular(99)))),
            ]),
            const SizedBox(height: 6),
            FractionallySizedBox(widthFactor: (t.spent / maxv).clamp(0.02, 1.0), child: Container(height: 10,
              decoration: BoxDecoration(gradient: p.tealButton, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 10),
            Row(children: [
              Text('مصروف ${money(t.spent)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              const Spacer(),
              Text('ميزانية ${money(t.budget)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            ]),
          ])),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 6),
        SecTitle('ملخص السنة'),
        TmCard(child: Column(children: [
          FieldTile(label: 'عدد الرحلات', value: ar(trips.length), icon: Icons.flight_takeoff_rounded),
          const SizedBox(height: 10),
          FieldTile(label: 'إجمالي المصروف', value: money(trips.fold<double>(0, (a, t) => a + t.spent)),
            icon: Icons.account_balance_wallet_rounded),
        ])),
      ])),
    ]));
  }
}

// ============================================================ settings
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsState();
}
class _SettingsState extends State<SettingsScreen> {
  bool notif = true, offline = true, biometric = false;
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      const BackBar('الإعدادات'),
      Expanded(child: PagePad(children: [
        SecTitle('العرض'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(icon: Icons.dark_mode_rounded, title: 'الوضع الليلي', meta: 'نهاري / ليلي',
            trailing: Switch(value: s.night, activeColor: p.primary, onChanged: (_) => s.toggleNight())),
          const Divider1(),
          ListRow(icon: Icons.language_rounded, title: 'اللغة', meta: 'العربية · RTL', chevron: true),
          const Divider1(),
          ListRow(icon: Icons.payments_rounded, title: 'العملة', meta: 'ريال سعودي (ر.س)', chevron: true),
        ])),
        const SizedBox(height: 18),
        SecTitle('الإشعارات والبيانات'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(icon: Icons.notifications_active_rounded, title: 'إشعارات المهام',
            trailing: Switch(value: notif, activeColor: p.primary, onChanged: (v) => setState(() => notif = v))),
          const Divider1(),
          ListRow(icon: Icons.cloud_off_rounded, title: 'عمل بدون إنترنت',
            trailing: Switch(value: offline, activeColor: p.primary, onChanged: (v) => setState(() => offline = v))),
          const Divider1(),
          ListRow(icon: Icons.fingerprint_rounded, title: 'قفل بالبصمة', meta: 'يُطلب عند فتح التطبيق',
            trailing: Switch(value: s.biometricLock, activeColor: p.primary, onChanged: (v) async {
              if (!v) { setState(() => biometric = false); s.setBiometricLock(false); return; }
              final can = await canUseBiometrics();
              if (!can) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جهازك ما يدعم البصمة')));
                }
                return;
              }
              final ok = await authenticateBiometric();
              if (ok) { setState(() => biometric = true); s.setBiometricLock(true); }
            })),
        ])),
        const SizedBox(height: 18),
        SecTitle('الحساب'),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(icon: Icons.person_rounded, title: 'البيانات الشخصية', meta: s.email, chevron: true),
          const Divider1(),
          ListRow(icon: Icons.workspace_premium_rounded, title: 'الاشتراك', meta: 'الخطة المجانية', chevron: true),
          const Divider1(),
          ListRow(icon: Icons.logout_rounded, title: 'تسجيل الخروج', iconColor: p.danger, onTap: s.signOut),
        ])),
      ])),
    ]));
  }
}
