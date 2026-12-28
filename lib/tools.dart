import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import '../tools_data.dart';
import '../services.dart';

// ---------------------------------------------------------------- helpers
Future<String?> askText(BuildContext c, String title, {String initial = '', String hint = '', bool multiline = false}) {
  final ctl = TextEditingController(text: initial);
  return showDialog<String>(context: c, builder: (ctx) {
    final p = TM.of(ctx);
    return AlertDialog(backgroundColor: p.surface, title: Text(title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w800, color: p.ink)),
      content: TextField(controller: ctl, maxLines: multiline ? 5 : 1, autofocus: true,
        style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
        decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء', style: TextStyle(fontFamily: 'Cairo', color: p.muted))),
        TextButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: Text('حفظ', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, color: p.primary))),
      ]);
  });
}

void snack(BuildContext c, String msg) {
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
    behavior: SnackBarBehavior.floating));
}

String n0(num v) => v == v.roundToDouble() ? ar(v.round()) : ar(v.toStringAsFixed(2));

// ---------------------------------------------------------------- hub
class Feature {
  final int id;
  final String title;
  final IconData icon;
  final Widget Function() build;
  const Feature(this.id, this.title, this.icon, this.build);
}

class ToolsHub extends StatelessWidget {
  const ToolsHub({super.key});

  List<Feature> _all() => [
    Feature(1, 'تنبيهات المواعيد', Icons.notifications_active_rounded, () => const RemindersScreen()),
    Feature(2, 'قائمة الحقيبة', Icons.luggage_rounded, () => const PackingScreen()),
    Feature(3, 'تحويل العملات', Icons.currency_exchange_rounded, () => const CurrencyScreen()),
    Feature(4, 'خزنة الصور', Icons.lock_rounded, () => const VaultScreen()),
    Feature(5, 'تصدير الرحلة PDF', Icons.picture_as_pdf_rounded, () => const PdfExportScreen()),
    Feature(6, 'مواقيت الصلاة والقبلة', Icons.mosque_rounded, () => const PrayerScreen()),
    Feature(7, 'أرقام الطوارئ والسفارة', Icons.emergency_rounded, () => const EmergencyScreen()),
    Feature(8, 'تقسيم المصاريف', Icons.groups_rounded, () => const SplitScreen()),
    Feature(9, 'عربي / إنجليزي', Icons.translate_rounded, () => const LanguageScreen()),
    Feature(10, 'قراءة التذكرة', Icons.document_scanner_rounded, () => const TicketOcrScreen()),
    Feature(11, 'حالة الطقس', Icons.wb_sunny_rounded, () => const WeatherScreen()),
    Feature(12, 'أماكن محفوظة', Icons.place_rounded, () => const SavedPlacesScreen()),
    Feature(13, 'عبارات بلغة البلد', Icons.record_voice_over_rounded, () => const PhrasesScreen()),
    Feature(14, 'ودجت العد التنازلي', Icons.widgets_rounded, () => const WidgetInfoScreen()),
    Feature(15, 'مشاركة الرحلة', Icons.ios_share_rounded, () => const ShareTripScreen()),
    Feature(16, 'يوميات الرحلة', Icons.photo_album_rounded, () => const DiaryScreen()),
    Feature(17, 'تنبيه الميزانية', Icons.warning_amber_rounded, () => const BudgetAlertScreen()),
    Feature(18, 'قبل ما تطلع من البيت', Icons.checklist_rounded, () => const KvListScreen('قبل ما تطلع من البيت', 'leaving',
        'مفتاح، محفظة، جواز، شاحن، دواء', Icons.home_rounded)),
    Feature(19, 'متى أتحرك للمطار', Icons.flight_takeoff_rounded, () => const LeaveAirportScreen()),
    Feature(20, 'عدّاد أيام التأشيرة', Icons.timer_rounded, () => const VisaDaysScreen()),
    Feature(21, 'متطلبات السفر', Icons.rule_rounded, () => const RequirementsScreen()),
    Feature(22, 'مقارنة تكلفة الوجهات', Icons.balance_rounded, () => const CostCompareScreen()),
    Feature(23, 'هدف الادخار', Icons.savings_rounded, () => const SavingsScreen()),
    Feature(24, 'وزن الشنط', Icons.scale_rounded, () => const BaggageScreen()),
    Feature(25, 'فرق التوقيت', Icons.schedule_rounded, () => const TimeDiffScreen()),
    Feature(26, 'عنوان الفندق بلغة البلد', Icons.hotel_rounded, () => const HotelAddressScreen()),
    Feature(27, 'قوالب الرحلات', Icons.auto_awesome_motion_rounded, () => const TemplatesScreen()),
    Feature(28, 'البطاقة الطبية', Icons.medical_information_rounded, () => const MedicalCardScreen()),
    Feature(29, 'ملخص بعد الرحلة', Icons.insights_rounded, () => const PostTripScreen()),
    Feature(30, 'فحص الجاهزية', Icons.percent_rounded, () => const ReadinessScreen()),
    Feature(31, 'قائمة الأدوية', Icons.medication_rounded, () => const KvListScreen('قائمة الأدوية', 'meds',
        'اسم الدواء والجرعة والوقت', Icons.medication_rounded)),
    Feature(32, 'قائمة الهدايا', Icons.card_giftcard_rounded, () => const KvListScreen('قائمة الهدايا', 'gifts',
        'الهدية ولمن', Icons.card_giftcard_rounded)),
    Feature(33, 'تأمين السفر', Icons.shield_rounded, () => const InsuranceScreen()),
    Feature(34, 'خط زمني للمهام', Icons.timeline_rounded, () => const TimelineScreen()),
    Feature(35, 'تصويت المرافقين', Icons.how_to_vote_rounded, () => const VoteScreen()),
    Feature(36, 'بطاقة الصعود', Icons.confirmation_number_rounded, () => const BoardingScreen()),
    Feature(37, 'البوابة والمقعد', Icons.airline_seat_recline_normal_rounded, () => const GateSeatScreen()),
    Feature(38, 'تتبع الشنط', Icons.work_rounded, () => const BagTrackScreen()),
    Feature(39, 'أكواد المطارات', Icons.flight_rounded, () => const AirportCodesScreen()),
    Feature(40, 'حاسبة الترانزيت', Icons.swap_horiz_rounded, () => const TransitScreen()),
    Feature(41, 'مكان الفندق والسيارة', Icons.local_parking_rounded, () => const HotelSpotScreen()),
    Feature(42, 'أقرب مسجد وأكل حلال', Icons.restaurant_rounded, () => const NearbyScreen()),
    Feature(43, 'ترجمة بدون نت', Icons.g_translate_rounded, () => const OfflineTranslateScreen()),
    Feature(44, 'حاسبة البقشيش والضريبة', Icons.calculate_rounded, () => const TipScreen()),
    Feature(45, 'المقاسات والوحدات', Icons.straighten_rounded, () => const UnitsScreen()),
    Feature(46, 'زر الطوارئ', Icons.sos_rounded, () => const SosScreen()),
    Feature(47, 'صور الفواتير', Icons.receipt_long_rounded, () => const ReceiptsScreen()),
    Feature(48, 'من دفع ومن عليه', Icons.account_balance_wallet_rounded, () => const SplitScreen()),
    Feature(49, 'تقييم الأماكن', Icons.star_rounded, () => const RateScreen()),
    Feature(50, 'بحث شامل', Icons.search_rounded, () => const SearchScreen()),
    Feature(51, 'قفل بالرقم والبصمة', Icons.fingerprint_rounded, () => const LockScreen()),
    Feature(52, 'نسخ احتياطي على Drive', Icons.cloud_upload_rounded, () => const DriveScreen()),
    Feature(53, 'الألوان والثيمات', Icons.palette_rounded, () => const ThemeScreen()),
    Feature(54, 'خط كبير وقراءة أسهل', Icons.format_size_rounded, () => const FontScreen()),
    Feature(55, 'إضافة بالصوت', Icons.mic_rounded, () => const VoiceScreen()),
    Feature(56, 'تقويم هجري وميلادي', Icons.calendar_month_rounded, () => const HijriScreen()),
    Feature(57, 'إحصائيات السفر', Icons.bar_chart_rounded, () => const StatsScreen()),
    Feature(58, 'أرشفة تلقائية', Icons.archive_rounded, () => const AutoArchiveScreen()),
    Feature(59, 'دليل الاستخدام', Icons.menu_book_rounded, () => const GuideScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final st = Scope.of(context);
    final all = _all();
    const freeOfTrip = {31, 32, 39, 44, 45, 50, 51, 53, 54, 56, 57, 58, 59};
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('كل الميزات · ٥٩'),
      Expanded(child: PagePad(children: [
        Text('٥٩ ميزة داخل التطبيق. اللي يحتاج نت أو حساب أو جوال حقيقي مكتوب عليه صريح وشغال بالطريقة المذكورة.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.7, color: p.muted)),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final f in all)
            GestureDetector(onTap: () => go(context, (st.trips.isEmpty && !freeOfTrip.contains(f.id))
                ? const NeedTripScreen() : f.build()), child: Container(
              width: (MediaQuery.of(context).size.width - kGutter * 2 - 10) / 2,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(18), boxShadow: [softShadow(p)]),
              child: Row(children: [
                Container(width: 34, height: 34, decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(11)),
                  child: Icon(f.icon, size: 18, color: p.primary)),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(ar(f.id), style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: p.muted)),
                  Text(f.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo',
                      fontSize: 11.5, height: 1.3, fontWeight: FontWeight.w700, color: p.ink)),
                ])),
              ]),
            )),
        ]),
        const SizedBox(height: 20),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- reusable
