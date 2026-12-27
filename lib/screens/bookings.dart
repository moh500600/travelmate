import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'extra.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onTap;
  const BookingCard({super.key, required this.booking, this.onTap});
  IconData get icon => booking.type == 'طيران' ? Icons.flight_takeoff_rounded
      : booking.type == 'فندق' ? Icons.hotel_rounded
      : booking.type == 'تأمين' ? Icons.verified_user_rounded : Icons.confirmation_number_rounded;

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return TmCard(onTap: onTap, child: Column(children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, size: 20, color: p.primary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(booking.title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
          Text('${booking.ref} · ${dShort(booking.date)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
        ])),
        Pill(booking.status, tone: booking.status == 'مؤكد' ? Tone.ok : Tone.warn),
      ]),
      const SizedBox(height: 12),
      Container(height: 1, color: p.line),
      const SizedBox(height: 10),
      Row(children: [
        Text(booking.type, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
        const Spacer(),
        Text(money(booking.price), style: TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w800, color: p.ink)),
      ]),
    ]));
  }
}

class BookingsScreen extends StatelessWidget {
  final String tripId;
  const BookingsScreen({super.key, required this.tripId});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final list = s.bookingsOf(tripId);
    final total = list.fold<double>(0, (a, b) => a + b.price);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الحجوزات', action: 'حجز جديد', onAction: () => go(context, AddBookingScreen(tripId: tripId))),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        TmCard(child: Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.confirmation_number_rounded, size: 21, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('إجمالي الحجوزات', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            Text(money(total), style: TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w800, color: p.ink)),
          ])),
          Pill('${ar(list.length)} حجوزات', tone: Tone.teal),
        ])),
        const SizedBox(height: 16),
        SecTitle('كل الحجوزات'),
        for (final b in list) ...[GestureDetector(onTap: () => go(context, BookingDetailScreen(bookingId: b.id)),
            child: BookingCard(booking: b)), const SizedBox(height: 12)],
      ])),
    ]));
  }
}

class AddBookingScreen extends StatefulWidget {
  final String tripId;
  const AddBookingScreen({super.key, required this.tripId});
  @override
  State<AddBookingScreen> createState() => _AddBookingState();
}

class _AddBookingState extends State<AddBookingScreen> {
  final title = TextEditingController(text: 'حجز طيران');
  final ref = TextEditingController();
  final price = TextEditingController(text: '1200');
  String type = 'طيران';
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('حجز جديد'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Text('النوع', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['طيران', 'فندق', 'تأمين', 'تذكرة'].map((k) =>
          Chip2(k, on: type == k, onTap: () => setState(() => type = k))).toList()),
        const SizedBox(height: 18),
        _field(p, 'العنوان', title),
        const SizedBox(height: 12),
        _field(p, 'رقم الحجز', ref),
        const SizedBox(height: 12),
        _field(p, 'السعر', price),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 22), child: GradButton('حفظ الحجز', onTap: () {
        s.addBooking(Booking(id: 'b${DateTime.now().millisecondsSinceEpoch}', tripId: widget.tripId, type: type,
          title: title.text, ref: ref.text.isEmpty ? 'REF-${DateTime.now().millisecond}' : ref.text,
          date: DateTime.now().add(const Duration(days: 7)), price: double.tryParse(price.text) ?? 0));
        Navigator.of(context).pop();
      })),
    ]));
  }
  Widget _field(Palette p, String label, TextEditingController c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
    const SizedBox(height: 6),
    Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
      child: TextField(controller: c, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(16)))),
  ]);
}
