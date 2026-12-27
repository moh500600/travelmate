import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الإشعارات', action: 'قراءة الكل', onAction: () => s.readAll()),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        for (final n in s.notices) ...[
          TmCard(onTap: () { n.read = true; s.readAll(); }, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(
              color: n.read ? p.chip : p.primary.withOpacity(.12), borderRadius: BorderRadius.circular(13)),
              child: Icon(n.title.contains('جواز') ? Icons.badge_rounded : n.title.contains('التأشيرة')
                ? Icons.approval_rounded : Icons.flight_takeoff_rounded, size: 19, color: p.primary)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(n.title, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5,
                  fontWeight: FontWeight.w700, color: p.ink))),
                if (!n.read) Container(width: 8, height: 8, decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle)),
              ]),
              const SizedBox(height: 4),
              Text(n.body, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.7, color: p.muted)),
              const SizedBox(height: 6),
              Text(dShort(n.at), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: p.muted)),
            ])),
          ])),
          const SizedBox(height: 12),
        ],
      ])),
    ]));
  }
}