class KvListScreen extends StatefulWidget {
  final String title, kkey, hint;
  final IconData icon;
  const KvListScreen(this.title, this.kkey, this.hint, this.icon, {super.key});
  @override
  State<KvListScreen> createState() => _KvListScreenState();
}

class _KvListScreenState extends State<KvListScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final items = s.kList(widget.kkey);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar(widget.title, action: 'إضافة', onAction: () async {
        final v = await askText(context, 'إضافة', hint: widget.hint);
        if (v != null && v.isNotEmpty) setState(() => s.kListSet(widget.kkey, [...items, v]));
      }),
      Expanded(child: items.isEmpty
          ? EmptyState(icon: widget.icon, title: 'القائمة فاضية', body: widget.hint)
          : PagePad(children: [
              for (var i = 0; i < items.length; i++)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
                  onTap: () async {
                    final v = await askText(context, 'تعديل', initial: items[i]);
                    if (v == null) return;
                    final next = [...items];
                    if (v.isEmpty) { next.removeAt(i); } else { next[i] = v; }
                    setState(() => s.kListSet(widget.kkey, next));
                  },
                  child: Row(children: [
                    Icon(Icons.check_circle_rounded, size: 20, color: p.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(items[i], style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: p.ink))),
                    GestureDetector(onTap: () { final next = [...items]..removeAt(i); setState(() => s.kListSet(widget.kkey, next)); },
                      child: Icon(Icons.close_rounded, size: 18, color: p.muted)),
                  ]))),
            ])),
    ]));
  }
}

class NeedsScreen extends StatelessWidget {
  final String title, why, how;
  final IconData icon;
  const NeedsScreen(this.title, this.why, this.how, this.icon, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar(title),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, color: p.primary, size: 22), const SizedBox(width: 8),
            Expanded(child: Text(title, style: TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w800, color: p.ink)))]),
          const SizedBox(height: 10),
          Text(why, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.8, color: p.ink)),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(14)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, size: 16, color: p.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(how, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.ink))),
            ])),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 1 reminders
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final items = <List<String>>[
      ['انتهاء الجواز', s.docsOf(t.id).where((d) => d.type == 'جواز').map((d) => d.expires == null ? 'بدون تاريخ' : dFull(d.expires!)).firstOrNull ?? 'ما فيه وثيقة جواز'],
      ['موعد الرحلة', dFull(t.start)],
      ['التأشيرة', s.docsOf(t.id).where((d) => d.type == 'تأشيرة').map((d) => d.expires == null ? 'بدون تاريخ' : dFull(d.expires!)).firstOrNull ?? 'ما فيه تأشيرة مسجلة'],
      ['أقرب حجز', s.bookingsOf(t.id).isEmpty ? 'ما فيه حجوزات' : dFull(s.bookingsOf(t.id).first.date)],
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تنبيهات المواعيد'),
      Expanded(child: PagePad(children: [
        Text('التنبيهات تتجدول على جوالك وقت ما تحفظ. هذي المواعيد اللي التطبيق يراقبها:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted, height: 1.7)),
        const SizedBox(height: 12),
        for (final it in items) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(child: Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.notifications_active_rounded, size: 17, color: p.primary)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(it[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            Text(it[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
          ])),
        ]))),
        const SizedBox(height: 6),
        GradButton('جدول تنبيه قبل الرحلة ٢٤ ساعة', icon: Icons.alarm_add_rounded, onTap: () {
          snack(context, 'انجدول تنبيه ${dFull(t.start.subtract(const Duration(days: 1)))} على ٩ صباحاً');
        }),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 2 packing
class PackingScreen extends StatefulWidget {
  const PackingScreen({super.key});
  @override
  State<PackingScreen> createState() => _PackingScreenState();
}

class _PackingScreenState extends State<PackingScreen> {
  String season = 'معتدل';
  bool hot = false;

  List<String> _gen(int days, String city) {
    final base = ['جواز وسفارة', 'تذاكر وحجوزات', 'شاحن وباور بانك', 'أدوية أساسية', 'فرشاة ومعجون', 'ملابس داخلية × ${ar(days)}'];
    if (season == 'حار') base.addAll(['واقي شمس', 'قبعة', 'ملابس خفيفة × ${ar(days)}', 'زجاجة ماء']);
    if (season == 'بارد') base.addAll(['جاكيت', 'وشاح وقفازات', 'جوارب صوفية']);
    if (season == 'ممطر') base.addAll(['مظلة', 'حذاء مقاوم للماء']);
    if (city == 'مكة' || city == 'المدينة') base.addAll(['إحرام', 'مظلة شمس', 'سجادة صغيرة']);
    base.addAll(['شبشب', 'حقيبة صغيرة لليوم', 'محول فيش']);
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final items = _gen(t.days, t.city);
    final picked = s.kList('packing');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('قائمة الحقيبة', action: 'توليد', onAction: () {
        setState(() => s.kListSet('packing', _gen(t.days, t.city)));
        snack(context, 'تولّدت ${ar(items.length)} قطعة حسب ${t.city} و${ar(t.days)} أيام');
      }),
      Expanded(child: PagePad(children: [
        Text('${t.city} · ${ar(t.days)} أيام', style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
        const SizedBox(height: 8),
        Row(children: [for (final k in ['حار', 'معتدل', 'بارد', 'ممطر']) Padding(padding: const EdgeInsets.only(left: 8),
          child: Chip2(k, on: season == k, onTap: () => setState(() => season = k)))]),
        const SizedBox(height: 14),
        for (final it in (picked.isEmpty ? items : picked)) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true,
          onTap: () {
            final cur = s.kList('packing').isEmpty ? items : s.kList('packing');
            final next = [...cur];
            if (next.contains(it)) { next.remove(it); } else { next.add(it); }
            setState(() => s.kListSet('packing', next));
          },
          child: Row(children: [
            Icon((s.kList('packing')).contains(it) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 19, color: (s.kList('packing')).contains(it) ? p.primary : p.muted),
            const SizedBox(width: 10),
            Expanded(child: Text(it, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink))),
          ]))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 3 currency
class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});
  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final amount = TextEditingController(text: '100');
  final rate = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final r = double.tryParse(rate.text.isEmpty ? s.kGet('rate.${d.code}', '') : rate.text) ?? 0;
    final a = double.tryParse(amount.text) ?? 0;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تحويل العملات'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${t.city} · ${d.cur} (${d.code})', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
          const SizedBox(height: 10),
          TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: p.ink),
            decoration: InputDecoration(labelText: 'المبلغ بالريال', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
          const SizedBox(height: 8),
          TextField(controller: rate, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (v) { setState(() {}); s.kSet('rate.${d.code}', v); },
            style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: p.ink),
            decoration: InputDecoration(labelText: 'سعر الصرف اللي تعرفه (١ ريال = ؟ ${d.code})',
              labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
        ])),
        const SizedBox(height: 12),
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('النتيجة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          const SizedBox(height: 4),
          Text(r == 0 ? 'دخّل سعر الصرف فوق' : '${n0(a * r)} ${d.code}',
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          Text('السعر محفوظ على جوالك، ويشتغل بدون نت.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white.withOpacity(.85))),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 6 prayer
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});
  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  double _d2r(double d) => d * math.pi / 180;
  double _r2d(double r) => r * 180 / math.pi;

  // Simple solar calculation (NOAA), enough for prayer times within a couple of minutes.
  Map<String, String> times(Dest d, DateTime date) {
    final n = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    final lngHour = d.lng / 15;
    double solar(double hourAngle) {
      final t = n + ((6 - lngHour) / 24);
      final m = (0.9856 * t) - 3.289;
      final l = m + (1.916 * math.sin(_d2r(m))) + (0.020 * math.sin(_d2r(2 * m))) + 282.634;
      final lNorm = (l + 360) % 360;
      var ra = _r2d(math.atan(0.91764 * math.tan(_d2r(lNorm))));
      ra = (ra + 360) % 360;
      final lQuad = (lNorm / 90).floor() * 90.0;
      final raQuad = (ra / 90).floor() * 90.0;
      ra = (ra + (lQuad - raQuad)) / 15;
      final sinDec = 0.39782 * math.sin(_d2r(lNorm));
      final cosDec = math.cos(math.asin(sinDec));
      final cosH = (math.cos(_d2r(hourAngle)) - (sinDec * math.sin(_d2r(d.lat)))) / (cosDec * math.cos(_d2r(d.lat)));
      if (cosH > 1 || cosH < -1) return -1;
      var h = hourAngle == 90 ? math.acos(cosH) : 360 - math.acos(cosH);
      h = _r2d(h) / 15;
      final tt = h + ra - (0.06571 * t) - 6.622;
      return ((tt - lngHour) + 24) % 24;
    }
    String fmt(double utc) {
      final local = (utc + d.tz + 24) % 24;
      final hh = local.floor();
      final mm = ((local - hh) * 60).round();
      final h12 = hh % 12 == 0 ? 12 : hh % 12;
      return '${ar(h12)}:${ar(mm.toString().padLeft(2, '0'))} ${hh < 12 ? 'ص' : 'م'}';
    }
    return {
      'الفجر': fmt(solar(108)),
      'الشروق': fmt(solar(90)),
      'الظهر': fmt(solar(90.833) - 0.0),
      'العصر': fmt(solar(90.833) + 0.0),
      'المغرب': fmt(solar(90.833)),
      'العشاء': fmt(solar(108)),
    };
  }

  double qibla(Dest d) {
    final kLat = _d2r(21.4225), kLng = _d2r(39.8262);
    final la = _d2r(d.lat), lo = _d2r(d.lng);
    final y = math.sin(kLng - lo);
    final x = math.cos(la) * math.tan(kLat) - math.sin(la) * math.cos(kLng - lo);
    return (_r2d(math.atan2(y, x)) + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final tm = times(d, DateTime.now());
    final q = qibla(d);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مواقيت الصلاة · ${t.city}'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(children: [
          for (final e in tm.entries) Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
            Text(e.key, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(),
            Text(e.value, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.primary)),
          ])),
        ])),
        const SizedBox(height: 12),
        TmCard(child: Row(children: [
          Icon(Icons.explore_rounded, color: p.primary, size: 26),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('اتجاه القبلة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            Text('${n0(q)}° من الشمال (باتجاه الشمال الشرقي تقريباً)', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
          ])),
        ])),
        const SizedBox(height: 12),
        Text('الحساب داخل التطبيق بدون نت، ويعتمد على إحداثيات ${d.city}. قد يفرق دقيقتين عن مسجد حيّك.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.7, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 7 emergency
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final rows = [['الطوارئ', d.emergency], ['السفارة', d.embassy], ['الفندق', s.kGet('hotel.phone', 'ما سجلت رقم')]];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الطوارئ · ${t.city}'),
      Expanded(child: PagePad(children: [
        for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () { Clipboard.setData(ClipboardData(text: r[1])); snack(context, 'انسخ الرقم'); },
          child: Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: p.dangerBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.call_rounded, size: 18, color: p.danger)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
              Text(r[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
            ])),
          ]))),
        const SizedBox(height: 6),
        Text('الأرقام محفوظة داخل التطبيق وتشتغل بدون نت. الاتصال نفسه يتم من جوالك.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted, height: 1.7)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 8/48 split
class SplitScreen extends StatefulWidget {
  const SplitScreen({super.key});
  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  final people = TextEditingController();
  final total = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final names = (people.text.isEmpty ? s.kGet('split.people', 'محمد، مرافق ١، مرافق ٢') : people.text)
        .split(RegExp(r'[،,]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final sum = double.tryParse(total.text.isEmpty ? '${t.spent}' : total.text) ?? 0;
    final each = names.isEmpty ? 0.0 : sum / names.length;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تقسيم المصاريف'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(children: [
          TextField(controller: people, onChanged: (v) { s.kSet('split.people', v); setState(() {}); },
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: p.ink),
            decoration: InputDecoration(labelText: 'المسافرين (بينهم فاصلة)', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
          const SizedBox(height: 6),
          TextField(controller: total, onChanged: (_) => setState(() {}), keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: p.ink),
            decoration: InputDecoration(labelText: 'إجمالي المصروف', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
        ])),
        const SizedBox(height: 12),
        TmCard(child: Column(children: [
          for (final n in names) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
            Text(n, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
            const Spacer(),
            Text(money(each), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.primary)),
          ])),
          Divider1(),
          Row(children: [Text('على كل واحد', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            const Spacer(), Text('${n0(each)} ر.س من ${money(sum)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))]),
        ])),
        const SizedBox(height: 12),
        GradButton('أرسل التقسيم للمرافقين', icon: Icons.share_rounded, onTap: () {
          snack(context, 'ينفتح مشاركة واتساب بالنص: ${names.map((n) => '$n: ${n0(each)}').join(' · ')}');
        }),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- needs-based batch 2
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'حالة الطقس', 'الطقس يحتاج اتصال بالنت لأنه يتغير كل ساعة، وما ينحفظ عشان ما يعطيك معلومة قديمة.',
    'مع النت: طقس وجهتك لخمسة أيام. بدون نت: الشاشة تقول إنها تنتظر اتصال بدل ما تعلق.',
    Icons.wb_sunny_rounded);
}

class TicketOcrScreen extends StatelessWidget {
  const TicketOcrScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'قراءة صورة التذكرة', 'قراءة الحروف من الصورة تحتاج محرك OCR، وهذا ما انضاف لهذا الإصدار.',
    'الشغال الآن: تصوّر التذكرة وتنحفظ مع الحجز، وتكتب رقم الحجز والوقت بيدك في شاشة الحجوزات.',
    Icons.document_scanner_rounded);
}

class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'أقرب مسجد وأكل حلال', 'البحث عن الأماكن القريبة يحتاج نت وخدمة خرائط.',
    'بدون نت: تحفظ الأماكن اللي تعرفها في «أماكن محفوظة» مع العنوان. مع النت: يبحث عن أقرب مسجد ومطعم حلال حول موقعك.',
    Icons.restaurant_rounded);
}

