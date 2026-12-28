import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../services.dart';
import '../ui.dart';
import 'notifications.dart';
import 'assistant.dart';
import 'extra.dart';
import '../tools.dart';
import 'duas.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final done = s.tasks.where((e) => e.done).length;
    return Scaffold(backgroundColor: p.bg, body: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: TealHeader(title: 'حسابي', kicker: 'TravelMate · الإصدار ١٫٠',
        trailing: Row(children: [HeaderIcon(Icons.dark_mode_rounded, onTap: s.toggleNight), const Avatar('محمد')]),
        bottom: Padding(padding: const EdgeInsets.only(top: 18), child: Row(children: [
          Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white.withOpacity(.25), shape: BoxShape.circle),
            child: const Center(child: Text('م', style: TextStyle(fontFamily: 'Tajawal', fontSize: 22,
              fontWeight: FontWeight.w800, color: Colors.white)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
            Text(s.email, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: Colors.white.withOpacity(.85))),
          ])),
        ])))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 30), sliver: SliverList(
        delegate: SliverChildListDelegate([
          Row(children: [
            Expanded(child: StatTile(label: 'الرحلات', value: ar(s.trips.length))),
            const SizedBox(width: 10),
            Expanded(child: StatTile(label: 'المهام المنجزة', value: ar(done))),
            const SizedBox(width: 10),
            Expanded(child: StatTile(label: 'الوثائق', value: ar(s.docs.length), accent: true)),
          ]),
          const SizedBox(height: 20),
          SecTitle('الأدوات'),
          TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
            ListRow(icon: Icons.menu_book_rounded, title: 'أدعية السفر', meta: 'دعاء الركوب والسفر ودخول البلدة والرجوع',
              chevron: true, onTap: () => go(context, const TravelDuasScreen())),
            Divider1(),
            ListRow(icon: Icons.apps_rounded, title: 'كل الميزات · ٥٩', meta: 'حقيبة، عملات، صلاة، طوارئ، تقسيم مصاريف وأكثر',
              chevron: true, onTap: () => go(context, const ToolsHub())),
            Divider1(),
            ListRow(icon: Icons.auto_awesome_rounded, title: 'المساعد', meta: 'خطط، ميزانية، قوائم',
              chevron: true, onTap: () => go(context, const AssistantScreen())),
            const Divider1(),
            ListRow(icon: Icons.chat_bubble_outline_rounded, title: 'المحادثات المحفوظة', meta: '${ar(s.conversations.length)} محادثات',
              chevron: true, onTap: () => go(context, const ConversationsScreen())),
            const Divider1(),
            ListRow(icon: Icons.notifications_none_rounded, title: 'الإشعارات', meta: s.unread == 0 ? 'كلها مقروءة' : '${ar(s.unread)} غير مقروءة',
              chevron: true, onTap: () => go(context, const NotificationsScreen())),
            const Divider1(),
            ListRow(icon: Icons.insights_rounded, title: 'التقارير', meta: 'ملخص الرحلة والمصروفات',
              chevron: true, onTap: () => go(context, const ReportsScreen())),
            const Divider1(),
            ListRow(icon: Icons.inventory_2_outlined, title: 'الرحلات المؤرشفة', meta: 'استعادة أو حذف',
              chevron: true, onTap: () => go(context, const ArchiveScreen())),
          ])),
          const SizedBox(height: 18),
          SecTitle('الإعدادات'),
          TmCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Column(children: [
            ListRow(icon: Icons.dark_mode_rounded, title: 'الوضع الليلي', meta: 'نهاري / ليلي',
              trailing: Switch(value: s.night, onChanged: (_) => s.toggleNight(), activeColor: p.primary)),
            const Divider1(),
            ListRow(icon: Icons.language_rounded, title: 'اللغة', meta: 'العربية · RTL', chevron: true),
            const Divider1(),
            ListRow(icon: Icons.attach_money_rounded, title: 'العملة', meta: 'ريال سعودي (ر.س)', chevron: true),
            const Divider1(),
            ListRow(icon: Icons.cloud_sync_rounded, title: 'النسخ والمزامنة', meta: 'آخر نسخة اليوم ٩:١٢ م',
              chevron: true, onTap: () => go(context, const BackupScreen())),
            const Divider1(),
            ListRow(icon: Icons.tune_rounded, title: 'كل الإعدادات', meta: 'العرض، الإشعارات، الحساب',
              chevron: true, onTap: () => go(context, const SettingsScreen())),
            const Divider1(),
            ListRow(icon: Icons.info_outline_rounded, title: 'عن التطبيق', meta: 'TravelMate ١٫٠ · يعمل بدون إنترنت', chevron: true),
          ])),
          const SizedBox(height: 20),
          GradButton('تسجيل الخروج', ghost: true, onTap: s.signOut),
        ]))),
    ]));
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final tasks = s.tasksOf(t.id);
    final done = tasks.where((e) => e.done).length;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('التقارير', action: 'مقارنة', onAction: () => go(context, const CompareScreen())),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ملخص ${t.city}', style: TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 12),
          _line(p, 'المهام المنجزة', '${ar(done)} من ${ar(tasks.length)}'),
          const SizedBox(height: 8),
          Progress(tasks.isEmpty ? 0 : done / tasks.length),
          const SizedBox(height: 14),
          _line(p, 'المصروف', money(t.spent)),
          const SizedBox(height: 8),
          Progress(t.spent / t.budget, color: p.accent),
          const SizedBox(height: 14),
          _line(p, 'المتبقي', money(t.budget - t.spent)),
        ])),
        const SizedBox(height: 16),
        SecTitle('المصروف حسب البند'),
        TmCard(child: SizedBox(height: 120, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final e in _cats(s).entries) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text(ar((e.value / t.spent * 100).round()), style: TextStyle(fontFamily: 'Tajawal', fontSize: 11,
                fontWeight: FontWeight.w800, color: p.muted)),
              const SizedBox(height: 4),
              Container(height: (e.value / t.spent * 76).clamp(8, 76), decoration: BoxDecoration(
                gradient: p.tealButton, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
                ),
              const SizedBox(height: 6),
              Text(e.key, style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: p.muted)),
            ]))),
        ]))),
        const SizedBox(height: 16),
        GradButton('تصدير التقرير PDF', ghost: true, icon: Icons.picture_as_pdf_rounded, onTap: () async {
          await shareTripPdf(s, s.activeTrip);
        }),
        if (false) GradButton('x', onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('التصدير قيد التطوير')));
        }),
      ])),
    ]));
  }
  Map<String, double> _cats(AppState s) {
    final m = <String, double>{};
    for (final e in s.expenses) { m[e.category] = (m[e.category] ?? 0) + e.amount; }
    return m;
  }
  Widget _line(Palette p, String k, String v) => Row(children: [
    Text(k, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
    const Spacer(),
    Text(v, style: TextStyle(fontFamily: 'Tajawal', fontSize: 14, fontWeight: FontWeight.w800, color: p.ink)),
  ]);
}

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('النسخ والمزامنة'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        Container(height: 120, padding: const EdgeInsets.all(18), decoration: BoxDecoration(
          gradient: p.tealButton, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('آخر نسخة احتياطية', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
            Text('اليوم · ٩:١٢ م', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            Text('${ar(s.trips.length)} رحلات · ${ar(s.tasks.length)} مهمة · ${ar(s.docs.length)} وثيقة',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white.withOpacity(.9))),
          ])),
        const SizedBox(height: 16),
        GradButton('نسخ احتياطي الآن', onTap: () async {
          await shareBackup(s);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('جاهزة للمشاركة أو الحفظ')));
          }
        }),
        const SizedBox(height: 20),
        SecTitle('المزامنة'),
        TmCard(child: Column(children: [
          ListRow(icon: Icons.cloud_done_rounded, title: 'مزامنة تلقائية', meta: 'عند توفر الإنترنت',
            trailing: Switch(value: true, onChanged: (_) {}, activeColor: p.primary)),
          const Divider1(),
          ListRow(icon: Icons.check_circle_rounded, title: 'آخر مزامنة', meta: 'قبل ٤ دقائق · كل شي محدث'),
        ])),
        const SizedBox(height: 18),
        SecTitle('استعادة'),
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('تقدر ترجع لنسخة قديمة. النسخ محفوظة ٣٠ يوم.', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
          const SizedBox(height: 12),
          GradButton('اختيار نسخة للاستعادة', ghost: true, onTap: () async {
            final ok = await restoreBackup(s);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(ok ? 'تمت الاستعادة' : 'ما اخترت ملف')));
          }),
        ])),
      ])),
    ]));
  }
}
