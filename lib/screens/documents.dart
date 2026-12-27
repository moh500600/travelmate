import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';

class DocCard extends StatelessWidget {
  final Doc doc;
  final VoidCallback? onTap;
  const DocCard({super.key, required this.doc, this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final tone = doc.status == 'جاهز' ? Tone.ok : doc.status == 'قيد الإجراء' ? Tone.warn : Tone.danger;
    return TmCard(onTap: onTap, child: Row(children: [
      Container(width: 44, height: 44, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(14)),
        child: Icon(doc.type == 'جواز سفر' ? Icons.badge_rounded : doc.type == 'تأشيرة' ? Icons.approval_rounded
          : doc.type == 'تأمين' ? Icons.verified_user_rounded : Icons.confirmation_number_rounded, size: 21, color: p.primary)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(doc.title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
        Text(doc.expires == null ? doc.number : 'ينتهي ${dFull(doc.expires!)}',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
      Pill(doc.status, tone: tone),
    ]));
  }
}

class DocumentsScreen extends StatelessWidget {
  final String tripId;
  const DocumentsScreen({super.key, required this.tripId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final list = s.docsOf(tripId);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الوثائق', action: 'إضافة', onAction: () => go(context, AddDocScreen(tripId: tripId))),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        for (final d in list) ...[DocCard(doc: d, onTap: () => go(context, DocDetailScreen(docId: d.id))), const SizedBox(height: 12)],
        const SizedBox(height: 6),
        TmCard(color: p.warnBg, child: Row(children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: p.warn),
          const SizedBox(width: 8),
          Expanded(child: Text('تنبيه: جواز السفر ينتهي قبل ٦ أشهر من السفر — قد يُرفض الدخول.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.7, color: p.warn))),
        ])),
      ])),
    ]));
  }
}

class DocDetailScreen extends StatelessWidget {
  final String docId;
  const DocDetailScreen({super.key, required this.docId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final d = s.docs.firstWhere((e) => e.id == docId, orElse: () => s.docs.first);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تفاصيل الوثيقة'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        TmCard(padding: EdgeInsets.zero, child: Column(children: [
          Container(height: 120, decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF152A3D), Color(0xFF1C4A46)]),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            child: Center(child: Icon(Icons.description_rounded, size: 44, color: Colors.white.withOpacity(.55)))),
          Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
              Text('صورة واضحة للصفحة الأولى', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            ])),
            Pill(d.status, tone: d.status == 'جاهز' ? Tone.ok : Tone.warn),
          ])),
        ])),
        const SizedBox(height: 14),
        TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
          ListRow(title: 'رقم الوثيقة', meta: d.number),
          const Divider1(),
          ListRow(title: 'تاريخ الإصدار', meta: '١٢ مايو ٢٠١٧'),
          const Divider1(),
          ListRow(title: 'تاريخ الانتهاء', meta: d.expires == null ? '—' : dFull(d.expires!)),
          const Divider1(),
          ListRow(title: 'الصلاحية المتبقية', meta: d.expires == null ? '—'
            : '${ar(d.expires!.difference(DateTime.now()).inDays ~/ 30)} أشهر'),
        ])),
        const SizedBox(height: 14),
        TmCard(child: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.notifications_active_rounded, size: 19, color: p.primary)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تنبيه قبل الانتهاء', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            Text('قبل ٦٠ يوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted)),
          ])),
          Switch(value: true, onChanged: (_) {}, activeColor: p.primary),
        ])),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GradButton('استبدال', ghost: true, onTap: () {})),
          const SizedBox(width: 10),
          Expanded(child: GradButton('عرض الملف', onTap: () {})),
        ]),
      ])),
    ]));
  }
}

class AddDocScreen extends StatefulWidget {
  final String tripId;
  const AddDocScreen({super.key, required this.tripId});
  @override
  State<AddDocScreen> createState() => _AddDocState();
}

class _AddDocState extends State<AddDocScreen> {
  final number = TextEditingController();
  String type = 'جواز سفر';
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('إضافة وثيقة'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Text('نوع الوثيقة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['جواز سفر', 'تأشيرة', 'تأمين', 'أخرى'].map((k) =>
          Chip2(k, on: type == k, onTap: () => setState(() => type = k))).toList()),
        const SizedBox(height: 18),
        Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
          child: TextField(controller: number, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(hintText: 'رقم الوثيقة', border: InputBorder.none, contentPadding: const EdgeInsets.all(16),
              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted)))),
        const SizedBox(height: 14),
        TmCard(child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(13)),
            child: Icon(Icons.photo_camera_rounded, size: 20, color: p.primary)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تصوير أو رفع صورة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            Text('JPG أو PDF', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted)),
          ])),
        ])),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: GradButton('حفظ الوثيقة', onTap: () {
        s.addDoc(Doc(id: 'd${DateTime.now().millisecondsSinceEpoch}', tripId: widget.tripId, type: type,
          title: type == 'جواز سفر' ? 'جواز السفر' : type, number: number.text.isEmpty ? '—' : number.text,
          expires: DateTime.now().add(const Duration(days: 800))));
        Navigator.of(context).pop();
      })),
    ]));
  }
}