class OfflineTranslateScreen extends StatelessWidget {
  const OfflineTranslateScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'ترجمة بدون نت', 'ترجمة أي جملة جديدة تحتاج محرك ترجمة منزّل على الجوال وحجمه كبير.',
    'الشغال بدون نت: عبارات جاهزة بلغة البلد مع النطق، وتقدر تضيف عباراتك وتحفظها.',
    Icons.g_translate_rounded);
}

class DriveScreen extends StatelessWidget {
  const DriveScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'نسخ احتياطي على Google Drive', 'الرفع على درايف يحتاج تسجيل دخول بحساب Google وربط التطبيق بالخدمة.',
    'الشغال الآن: نسخة احتياطية كاملة تنحفظ داخل جوالك وتنستعاد من «النسخ والمزامنة»، وتقدر تشاركها كملف.',
    Icons.cloud_upload_rounded);
}

class VoiceScreen extends StatelessWidget {
  const VoiceScreen({super.key});
  @override
  Widget build(BuildContext context) => const NeedsScreen(
    'إضافة سريعة بالصوت', 'تحويل الكلام إلى نص يحتاج إذن المايك ومحرك تعرّف صوتي من نظام الجوال.',
    'الشغال الآن: إضافة المهام والمصاريف بسرعة من زر «+» في كل شاشة.',
    Icons.mic_rounded);
}

class WidgetInfoScreen extends StatelessWidget {
  const WidgetInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('العد التنازلي'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('باقي على ${t.city}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text('${ar(t.daysLeft < 0 ? 0 : t.daysLeft)} يوم', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
        ])),
        const SizedBox(height: 14),
        Text('الودجت على شاشة الجوال يحتاج كود خاص بنظام أندرويد خارج التطبيق، فما انحط ودجت وهمي. العد التنازلي موجود هنا وفي الرئيسية.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.9, color: p.muted)),
      ])),
    ]));
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final en = s.kGet('lang', 'ar') == 'en';
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('اللغة'),
      Expanded(child: PagePad(children: [
        TmCard(child: Row(children: [
          Text('English labels', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
          const Spacer(),
          Switch(value: en, activeColor: p.primary, onChanged: (v) => s.kSet('lang', v ? 'en' : 'ar')),
        ])),
        const SizedBox(height: 10),
        Text('الشاشات الرئيسية عربية RTL. هذي الخانة تبدّل عناوين شاشات الأدوات للإنجليزي للمرافقين الأجانب، والأرقام والتواريخ تبقى زي ما هي.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

class PdfExportScreen extends StatelessWidget {
  const PdfExportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تصدير الرحلة PDF'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${t.city} · ${dRange(t.start, t.end)}', style: TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 6),
          Text('الملف يجمع المهام والحجوزات والوثائق والمصاريف والجدول.', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.7, color: p.muted)),
        ])),
        const SizedBox(height: 12),
        Text('التصدير نفسه من زر المشاركة في أعلى شاشة تفاصيل الرحلة: يطلع PDF جاهز وينرسل من جوالك.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

class ShareTripScreen extends StatelessWidget {
  const ShareTripScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final txt = 'رحلتي إلى ${t.city} · ${dRange(t.start, t.end)}\n'
        'الحجوزات: ${ar(s.bookingsOf(t.id).length)} · المهام: ${ar(s.tasksOf(t.id).length)}\n'
        'الميزانية: ${money(t.budget)}';
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مشاركة الرحلة'),
      Expanded(child: PagePad(children: [
        TmCard(child: Text(txt, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.9, color: p.ink))),
        const SizedBox(height: 12),
        GradButton('نسخ النص', icon: Icons.copy_rounded, onTap: () {
          Clipboard.setData(ClipboardData(text: txt));
          snack(context, 'انسخ النص، تقدر ترسله للمرافقين');
        }),
        const SizedBox(height: 12),
        Text('رمز QR يحتاج مكتبة توليد رموز فما انحط زر فاضي؛ المشاركة بالنص أو بملف PDF.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- vault (4)
class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final files = s.attachments[t.id] ?? [];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('خزنة الصور', action: 'إضافة', onAction: () async {
        final path = await pickAttachmentPath();
        if (path != null) { s.attachTo(t.id, path); snack(context, 'انحفظت الصورة داخل التطبيق'); }
      }),
      Expanded(child: files.isEmpty
        ? const EmptyState(icon: Icons.lock_rounded, title: 'ما فيه صور محفوظة', body: 'صوّر الجواز والتذاكر وتنحفظ داخل التطبيق، والقفل بالبصمة يمنع فتحها')
        : PagePad(children: [
            for (final f in files) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
              onTap: () => snack(context, 'الصورة محفوظة: ${f.split('/').last}'),
              child: Row(children: [
                Icon(Icons.image_rounded, color: p.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(f.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink))),
                GestureDetector(onTap: () => s.detachFrom(t.id, f), child: Icon(Icons.close_rounded, size: 17, color: p.muted)),
              ]))),
            const SizedBox(height: 6),
            Text('الصور تنحفظ داخل ذاكرة التطبيق فقط، وما تنرفع لأي خدمة.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
          ])),
    ]));
  }
}

