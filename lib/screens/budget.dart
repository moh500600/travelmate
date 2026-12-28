import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';

class BudgetScreen extends StatelessWidget {
  final String tripId;
  const BudgetScreen({super.key, required this.tripId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.byId(tripId)!;
    final list = s.expensesOf(tripId);
    final byCat = <String, double>{};
    for (final e in list) {
      byCat[e.category] = (byCat[e.category] ?? 0) + e.amount;
    }
    final left = t.budget - t.spent;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الميزانية', action: 'مصروف', onAction: () => go(context, AddExpenseScreen(tripId: tripId))),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF0ABDBF), Color(0xFF068C90)]), borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: const Color(0xFF068C90).withOpacity(.35), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -10)]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('المصروف حتى الآن', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.88))),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(money(t.spent), style: const TextStyle(fontFamily: 'Tajawal', fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(width: 8),
              Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('من ${money(t.budget)}',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.85)))),
            ]),
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(99), child: Stack(children: [
              Container(height: 7, color: Colors.white.withOpacity(.25)),
              FractionallySizedBox(widthFactor: (t.spent / t.budget).clamp(0, 1), child: Container(height: 7,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)))),
            ])),
            const SizedBox(height: 10),
            Text('باقي لك ${money(left)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12,
              fontWeight: FontWeight.w700, color: Colors.white.withOpacity(.95))),
          ])),
        const SizedBox(height: 18),
        SecTitle('التوزيع على البنود'),
        TmCard(child: Column(children: [
          for (final e in byCat.entries) ...[
            Row(children: [
              Text(e.key, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink)),
              const Spacer(),
              Text(money(e.value), style: TextStyle(fontFamily: 'Tajawal', fontSize: 12.5, fontWeight: FontWeight.w800, color: p.muted)),
            ]),
            const SizedBox(height: 6),
            Progress(e.value / t.spent, h: 7),
            const SizedBox(height: 12),
          ],
        ])),
        const SizedBox(height: 18),
        SecTitle('المصروفات', trailing: '${ar(list.length)}'),
        for (final e in list) ...[
          TmCard(tight: true, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2), child: ListRow(
            icon: e.category == 'طيران' ? Icons.flight_takeoff_rounded : e.category == 'إقامة' ? Icons.hotel_rounded
              : e.category == 'وثائق' ? Icons.folder_rounded : Icons.shopping_bag_rounded,
            title: e.title, meta: '${e.category} · ${dShort(e.date)}',
            trailing: Text(money(e.amount), style: TextStyle(fontFamily: 'Tajawal', fontSize: 13,
              fontWeight: FontWeight.w800, color: p.ink)))),
          const SizedBox(height: 10),
        ],
      ])),
    ]));
  }
}

class AddExpenseScreen extends StatefulWidget {
  final String tripId;
  const AddExpenseScreen({super.key, required this.tripId});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpenseScreen> {
  final title = TextEditingController();
  final amount = TextEditingController();
  String cat = 'طيران';
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مصروف جديد'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Text('البند', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['طيران', 'إقامة', 'طعام', 'وثائق', 'أخرى'].map((k) =>
          Chip2(k, on: cat == k, onTap: () => setState(() => cat = k))).toList()),
        const SizedBox(height: 18),
        _field(p, 'الوصف', title, 'مثال: تذاكر الطيران'),
        const SizedBox(height: 12),
        _field(p, 'المبلغ', amount, '٠'),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: GradButton('حفظ المصروف', onTap: () {
        final v = double.tryParse(amount.text);
        if (v == null) return;
        s.addExpense(Expense(id: 'e${DateTime.now().millisecondsSinceEpoch}', tripId: widget.tripId,
          title: title.text.isEmpty ? cat : title.text, category: cat, amount: v, date: DateTime.now()));
        Navigator.of(context).pop();
      })),
    ]));
  }
  Widget _field(Palette p, String label, TextEditingController c, String hint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
      const SizedBox(height: 6),
      Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
        child: TextField(controller: c, keyboardType: TextInputType.number, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
          decoration: InputDecoration(hintText: hint, border: InputBorder.none, contentPadding: const EdgeInsets.all(16),
            hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted)))),
    ]);
}