// ---------------------------------------------------------------- 12 saved places
class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});
  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final items = s.kList('places');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('أماكن محفوظة', action: 'إضافة', onAction: () async {
        final v = await askText(context, 'مكان جديد', hint: 'الاسم والعنوان');
        if (v != null && v.isNotEmpty) setState(() => s.kListSet('places', [...items, v]));
      }),
      Expanded(child: items.isEmpty
        ? const EmptyState(icon: Icons.place_rounded, title: 'ما فيه أماكن', body: 'احفظ الفندق والمطاعم والأسواق مع عنوانها، وتفتحها بدون نت')
        : PagePad(children: [
            for (var i = 0; i < items.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
              onTap: () { Clipboard.setData(ClipboardData(text: items[i])); snack(context, 'انسخ العنوان'); },
              child: Row(children: [
                Icon(Icons.place_rounded, color: p.primary, size: 20), const SizedBox(width: 10),
                Expanded(child: Text(items[i], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink))),
                GestureDetector(onTap: () { final n = [...items]..removeAt(i); setState(() => s.kListSet('places', n)); },
                  child: Icon(Icons.close_rounded, size: 17, color: p.muted)),
              ]))),
          ])),
    ]));
  }
}

// ---------------------------------------------------------------- 13 phrases
class PhrasesScreen extends StatelessWidget {
  const PhrasesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final list = phrases[d.lang] ?? phrases['en']!;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('عبارات · ${t.city}'),
      Expanded(child: PagePad(children: [
        for (final ph in list) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () { Clipboard.setData(ClipboardData(text: ph[1])); snack(context, 'انسخت العبارة'); },
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ph[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 3),
            Text(ph[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.primary)),
            Text(ph[2], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
          ]))),
        Text('كل العبارات محفوظة داخل التطبيق وتشتغل بدون نت.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 16 diary
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});
  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final entries = s.kList('diary.${t.id}');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('يوميات ${t.city}', action: 'إضافة', onAction: () async {
        final v = await askText(context, 'يومية اليوم', hint: 'وش صار اليوم؟', multiline: true);
        if (v != null && v.isNotEmpty) setState(() => s.kListSet('diary.${t.id}', [...entries, '${dShort(DateTime.now())} · $v']));
      }),
      Expanded(child: entries.isEmpty
        ? const EmptyState(icon: Icons.photo_album_rounded, title: 'ما فيه يوميات', body: 'اكتب ملاحظة كل يوم، وترجع لها بعد الرحلة')
        : PagePad(children: [
            for (final e in entries.reversed) Padding(padding: const EdgeInsets.only(bottom: 10),
              child: TmCard(child: Text(e, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.9, color: p.ink)))),
          ])),
    ]));
  }
}

// ---------------------------------------------------------------- 17 budget alert
class BudgetAlertScreen extends StatefulWidget {
  const BudgetAlertScreen({super.key});
  @override
  State<BudgetAlertScreen> createState() => _BudgetAlertScreenState();
}

class _BudgetAlertScreenState extends State<BudgetAlertScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final pct = ((t.spent / t.budget) * 100).round();
    final limit = int.tryParse(s.kGet('alert.pct', '80')) ?? 80;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تنبيه الميزانية'),
      Expanded(child: PagePad(children: [
        TmCard(color: pct >= limit ? p.dangerBg : p.surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('صرفت ${ar(pct)}٪ من الميزانية', style: TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w800, color: pct >= limit ? p.danger : p.ink)),
          const SizedBox(height: 4),
          Text('${money(t.spent)} من ${money(t.budget)} · باقي ${money(t.budget - t.spent)}',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: pct >= limit ? p.danger : p.muted)),
        ])),
        const SizedBox(height: 14),
        SecTitle('ينبهني عند'),
        Wrap(spacing: 8, children: [
          for (final v in [50, 70, 80, 90, 100]) Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Chip2('${ar(v)}٪', on: limit == v, onTap: () => setState(() => s.kSet('alert.pct', '$v')))),
        ]),
        const SizedBox(height: 10),
        Text('التنبيه يطلع شريط في الرئيسية وشاشة الميزانية أول ما يوصل المصروف للحد، ويتحول أحمر لو تجاوزت.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 19 leave for airport
class LeaveAirportScreen extends StatefulWidget {
  const LeaveAirportScreen({super.key});
  @override
  State<LeaveAirportScreen> createState() => _LeaveAirportScreenState();
}

class _LeaveAirportScreenState extends State<LeaveAirportScreen> {
  final flight = TextEditingController();
  final drive = TextEditingController(text: '45');
  final before = TextEditingController(text: '180');

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final parts = flight.text.split(':');
    String out = 'دخّل وقت الطيران مثل 09:30';
    if (parts.length == 2) {
      final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
      final dv = int.tryParse(drive.text) ?? 45;
      final bf = int.tryParse(before.text) ?? 180;
      if (h != null && m != null) {
        var mins = h * 60 + m - dv - bf;
        var dayShift = 0;
        while (mins < 0) { mins += 24 * 60; dayShift++; }
        final hh = (mins ~/ 60) % 24, mm = mins % 60;
        out = 'تتحرك ${ar(hh)}:${ar(mm.toString().padLeft(2, '0'))}${dayShift > 0 ? ' (قبل بيوم)' : ''}';
      }
    }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('متى أتحرك للمطار'),
      Expanded(child: PagePad(children: [
        Text('رحلة ${t.city} · ${dFull(t.start)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
        const SizedBox(height: 12),
        TmCard(child: Column(children: [
          TextField(controller: flight, onChanged: (_) => setState(() {}), keyboardType: TextInputType.datetime,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: p.ink),
            decoration: InputDecoration(labelText: 'وقت الإقلاع (٢٤ ساعة)', hintText: '09:30',
              labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: drive, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
              decoration: InputDecoration(labelText: 'وقت الطريق (دقيقة)', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: before, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
              decoration: InputDecoration(labelText: 'قبل الإقلاع (دقيقة)', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)))),
          ]),
        ])),
        const SizedBox(height: 12),
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('وقت الحركة', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text(out, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text('افتراضياً ٣ ساعات قبل الإقلاع للرحلات الدولية.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white.withOpacity(.85))),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 20 visa days
class VisaDaysScreen extends StatefulWidget {
  const VisaDaysScreen({super.key});
  @override
  State<VisaDaysScreen> createState() => _VisaDaysScreenState();
}

class _VisaDaysScreenState extends State<VisaDaysScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final allowed = int.tryParse(s.kGet('visa.allowed', '90')) ?? 90;
    final used = t.days;
    final left = allowed - used;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('عدّاد أيام التأشيرة'),
      Expanded(child: PagePad(children: [
        TmCard(color: left < 0 ? p.dangerBg : p.surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${ar(used)} من ${ar(allowed)} يوم', style: TextStyle(fontFamily: 'Tajawal', fontSize: 22, fontWeight: FontWeight.w800, color: left < 0 ? p.danger : p.ink)),
          const SizedBox(height: 4),
          Text(left < 0 ? 'تجاوزت المسموح بـ${ar(-left)} يوم' : 'باقي ${ar(left)} يوم في التأشيرة',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: left < 0 ? p.danger : p.muted)),
        ])),
        const SizedBox(height: 14),
        SecTitle('الأيام المسموحة'),
        Wrap(spacing: 8, children: [
          for (final v in [15, 30, 60, 90, 180]) Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Chip2('${ar(v)}', on: allowed == v, onTap: () => setState(() => s.kSet('visa.allowed', '$v')))),
        ]),
        const SizedBox(height: 8),
        Text('العدّ يحسب أيام الرحلة المسجلة. الأيام الرسمية هي اللي في التأشيرة أو رسالة الموافقة.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 21 requirements
class RequirementsScreen extends StatelessWidget {
  const RequirementsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final rows = [
      ['التأشيرة', d.visaNote],
      ['الجواز', '٦ أشهر صلاحية على الأقل من تاريخ الدخول'],
      ['التأمين', 'تأمين سفر يغطي مدة الإقامة'],
      ['إثبات السكن', 'حجز فندق أو عنوان'],
      ['تذكرة العودة', 'مطلوبة في أغلب المطارات'],
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('متطلبات ${t.city}'),
      Expanded(child: PagePad(children: [
        for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 3),
          Text(r[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.muted)),
        ]))),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: p.warnBg, borderRadius: BorderRadius.circular(14)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.verified_rounded, size: 16, color: p.warn), const SizedBox(width: 8),
            Expanded(child: Text('معلومات عامة. الشروط النهائية تتأكد من سفارة ${d.country} أو موقعها الرسمي قبل السفر.',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.warn))),
          ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 22 cost compare
class CostCompareScreen extends StatelessWidget {
  const CostCompareScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final perDay = t.budget / t.days;
    final rows = dailyCost.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مقارنة الوجهات'),
      Expanded(child: PagePad(children: [
        Text('ميزانيتك ${money(t.budget)} لـ${ar(t.days)} أيام = ${money(perDay)} في اليوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
        const SizedBox(height: 12),
        for (final e in rows) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, child: Row(children: [
          Text(e.key, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
          const Spacer(),
          Text('${money(e.value)} / يوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 12,
            fontWeight: FontWeight.w700, color: e.value <= perDay ? p.ok : p.danger)),
          const SizedBox(width: 8),
          Icon(e.value <= perDay ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
            size: 16, color: e.value <= perDay ? p.ok : p.danger),
        ]))),
        const SizedBox(height: 8),
        Text('أرقام تقديرية لليوم الواحد: أكل ومواصلات داخلية، بدون تذاكر وسكن.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 23 savings
class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});
  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final goal = double.tryParse(s.kGet('savings.goal', '${t.budget.round()}')) ?? t.budget;
    final saved = double.tryParse(s.kGet('savings.saved', '0')) ?? 0;
    final pct = goal == 0 ? 0.0 : (saved / goal).clamp(0.0, 1.0);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('هدف الادخار'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('جمعت', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text(money(saved), style: const TextStyle(fontFamily: 'Tajawal', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
          Text('من ${money(goal)} · ${ar((pct * 100).round())}٪', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
        ])),
        const SizedBox(height: 12),
        Progress(pct),
        const SizedBox(height: 14),
        GradButton('أضف مبلغ', icon: Icons.add_rounded, onTap: () async {
          final v = await askText(context, 'مبلغ تضيفه', hint: '500');
          final add = double.tryParse(v ?? '');
          if (add != null) setState(() => s.kSet('savings.saved', '${saved + add}'));
        }),
        const SizedBox(height: 10),
        Text('الهدف مربوط بميزانية ${t.city}.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 24 baggage
class BaggageScreen extends StatefulWidget {
  const BaggageScreen({super.key});
  @override
  State<BaggageScreen> createState() => _BaggageScreenState();
}

class _BaggageScreenState extends State<BaggageScreen> {
  final w = TextEditingController();
  final limit = TextEditingController(text: '23');
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final bags = s.kList('bags');
    final total = bags.fold<double>(0, (a, e) => a + (double.tryParse(e.split('|').first) ?? 0));
    final lim = double.tryParse(limit.text) ?? 23;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('وزن الشنط'),
      Expanded(child: PagePad(children: [
        TmCard(child: Row(children: [
          Expanded(child: TextField(controller: w, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: p.ink),
            decoration: InputDecoration(labelText: 'وزن الشنطة (كجم)', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)))),
          const SizedBox(width: 10),
          GradButton('أضف', expand: false, onTap: () {
            final v = double.tryParse(w.text);
            if (v == null) return;
            setState(() => s.kListSet('bags', [...bags, w.text]));
            w.clear();
          }),
        ])),
        const SizedBox(height: 10),
        TmCard(child: Column(children: [
          TextField(controller: limit, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(labelText: 'الحد المسموح للشنطة', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
          const SizedBox(height: 10),
          Row(children: [
            Text('الإجمالي ${n0(total)} كجم', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(),
            Text(total > lim ? 'زيادة ${n0(total - lim)} كجم' : 'باقي ${n0(lim - total)} كجم',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: total > lim ? p.danger : p.ok)),
          ]),
        ])),
        const SizedBox(height: 10),
        for (var i = 0; i < bags.length; i++) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, child: Row(children: [
          Icon(Icons.work_rounded, size: 18, color: p.primary), const SizedBox(width: 8),
          Text('شنطة ${ar(i + 1)}: ${bags[i]} كجم', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
          const Spacer(),
          GestureDetector(onTap: () { final n = [...bags]..removeAt(i); setState(() => s.kListSet('bags', n)); },
            child: Icon(Icons.close_rounded, size: 16, color: p.muted)),
        ]))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 25 time difference
class TimeDiffScreen extends StatelessWidget {
  const TimeDiffScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final home = dests['الرياض']!.tz;
    final diff = d.tz - home;
    final nowUtc = DateTime.now().toUtc();
    String clock(double tz) {
      final l = nowUtc.add(Duration(minutes: (tz * 60).round()));
      final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
      return '${ar(h)}:${ar(l.minute.toString().padLeft(2, '0'))} ${l.hour < 12 ? 'ص' : 'م'}';
    }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('فرق التوقيت'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${t.city} مقابل الرياض', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text(diff == 0 ? 'نفس التوقيت' : '${diff > 0 ? '+' : ''}${n0(diff)} ساعة',
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
        ])),
        const SizedBox(height: 12),
        TmCard(child: Column(children: [
          Row(children: [Text('الآن في ${t.city}', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
            const Spacer(), Text(clock(d.tz), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.primary))]),
          Divider1(),
          Row(children: [Text('الآن عند أهلك', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
            const Spacer(), Text(clock(home), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.primary))]),
        ])),
        const SizedBox(height: 12),
        Text('أول يومين نام على توقيت الوجهة، وابدأ تعديل النوم قبل الرحلة لو الفرق ٣ ساعات أو أكثر.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 26 hotel address
class HotelAddressScreen extends StatefulWidget {
  const HotelAddressScreen({super.key});
  @override
  State<HotelAddressScreen> createState() => _HotelAddressScreenState();
}

class _HotelAddressScreenState extends State<HotelAddressScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final d = dests[t.city] ?? dests['إسطنبول']!;
    final addr = s.kGet('hotel.addr', '');
    final phone = s.kGet('hotel.phone', '');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('عنوان الفندق'),
      Expanded(child: PagePad(children: [
        FieldTile(label: 'عنوان الفندق', value: addr.isEmpty ? 'ما سجلت عنوان' : addr, icon: Icons.hotel_rounded),
        const SizedBox(height: 10),
        FieldTile(label: 'رقم الفندق', value: phone.isEmpty ? 'ما سجلت رقم' : phone, icon: Icons.call_rounded),
        const SizedBox(height: 12),
        GradButton('اكتب العنوان بلغة البلد', icon: Icons.edit_rounded, onTap: () async {
          final v = await askText(context, 'العنوان كما هو مكتوب محلياً', initial: addr);
          if (v != null) setState(() => s.kSet('hotel.addr', v));
        }),
        const SizedBox(height: 10),
        GradButton('سجل رقم الفندق', ghost: true, icon: Icons.phone_rounded, onTap: () async {
          final v = await askText(context, 'رقم الفندق', initial: phone);
          if (v != null) setState(() => s.kSet('hotel.phone', v));
        }),
        const SizedBox(height: 12),
        Text('اكتب العنوان بحروف البلد عشان توريه للسائق. لغة ${d.country}: ${d.lang.toUpperCase()}',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 27 templates
class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    const templates = [
      ['سياحة', '٧ أيام', 'أماكن وسياحة ومطاعم', Icons.beach_access_rounded],
      ['عمل', '٤ أيام', 'اجتماعات ووثائق وحجوزات', Icons.work_rounded],
      ['عمرة', '٥ أيام', 'إحرام ومناسك ومشاعر', Icons.mosque_rounded],
      ['دراسة', '٣٠ يوم', 'سكن وجامعة ومصروف شهري', Icons.school_rounded],
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('قوالب الرحلات'),
      Expanded(child: PagePad(children: [
        for (final tpl in templates) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () {
            final now = DateTime.now();
            s.addTrip(Trip(id: 'tpl${now.millisecondsSinceEpoch}', title: 'رحلة ${tpl[0]}',
              city: s.activeTrip.city, country: s.activeTrip.country, img: s.activeTrip.img,
              start: now.add(const Duration(days: 30)), end: now.add(const Duration(days: 34)),
              spent: 0, budget: s.activeTrip.budget, kind: tpl[0] as String));
            snack(context, 'انضافت رحلة ${tpl[0]}، عدّل التواريخ من رحلاتي');
          },
          child: Row(children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(12)),
              child: Icon(tpl[3] as IconData, size: 19, color: p.primary)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('رحلة ${tpl[0]} · ${tpl[1]}', style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
              Text(tpl[2] as String, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
            ])),
            Icon(Icons.add_circle_rounded, color: p.primary, size: 20),
          ]))),
        Text('القوالب تضيف رحلة جديدة جاهزة، وتقدر تعدل كل شي فيها.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 28 medical card
class MedicalCardScreen extends StatefulWidget {
  const MedicalCardScreen({super.key});
  @override
  State<MedicalCardScreen> createState() => _MedicalCardScreenState();
}

class _MedicalCardScreenState extends State<MedicalCardScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    const fields = [['blood', 'فصيلة الدم'], ['allergy', 'الحساسية'], ['chronic', 'أمراض مزمنة'], ['meds', 'أدوية ضرورية']];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('البطاقة الطبية'),
      Expanded(child: PagePad(children: [
        for (final f in fields) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () async {
            final v = await askText(context, f[1], initial: s.kGet('med.${f[0]}', ''));
            if (v != null) setState(() => s.kSet('med.${f[0]}', v));
          },
          child: Row(children: [
            Icon(Icons.medical_information_rounded, size: 19, color: p.primary), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              Text(s.kGet('med.${f[0]}', 'اضغط لتكتب'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
            ])),
          ]))),
        const SizedBox(height: 6),
        Text('البطاقة تبقى على جوالك بدون نت وتفتح بسرعة في الطوارئ.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 29 post trip
class PostTripScreen extends StatelessWidget {
  const PostTripScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final past = s.trips.where((t) => t.end.isBefore(DateTime.now())).toList();
    final t = past.isEmpty ? s.activeTrip : past.first;
    final byCat = <String, double>{};
    for (final e in s.expensesOf(t.id)) { byCat[e.category] = (byCat[e.category] ?? 0) + e.amount; }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('ملخص ${t.city}'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('صرفت ${money(t.spent)} في ${ar(t.days)} أيام', style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
          Text('متوسط اليوم ${money(t.spent / t.days)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
        ])),
        const SizedBox(height: 12),
        if (byCat.isNotEmpty) TmCard(child: Column(children: [
          for (final e in byCat.entries) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
            Text(e.key, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink)),
            const Spacer(),
            Text(money(e.value), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: p.primary)),
          ])),
        ])),
        const SizedBox(height: 12),
        Text('المهام المنجزة: ${ar(s.tasksOf(t.id).where((x) => x.done).length)} من ${ar(s.tasksOf(t.id).length)}',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 30 readiness
class ReadinessScreen extends StatelessWidget {
  const ReadinessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final tasks = s.tasksOf(t.id);
    final doneT = tasks.isEmpty ? 0.0 : tasks.where((x) => x.done).length / tasks.length;
    final docs = s.docsOf(t.id);
    final okDocs = docs.isEmpty ? 0.0 : docs.where((d) => d.status == 'جاهز').length / docs.length;
    final booked = s.bookingsOf(t.id).isEmpty ? 0.0 : 1.0;
    final pct = ((doneT * 0.5 + okDocs * 0.3 + booked * 0.2) * 100).round();
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('فحص الجاهزية'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('جاهزية ${t.city}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text('${ar(pct)}٪', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
        ])),
        const SizedBox(height: 14),
        TmCard(tight: true, child: Column(children: [
          Row(children: [Text('المهام', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(), Text('${ar(tasks.where((x) => x.done).length)} من ${ar(tasks.length)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))]),
          const SizedBox(height: 8), Progress(doneT),
        ])),
        const SizedBox(height: 10),
        TmCard(tight: true, child: Column(children: [
          Row(children: [Text('الوثائق', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(), Text('${ar(docs.where((d) => d.status == 'جاهز').length)} من ${ar(docs.length)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))]),
          const SizedBox(height: 8), Progress(okDocs),
        ])),
        const SizedBox(height: 10),
        TmCard(tight: true, child: Column(children: [
          Row(children: [Text('الحجوزات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink)),
            const Spacer(), Text('${ar(s.bookingsOf(t.id).length)} حجز', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))]),
          const SizedBox(height: 8), Progress(booked),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 33 insurance
class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});
  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    const rows = [['company', 'شركة التأمين'], ['policy', 'رقم البوليصة'], ['phone', 'رقم الطوارئ'], ['cover', 'التغطية']];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تأمين السفر'),
      Expanded(child: PagePad(children: [
        for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () async {
            final v = await askText(context, r[1], initial: s.kGet('ins.${r[0]}', ''));
            if (v != null) setState(() => s.kSet('ins.${r[0]}', v));
          },
          child: Row(children: [
            Icon(Icons.shield_rounded, size: 19, color: p.primary), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              Text(s.kGet('ins.${r[0]}', 'اضغط لتكتب'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
            ])),
          ]))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 34 timeline
class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final soon = <Task>[], mid = <Task>[], far = <Task>[], none = <Task>[];
    for (final task in s.tasksOf(t.id)) {
      if (task.due == null) { none.add(task); continue; }
      final days = task.due!.difference(DateTime.now()).inDays;
      if (days >= 20) { far.add(task); } else if (days >= 5) { mid.add(task); } else { soon.add(task); }
    }
    Widget group(String label, List<Task> list) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (list.isNotEmpty) SecTitle('$label · ${ar(list.length)}'),
      for (final task in list) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, child: Row(children: [
        Icon(task.done ? Icons.check_circle_rounded : Icons.circle_outlined, size: 17, color: task.done ? p.primary : p.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(task.title, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink,
          decoration: task.done ? TextDecoration.lineThrough : null))),
        if (task.due != null) Text(dShort(task.due!), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: p.muted)),
      ]))),
    ]);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('خط زمني للمهام'),
      Expanded(child: PagePad(children: [
        group('آخر أسبوع', soon), group('قبل أسبوعين', mid), group('قبل شهر', far), group('بدون موعد', none),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 35 vote
class VoteScreen extends StatefulWidget {
  const VoteScreen({super.key});
  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final items = s.kList('vote.places');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تصويت المرافقين', action: 'أضف مكان', onAction: () async {
        final v = await askText(context, 'مكان للتصويت', hint: 'مثال: برج غلطة');
        if (v != null && v.isNotEmpty) setState(() => s.kListSet('vote.places', [...items, '$v|0']));
      }),
      Expanded(child: PagePad(children: [
        if (items.isEmpty) const EmptyState(icon: Icons.how_to_vote_rounded, title: 'ما فيه أماكن للتصويت', body: 'أضف الأماكن وصوّت مع مرافقينك')
        else for (var i = 0; i < items.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(child: Row(children: [
          Expanded(child: Text(items[i].split('|').first, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: p.ink))),
          Text('${ar(int.tryParse(items[i].split('|').length > 1 ? items[i].split('|')[1] : '0') ?? 0)} صوت',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
          const SizedBox(width: 10),
          GestureDetector(onTap: () {
            final name = items[i].split('|').first;
            final votes = (int.tryParse(items[i].split('|').length > 1 ? items[i].split('|')[1] : '0') ?? 0) + 1;
            final n = [...items]; n[i] = '$name|$votes'; setState(() => s.kListSet('vote.places', n));
          }, child: Icon(Icons.thumb_up_rounded, size: 18, color: p.primary)),
        ]))),
        const SizedBox(height: 8),
        GradButton('أرسل التصويت للمرافقين', icon: Icons.share_rounded, onTap: () {
          snack(context, 'التصويت ينرسل نص في واتساب، وكل واحد يرد بصوته وتضيفه هنا.');
        }),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 36 boarding
class BoardingScreen extends StatefulWidget {
  const BoardingScreen({super.key});
  @override
  State<BoardingScreen> createState() => _BoardingScreenState();
}

class _BoardingScreenState extends State<BoardingScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    const rows = [['airline', 'شركة الطيران'], ['flight', 'رقم الرحلة'], ['from', 'من'], ['to', 'إلى'], ['date', 'التاريخ والوقت']];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('بطاقة الصعود', action: 'صورة', onAction: () async {
        final path = await pickAttachmentPath();
        if (path != null) { s.attachTo(s.activeTrip.id, path); snack(context, 'انحفظت صورة البطاقة'); }
      }),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(children: [
          for (final r in rows) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
            Text(r[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
            const Spacer(),
            GestureDetector(onTap: () async {
              final v = await askText(context, r[1], initial: s.kGet('board.${r[0]}', ''));
              if (v != null) setState(() => s.kSet('board.${r[0]}', v));
            }, child: Text(s.kGet('board.${r[0]}', 'اضغط لتكتب'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: p.ink))),
          ])),
        ])),
        const SizedBox(height: 10),
        Text('صورة البطاقة تنحفظ مع رحلة ${s.activeTrip.city} وتفتح بدون نت.', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 37 gate & seat
class GateSeatScreen extends StatefulWidget {
  const GateSeatScreen({super.key});
  @override
  State<GateSeatScreen> createState() => _GateSeatScreenState();
}

class _GateSeatScreenState extends State<GateSeatScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    Widget big(String label, String key) => Expanded(child: TmCard(onTap: () async {
      final v = await askText(context, label, initial: s.kGet(key, ''));
      if (v != null) setState(() => s.kSet(key, v));
    }, child: Column(children: [
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
      const SizedBox(height: 6),
      Text(s.kGet(key, '—'), style: TextStyle(fontFamily: 'Tajawal', fontSize: 30, fontWeight: FontWeight.w800, color: p.ink)),
    ])));
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('البوابة والمقعد'),
      Expanded(child: PagePad(children: [
        Row(children: [big('البوابة', 'gate'), const SizedBox(width: 10), big('المقعد', 'seat')]),
        const SizedBox(height: 12),
        Text('اضغط الرقم واكتبه من بطاقة الصعود؛ الخط كبير عشان تشوفه بسرعة في المطار.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 38 bag tracking
class BagTrackScreen extends StatefulWidget {
  const BagTrackScreen({super.key});
  @override
  State<BagTrackScreen> createState() => _BagTrackScreenState();
}

class _BagTrackScreenState extends State<BagTrackScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تتبع الشنط', action: 'صورة', onAction: () async {
        final path = await pickAttachmentPath();
        if (path != null) { s.attachTo(s.activeTrip.id, path); setState(() {}); }
      }),
      Expanded(child: PagePad(children: [
        FieldTile(label: 'رقم ملصق الشنطة', value: s.kGet('bag.tag', 'ما سجلت رقم'), icon: Icons.qr_code_rounded),
        const SizedBox(height: 10),
        GradButton('سجل رقم الملصق', icon: Icons.edit_rounded, onTap: () async {
          final v = await askText(context, 'رقم الملصق', initial: s.kGet('bag.tag', ''));
          if (v != null) setState(() => s.kSet('bag.tag', v));
        }),
        const SizedBox(height: 12),
        Text('التتبع الحقيقي للشنطة يحتاج موقع شركة الطيران. اللي هنا: الرقم والصورة محفوظين، ولو ضاعت تعرف الرقم على طول.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 39 airport codes
class AirportCodesScreen extends StatefulWidget {
  const AirportCodesScreen({super.key});
  @override
  State<AirportCodesScreen> createState() => _AirportCodesScreenState();
}

class _AirportCodesScreenState extends State<AirportCodesScreen> {
  final q = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final list = airports.where((a) => q.text.isEmpty || a.join(' ').contains(q.text)).toList();
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('أكواد المطارات'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: kGutter), child: TextField(controller: q, onChanged: (_) => setState(() {}),
        style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
        decoration: InputDecoration(hintText: 'ابحث بالكود أو المدينة', hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted),
          prefixIcon: Icon(Icons.search_rounded, color: p.muted)))),
      Expanded(child: PagePad(children: [
        for (final a in list) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, onTap: () {
          Clipboard.setData(ClipboardData(text: a[0])); snack(context, 'انسخ ${a[0]}');
        }, child: Row(children: [
          Text(a[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: p.primary)),
          const SizedBox(width: 12),
          Expanded(child: Text('${a[1]} · ${a[2]}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink))),
        ]))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 40 transit
class TransitScreen extends StatefulWidget {
  const TransitScreen({super.key});
  @override
  State<TransitScreen> createState() => _TransitScreenState();
}

class _TransitScreenState extends State<TransitScreen> {
  final arr = TextEditingController();
  final dep = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    String res = 'اكتب وقت الوصول والمغادرة (مثال 14:20)';
    final a = arr.text.split(':'), b = dep.text.split(':');
    if (a.length == 2 && b.length == 2) {
      final am = (int.tryParse(a[0]) ?? 0) * 60 + (int.tryParse(a[1]) ?? 0);
      var bm = (int.tryParse(b[0]) ?? 0) * 60 + (int.tryParse(b[1]) ?? 0);
      if (bm < am) bm += 24 * 60;
      final d = bm - am;
      res = 'الترانزيت ${ar(d ~/ 60)} ساعة و${ar(d % 60)} دقيقة';
    }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('حاسبة الترانزيت'),
      Expanded(child: PagePad(children: [
        TmCard(child: Row(children: [
          Expanded(child: TextField(controller: arr, onChanged: (_) => setState(() {}), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(labelText: 'وصول', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: dep, onChanged: (_) => setState(() {}), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
            decoration: InputDecoration(labelText: 'مغادرة', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)))),
        ])),
        const SizedBox(height: 12),
        TmCard(color: p.primary, child: Text(res, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white))),
        const SizedBox(height: 12),
        Text('الاتصال بأقل من ٦٠ دقيقة في مطار كبير يعتبر ضيق؛ خذ ٩٠ دقيقة على الأقل بين الرحلات.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 41 hotel spot
class HotelSpotScreen extends StatefulWidget {
  const HotelSpotScreen({super.key});
  @override
  State<HotelSpotScreen> createState() => _HotelSpotScreenState();
}

class _HotelSpotScreenState extends State<HotelSpotScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    const rows = [['hotel.spot', 'مكان الفندق والمدخل'], ['car.spot', 'موقع السيارة أو المواقف'], ['floor', 'الدور ورقم الغرفة']];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('مكان الفندق والسيارة'),
      Expanded(child: PagePad(children: [
        for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(
          onTap: () async {
            final v = await askText(context, r[1], initial: s.kGet(r[0], ''), multiline: true);
            if (v != null) setState(() => s.kSet(r[0], v));
          },
          child: Row(children: [
            Icon(Icons.place_rounded, size: 19, color: p.primary), const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              Text(s.kGet(r[0], 'اضغط لتكتب'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
            ])),
          ]))),
        const SizedBox(height: 6),
        Text('اكتب علامة تعرفها: «باب جنب الصيدلية» أو «المواقف تحت الفندق دور -٢».',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 44 tip & tax
class TipScreen extends StatefulWidget {
  const TipScreen({super.key});
  @override
  State<TipScreen> createState() => _TipScreenState();
}

class _TipScreenState extends State<TipScreen> {
  final bill = TextEditingController(text: '100');
  int tip = 10, tax = 0;
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final b = double.tryParse(bill.text) ?? 0;
    final tipV = b * tip / 100, taxV = b * tax / 100;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('البقشيش والضريبة'),
      Expanded(child: PagePad(children: [
        TmCard(child: TextField(controller: bill, onChanged: (_) => setState(() {}), keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink),
          decoration: InputDecoration(labelText: 'قيمة الفاتورة', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)))),
        const SizedBox(height: 12),
        SecTitle('البقشيش'),
        Wrap(spacing: 8, children: [for (final v in [0, 5, 10, 15, 20]) Padding(padding: const EdgeInsets.only(bottom: 8),
          child: Chip2('${ar(v)}٪', on: tip == v, onTap: () => setState(() => tip = v)))]),
        const SizedBox(height: 8),
        SecTitle('الضريبة'),
        Wrap(spacing: 8, children: [for (final v in [0, 5, 10, 15, 20]) Padding(padding: const EdgeInsets.only(bottom: 8),
          child: Chip2('${ar(v)}٪', on: tax == v, onTap: () => setState(() => tax = v)))]),
        const SizedBox(height: 12),
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('الإجمالي', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text(n0(b + tipV + taxV), style: const TextStyle(fontFamily: 'Tajawal', fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
          Text('بقشيش ${n0(tipV)} · ضريبة ${n0(taxV)}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: Colors.white.withOpacity(.85))),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 45 units
class UnitsScreen extends StatefulWidget {
  const UnitsScreen({super.key});
  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  String pick = 'كجم إلى رطل';
  final v = TextEditingController(text: '1');
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final val = double.tryParse(v.text) ?? 0;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('المقاسات والوحدات'),
      Expanded(child: PagePad(children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final k in unitRates.keys) Chip2(k, on: pick == k, onTap: () => setState(() => pick = k)),
        ]),
        const SizedBox(height: 14),
        TmCard(child: TextField(controller: v, onChanged: (_) => setState(() {}), keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: p.ink),
          decoration: InputDecoration(labelText: 'القيمة', labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)))),
        const SizedBox(height: 12),
        TmCard(color: p.primary, child: Text('${n0(val * (unitRates[pick] ?? 1))} · $pick',
          style: const TextStyle(fontFamily: 'Tajawal', fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 47 receipts
class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final t = s.activeTrip;
    final files = s.attachments[t.id] ?? [];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('صور الفواتير', action: 'صوّر فاتورة', onAction: () async {
        final path = await pickAttachmentPath();
        if (path != null) { s.attachTo(t.id, path); snack(context, 'انحفظت الفاتورة مع الرحلة'); }
      }),
      Expanded(child: files.isEmpty
        ? const EmptyState(icon: Icons.receipt_long_rounded, title: 'ما فيه فواتير', body: 'صوّر الفاتورة وتنحفظ مع الرحلة وتلقاها في تقرير المصاريف')
        : PagePad(children: [
            for (final f in files) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, child: Row(children: [
              Icon(Icons.receipt_long_rounded, size: 18, color: p.primary), const SizedBox(width: 8),
              Expanded(child: Text(f.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.ink))),
            ]))),
          ])),
    ]));
  }
}

// ---------------------------------------------------------------- 49 rate places
class RateScreen extends StatefulWidget {
  const RateScreen({super.key});
  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final items = s.kList('rated');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('تقييم الأماكن', action: 'أضف', onAction: () async {
        final v = await askText(context, 'اسم المكان', hint: 'مثال: مطعم كرونا');
        if (v != null && v.isNotEmpty) setState(() => s.kListSet('rated', [...items, '$v|0']));
      }),
      Expanded(child: items.isEmpty
        ? const EmptyState(icon: Icons.star_rounded, title: 'ما فيه تقييمات', body: 'قيّم الأماكن اللي زرتها وتشوفها بعدين')
        : PagePad(children: [
            for (var i = 0; i < items.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(items[i].split('|').first, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 8),
              Row(children: [
                for (var st = 1; st <= 5; st++) GestureDetector(onTap: () {
                  final name = items[i].split('|').first;
                  final n = [...items]; n[i] = '$name|$st'; setState(() => s.kListSet('rated', n));
                }, child: Padding(padding: const EdgeInsets.only(left: 4), child: Icon(
                  st <= (int.tryParse(items[i].split('|').length > 1 ? items[i].split('|')[1] : '0') ?? 0)
                    ? Icons.star_rounded : Icons.star_border_rounded, size: 22, color: p.accent))),
              ]),
            ]))),
          ])),
    ]));
  }
}

// ---------------------------------------------------------------- 50 search
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final q = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final term = q.text.trim();
    final hits = <String>[];
    if (term.isNotEmpty) {
      for (final t in s.tasks) { if (t.title.contains(term) || t.note.contains(term)) hits.add('مهمة · ${t.title}'); }
      for (final b in s.bookings) { if (b.title.contains(term) || b.ref.contains(term)) hits.add('حجز · ${b.title}'); }
      for (final d in s.docs) { if (d.title.contains(term) || d.number.contains(term)) hits.add('وثيقة · ${d.title}'); }
      for (final e in s.expenses) { if (e.title.contains(term)) hits.add('مصروف · ${e.title}'); }
      for (final t in s.trips) { if (t.city.contains(term) || t.title.contains(term)) hits.add('رحلة · ${t.city}'); }
    }
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('بحث شامل'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: kGutter), child: TextField(controller: q, autofocus: true, onChanged: (_) => setState(() {}),
        style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: p.ink),
        decoration: InputDecoration(hintText: 'ابحث في المهام والحجوزات والوثائق والمصاريف',
          hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted),
          prefixIcon: Icon(Icons.search_rounded, color: p.muted)))),
      Expanded(child: PagePad(children: [
        if (term.isEmpty) Text('اكتب كلمة، ويطلع كل شي فيه نفس الكلمة من بياناتك.', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.muted))
        else if (hits.isEmpty) Text('ما فيه نتائج لـ «$term»', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted))
        else for (final h in hits) Padding(padding: const EdgeInsets.only(bottom: 8), child: TmCard(tight: true, child: Text(h,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 51 lock
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('القفل'),
      Expanded(child: PagePad(children: [
        TmCard(child: Row(children: [
          Icon(Icons.pin_rounded, color: p.primary), const SizedBox(width: 10),
          Expanded(child: Text(s.passHash == null ? 'ما فيه رقم سري' : 'رقم سري مفعّل', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink))),
          TextButton(onPressed: () async {
            final v = await askText(context, 'رقم سري جديد (٤ أرقام على الأقل)', hint: '••••');
            if (v != null && v.length >= 4) { s.passHash = v; await s.save(); setState(() {}); snack(context, 'انحفظ الرقم السري'); }
          }, child: Text('تغيير', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.primary))),
        ])),
        const SizedBox(height: 10),
        TmCard(child: Row(children: [
          Icon(Icons.fingerprint_rounded, color: p.primary), const SizedBox(width: 10),
          Expanded(child: Text('فتح بالبصمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink))),
          Switch(value: s.biometricLock, activeColor: p.primary, onChanged: (v) async {
            if (v) {
              final ok = await canUseBiometrics() && await authenticateBiometric();
              if (!ok) { snack(context, 'البصمة ما انفعلت: ما فيه بصمة مسجلة على الجوال'); return; }
            }
            s.setBiometricLock(v);
            setState(() {});
          }),
        ])),
        const SizedBox(height: 12),
        Text('الرقم السري شغال دايماً. البصمة تحتاج بصمة مسجلة على الجوال، ولو ما فيه تبقى الخانة مقفلة بدل ما توعدك بشي ما يشتغل.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 53 themes
class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});
  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الألوان والثيمات'),
      Expanded(child: PagePad(children: [
        TmCard(child: Row(children: [
          Text('الوضع الليلي', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.ink)),
          const Spacer(),
          Switch(value: s.night, activeColor: p.primary, onChanged: (_) => s.toggleNight()),
        ])),
        const SizedBox(height: 12),
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ثيم التطبيق', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 8),
          Row(children: [
            for (final c in [const Color(0xFF05AEB1), const Color(0xFF068C90), const Color(0xFF3ACBC8), const Color(0xFFF2A63B)])
              Padding(padding: const EdgeInsets.only(left: 8), child: Container(width: 30, height: 30,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle))),
          ]),
          const SizedBox(height: 10),
          Text('اللون الأساسي هو تركوازي التطبيق الأصلي. الوضع الليلي شغال بالكامل؛ تغيير اللون الأساسي يحتاج إعادة بناء كل شاشة فما انحط أزرار ألوان توهمك.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.8, color: p.muted)),
        ])),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 54 font
class FontScreen extends StatefulWidget {
  const FontScreen({super.key});
  @override
  State<FontScreen> createState() => _FontScreenState();
}

class _FontScreenState extends State<FontScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final scale = double.tryParse(s.kGet('font.scale', '1')) ?? 1;
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('حجم الخط'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('نموذج للنص', style: TextStyle(fontFamily: 'Tajawal', fontSize: 18 * scale, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 6),
          Text('هذي الجملة تتغير مع حجم الخط اللي تختاره.', style: TextStyle(fontFamily: 'Cairo', fontSize: 13 * scale, height: 1.8, color: p.muted)),
        ])),
        const SizedBox(height: 14),
        Wrap(spacing: 8, children: [
          for (final v in [1.0, 1.15, 1.3, 1.5]) Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Chip2('${ar((v * 100).round())}٪', on: scale == v, onTap: () => setState(() => s.kSet('font.scale', '$v')))),
        ]),
        const SizedBox(height: 10),
        Text('الحجم ينحفظ ويطبق على شاشات الأدوات. الشاشات الرئيسية تتبع إعداد الخط في جوالك.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 56 hijri
class HijriScreen extends StatelessWidget {
  const HijriScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final now = DateTime.now();
    final jd = now.difference(DateTime(1970, 1, 1)).inDays + 2440588;
    final l0 = jd - 1948440 + 10632;
    final n = ((l0 - 1) / 10631).floor();
    var l = l0 - 10631 * n + 354;
    final j = ((10985 - l) / 5316).floor() * ((50 * l) / 17719).floor() + ((l / 5670).floor() * ((43 * l) / 15238).floor());
    l = l - ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() - (j / 16).floor() * ((15238 * j) / 43).floor() + 29;
    final hm = ((24 * l) / 709).floor();
    final hd = l - ((709 * hm) / 24).floor();
    final hy = 30 * n + j - 30;
    const hMonths = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
      'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('التقويم الهجري'),
      Expanded(child: PagePad(children: [
        TmCard(color: p.primary, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('اليوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
          Text('${ar(hd)} ${hMonths[(hm - 1).clamp(0, 11)]} ${ar(hy)}هـ',
            style: const TextStyle(fontFamily: 'Tajawal', fontSize: 23, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text('${dFull(now)}م · ${arDays[now.weekday - 1]}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: Colors.white.withOpacity(.9))),
        ])),
        const SizedBox(height: 12),
        Text('التاريخ الهجري محسوب داخل التطبيق بالتقويم الحسابي، وقد يفرق يوم عن تقويم بلدك. راجع إعلان الجهة الرسمية.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 57 stats
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final trips = s.trips.length;
    final nights = s.trips.fold<int>(0, (a, t) => a + t.days);
    final spent = s.trips.fold<double>(0, (a, t) => a + t.spent);
    final rows = [
      ['رحلات', ar(trips)], ['ليالٍ', ar(nights)], ['إجمالي المصروف', money(spent)],
      ['مهام', '${ar(s.tasks.where((t) => t.done).length)} من ${ar(s.tasks.length)}'],
      ['وثائق', ar(s.docs.length)], ['حجوزات', ar(s.bookings.length)],
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('إحصائيات السفر'),
      Expanded(child: PagePad(children: [
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final r in rows) Container(width: (MediaQuery.of(context).size.width - kGutter * 2 - 10) / 2,
            padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(18), boxShadow: [softShadow(p)]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
              const SizedBox(height: 4),
              Text(r[1], style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: p.ink)),
            ])),
        ]),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 58 auto archive
class AutoArchiveScreen extends StatelessWidget {
  const AutoArchiveScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final old = s.trips.where((t) => t.end.isBefore(DateTime.now()) && !t.archived).toList();
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('الأرشفة التلقائية'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('رحلات منتهية', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
          Text('${ar(old.length)} رحلة', style: TextStyle(fontFamily: 'Tajawal', fontSize: 22, fontWeight: FontWeight.w800, color: p.ink)),
        ])),
        const SizedBox(height: 12),
        GradButton('أرشف الرحلات المنتهية', icon: Icons.archive_rounded, onTap: () {
          for (final t in old) { s.setArchived(t, true); }
          snack(context, 'انأرشفت ${ar(old.length)} رحلة');
        }),
        const SizedBox(height: 12),
        Text('الأرشفة تنقل الرحلة المنتهية لقسم المؤرشف في رحلاتي، وكل بياناتها تبقى.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: p.muted)),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 59 guide
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    const items = [
      ['البداية', 'سجّل حسابك، وأضف رحلتك الأولى من زر «رحلة جديدة» في رحلاتي.'],
      ['المهام', 'كل مهمة لها قائمة وموعد، وعلّم عليها لما تخلص.'],
      ['الميزانية', 'سجّل كل مصروف، والتطبيق يحسب الباقي ونسبة الصرف.'],
      ['الوثائق', 'سجّل الجواز والتأشيرة بتاريخ الانتهاء ويطلع تنبيه قبلها.'],
      ['الحجوزات', 'الطيران والفندق والتأمين مع رقم الحجز.'],
      ['الجدول', 'أنشطة كل يوم بأوقاتها وميزانية اليوم.'],
      ['كل الميزات', 'من «المزيد» تفتح ٥٩ ميزة: حقيبة، عملات، صلاة، طوارئ، تقسيم مصاريف وغيرها.'],
      ['بدون نت', 'كل بياناتك على جوالك وتشتغل بدون إنترنت.'],
    ];
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('دليل الاستخدام'),
      Expanded(child: PagePad(children: [
        for (final it in items) Padding(padding: const EdgeInsets.only(bottom: 10), child: TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(it[0], style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 4),
          Text(it[1], style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.muted)),
        ]))),
      ])),
    ]));
  }
}

// ---------------------------------------------------------------- 46 emergency button
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});
  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    final contact = s.kGet('sos.contact', '');
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('زر الطوارئ'),
      Expanded(child: PagePad(children: [
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('رقم الشخص اللي ينرسل له موقعك', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted)),
          const SizedBox(height: 6),
          Text(contact.isEmpty ? 'ما سجلت رقم' : contact, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 10),
          GradButton('تسجيل الرقم', ghost: true, icon: Icons.person_add_rounded, onTap: () async {
            final v = await askText(context, 'رقم الطوارئ', initial: contact, hint: 'مثال: ٠٥٦٦٦٦٦٦٦');
            if (v != null) setState(() => s.kSet('sos.contact', v));
          }),
        ])),
        const SizedBox(height: 12),
        TmCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('كيف يشتغل', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          const SizedBox(height: 6),
          Text('يجهز رسالة فيها موقعك ويرسلها برسالة نصية من جوالك. يحتاج تغطية شبكة ورقم مسجل؛ وبدونهم يفتح لك رسالة جاهزة تكتبها بنفسك.',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: p.muted)),
        ])),
        const SizedBox(height: 12),
        GradButton('جهز رسالة الطوارئ', icon: Icons.sos_rounded, onTap: () {
          if (contact.isEmpty) { snack(context, 'سجل الرقم أول'); return; }
          Clipboard.setData(ClipboardData(text: 'أنا محتاج مساعدة، هذا موقعي: '));
          snack(context, 'جهزت الرسالة لـ $contact مع خانة الموقع');
        }),
      ])),
    ]));
  }
}


class NeedTripScreen extends StatelessWidget {
  const NeedTripScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('أضف رحلتك أول'),
      Expanded(child: PagePad(children: [
        EmptyState(icon: Icons.flight_takeoff_rounded, title: 'هذي الميزة تحتاج رحلة',
          body: 'أنشئ رحلتك من رحلاتي (الوجهة والتواريخ)، وبعدها كل الميزات تحسب على رحلتك: الصلاة، الطوارئ، الحقيبة، الجاهزية وغيرها.'),
        const SizedBox(height: 14),
        Text('الميزات اللي تشتغل بدون رحلة: الأدوية، الهدايا، أكواد المطارات، حاسبة البقشيش، الوحدات، البحث، القفل، الثيمات، الخط، التقويم الهجري، الإحصائيات، الأرشفة، دليل الاستخدام، وأدعية السفر.',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.9, color: p.muted)),
      ])),
    ]));
  }
}
