import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------- helpers ----------
const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
String frac(Object a, Object b) => '\u2066$a/$b\u2069';

String ar(Object v) => v.toString().split('').map((c) {
      final i = '0123456789'.indexOf(c);
      return i >= 0 ? _arDigits[i] : c;
    }).join();

const arMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const arDays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

String dShort(DateTime d) => '${ar(d.day)} ${arMonths[d.month - 1]}';
String dFull(DateTime d) => '${ar(d.day)} ${arMonths[d.month - 1]} ${ar(d.year)}';
String dRange(DateTime a, DateTime b) => '${ar(a.day)} – ${ar(b.day)} ${arMonths[b.month - 1]}';
String moneyNum(num v) {
  final n = v.toStringAsFixed(0);
  final b = StringBuffer();
  for (var i = 0; i < n.length; i++) {
    if (i > 0 && (n.length - i) % 3 == 0) b.write('٬');
    b.write(n[i]);
  }
  return ar(b.toString());
}

String money(num v) {
  final n = v.toStringAsFixed(0);
  final b = StringBuffer();
  for (var i = 0; i < n.length; i++) {
    if (i > 0 && (n.length - i) % 3 == 0) b.write('٬');
    b.write(n[i]);
  }
  return '${ar(b.toString())} ر.س';
}

// ---------- models ----------
class Trip {
  String id, title, city, country, img, kind;
  DateTime start, end;
  double spent, budget;
  bool archived;
  Trip({required this.id, required this.title, required this.city, required this.country,
    required this.img, required this.start, required this.end, required this.spent,
    required this.budget, this.kind = 'سياحة', this.archived = false});
  int get days => end.difference(start).inDays + 1;
  int get daysLeft => start.difference(DateTime.now()).inDays;
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'city': city, 'country': country,
    'img': img, 'start': start.toIso8601String(), 'end': end.toIso8601String(),
    'spent': spent, 'budget': budget, 'kind': kind, 'archived': archived};
  static Trip fromJson(Map<String, dynamic> j) => Trip(id: j['id'], title: j['title'], city: j['city'],
    country: j['country'], img: j['img'], start: DateTime.parse(j['start']),
    end: DateTime.parse(j['end']), spent: (j['spent'] as num).toDouble(),
    budget: (j['budget'] as num).toDouble(), kind: j['kind'] ?? 'سياحة', archived: j['archived'] ?? false);
}

class Task {
  String id, tripId, title, note, list, priority;
  DateTime? due;
  bool done;
  Task({required this.id, required this.tripId, required this.title, this.note = '',
    this.list = 'سفر', this.priority = 'عادي', this.due, this.done = false});
  Map<String, dynamic> toJson() => {'id': id, 'tripId': tripId, 'title': title, 'note': note,
    'list': list, 'priority': priority, 'due': due?.toIso8601String(), 'done': done};
  static Task fromJson(Map<String, dynamic> j) => Task(id: j['id'], tripId: j['tripId'],
    title: j['title'], note: j['note'] ?? '', list: j['list'] ?? 'سفر',
    priority: j['priority'] ?? 'عادي', due: j['due'] == null ? null : DateTime.parse(j['due']),
    done: j['done'] ?? false);
}

class Booking {
  String id, tripId, type, title, ref, status;
  DateTime date;
  double price;
  Booking({required this.id, required this.tripId, required this.type, required this.title,
    required this.ref, required this.date, required this.price, this.status = 'مؤكد'});
  Map<String, dynamic> toJson() => {'id': id, 'tripId': tripId, 'type': type, 'title': title,
    'ref': ref, 'date': date.toIso8601String(), 'price': price, 'status': status};
  static Booking fromJson(Map<String, dynamic> j) => Booking(id: j['id'], tripId: j['tripId'],
    type: j['type'], title: j['title'], ref: j['ref'], date: DateTime.parse(j['date']),
    price: (j['price'] as num).toDouble(), status: j['status'] ?? 'مؤكد');
}

class Doc {
  String id, tripId, type, title, number, status;
  DateTime? expires;
  Doc({required this.id, required this.tripId, required this.type, required this.title,
    required this.number, this.expires, this.status = 'جاهز'});
  Map<String, dynamic> toJson() => {'id': id, 'tripId': tripId, 'type': type, 'title': title,
    'number': number, 'expires': expires?.toIso8601String(), 'status': status};
  static Doc fromJson(Map<String, dynamic> j) => Doc(id: j['id'], tripId: j['tripId'], type: j['type'],
    title: j['title'], number: j['number'], expires: j['expires'] == null ? null : DateTime.parse(j['expires']),
    status: j['status'] ?? 'جاهز');
}

class Expense {
  String id, tripId, title, category;
  double amount;
  DateTime date;
  Expense({required this.id, required this.tripId, required this.title, required this.category,
    required this.amount, required this.date});
  Map<String, dynamic> toJson() => {'id': id, 'tripId': tripId, 'title': title,
    'category': category, 'amount': amount, 'date': date.toIso8601String()};
  static Expense fromJson(Map<String, dynamic> j) => Expense(id: j['id'], tripId: j['tripId'],
    title: j['title'], category: j['category'], amount: (j['amount'] as num).toDouble(),
    date: DateTime.parse(j['date']));
}

class Activity {
  String id, tripId, title, place, status;
  String time;
  double price;
  Activity({required this.id, required this.tripId, required this.title, required this.time,
    required this.place, this.price = 0, this.status = 'مؤكد'});
  Map<String, dynamic> toJson() => {'id': id, 'tripId': tripId, 'title': title, 'time': time,
    'place': place, 'price': price, 'status': status};
  static Activity fromJson(Map<String, dynamic> j) => Activity(id: j['id'], tripId: j['tripId'],
    title: j['title'], time: j['time'], place: j['place'], price: (j['price'] as num).toDouble(),
    status: j['status'] ?? 'مؤكد');
}

class ChatMsg {
  String role, text; // 'me' | 'ai'
  DateTime at;
  ChatMsg({required this.role, required this.text, DateTime? at}) : at = at ?? DateTime.now();
  Map<String, dynamic> toJson() => {'role': role, 'text': text, 'at': at.toIso8601String()};
  static ChatMsg fromJson(Map<String, dynamic> j) => ChatMsg(role: j['role'], text: j['text'],
      at: DateTime.parse(j['at']));
}

class Notice {
  String id, title, body;
  DateTime at;
  bool read;
  Notice({required this.id, required this.title, required this.body, required this.at, this.read = false});
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'body': body,
    'at': at.toIso8601String(), 'read': read};
  static Notice fromJson(Map<String, dynamic> j) => Notice(id: j['id'], title: j['title'],
    body: j['body'], at: DateTime.parse(j['at']), read: j['read'] ?? false);
}

// ---------- state ----------
class AppState extends ChangeNotifier {
  bool ready = false;
  bool onboarded = false;
  bool signedIn = false;
  bool night = false;
  String name = 'محمد';
  String email = 'mohammed@example.com';

  List<Trip> trips = [];
  List<Task> tasks = [];
  List<Booking> bookings = [];
  List<Doc> docs = [];
  List<Expense> expenses = [];
  List<Activity> activities = [];
  List<ChatMsg> chat = [];
  List<Notice> notices = [];
  List<String> conversations = ['خطة إسطنبول في ٨ أيام', 'ميزانية الرحلة', 'قائمة الحقيبة', 'تأشيرة تركيا'];

  SharedPreferences? _sp;
  static const _key = 'travelmate.v1';

  Trip get activeTrip => trips.firstWhere((t) => !t.archived, orElse: () => trips.first);
  Trip? byId(String id) {
    for (final t in trips) {
      if (t.id == id) return t;
    }
    return trips.isEmpty ? null : trips.first;
  }

  List<Task> tasksOf(String tripId) => tasks.where((t) => t.tripId == tripId).toList();
  List<Booking> bookingsOf(String tripId) => bookings.where((b) => b.tripId == tripId).toList();
  List<Doc> docsOf(String tripId) => docs.where((d) => d.tripId == tripId).toList();
  List<Expense> expensesOf(String tripId) => expenses.where((e) => e.tripId == tripId).toList();
  List<Activity> activitiesOf(String tripId) => activities.where((a) => a.tripId == tripId).toList();
  int get unread => notices.where((n) => !n.read).length;

  Future<void> load() async {
    _sp = await SharedPreferences.getInstance();
    final raw = _sp!.getString(_key);
    if (raw == null) {
      _seed();
    } else {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        onboarded = j['onboarded'] ?? false;
        signedIn = j['signedIn'] ?? false;
        night = j['night'] ?? false;
        name = j['name'] ?? 'محمد';
        email = j['email'] ?? 'mohammed@example.com';
        trips = (j['trips'] as List).map((e) => Trip.fromJson(e)).toList();
        tasks = (j['tasks'] as List).map((e) => Task.fromJson(e)).toList();
        bookings = (j['bookings'] as List).map((e) => Booking.fromJson(e)).toList();
        docs = (j['docs'] as List).map((e) => Doc.fromJson(e)).toList();
        expenses = (j['expenses'] as List).map((e) => Expense.fromJson(e)).toList();
        activities = (j['activities'] as List).map((e) => Activity.fromJson(e)).toList();
        chat = (j['chat'] as List).map((e) => ChatMsg.fromJson(e)).toList();
        notices = (j['notices'] as List).map((e) => Notice.fromJson(e)).toList();
        conversations = (j['conversations'] as List).cast<String>();
      } catch (_) {
        _seed();
      }
    }
    if (trips.isEmpty) _seed();
    ready = true;
    notifyListeners();
  }

  Future<void> save() async {
    _sp ??= await SharedPreferences.getInstance();
    await _sp!.setString(_key, jsonEncode({
      'onboarded': onboarded, 'signedIn': signedIn, 'night': night, 'name': name, 'email': email,
      'trips': trips.map((e) => e.toJson()).toList(),
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'bookings': bookings.map((e) => e.toJson()).toList(),
      'docs': docs.map((e) => e.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'activities': activities.map((e) => e.toJson()).toList(),
      'chat': chat.map((e) => e.toJson()).toList(),
      'notices': notices.map((e) => e.toJson()).toList(),
      'conversations': conversations,
    }));
  }

  void _touch() { notifyListeners(); save(); }

  // ---- mutations ----
  void setOnboarded() { onboarded = true; _touch(); }
  void signIn(String n, String e) { name = n.isEmpty ? name : n; email = e.isEmpty ? email : e; signedIn = true; onboarded = true; _touch(); }
  void signOut() { signedIn = false; _touch(); }
  void toggleNight() { night = !night; _touch(); }

  void toggleTask(Task t) { t.done = !t.done; _touch(); }
  void addTask(Task t) { tasks.insert(0, t); _touch(); }
  void updateTask(Task t) { _touch(); }
  void deleteTask(Task t) { tasks.removeWhere((e) => e.id == t.id); _touch(); }

  void setArchived(Trip t, bool v) { t.archived = v; _touch(); }
  void removeTrip(Trip t) { trips.removeWhere((e) => e.id == t.id); _touch(); }
  void addTrip(Trip t) { trips.insert(0, t); _touch(); }
  void addBooking(Booking b) { bookings.insert(0, b); _touch(); }
  void addDoc(Doc d) { docs.insert(0, d); _touch(); }
  void addExpense(Expense e) {
    expenses.insert(0, e);
    final t = byId(e.tripId);
    if (t != null) t.spent += e.amount;
    _touch();
  }
  void addActivity(Activity a) { activities.add(a); _touch(); }
  void addChat(ChatMsg m) { chat.add(m); _touch(); }
  void clearChat() { chat = []; _touch(); }
  void readAll() { for (final n in notices) { n.read = true; } _touch(); }
  void resetAll() { _seed(); _touch(); }

  String assistantReply(String q) {
    final t = trips.isEmpty ? null : activeTrip;
    final open = tasks.where((e) => !e.done).length;
    if (q.contains('ميزانية') || q.contains('مصروف')) {
      return 'ميزانية ${t?.city ?? 'رحلتك'}: صرفت ${money(t?.spent ?? 0)} من ${money(t?.budget ?? 0)}. '
          'أكبر بند هو الطيران، وباقي لك ${money((t?.budget ?? 0) - (t?.spent ?? 0))}.';
    }
    if (q.contains('مهم') || q.contains('مهام')) {
      return 'عندك $open مهمة مفتوحة. الأقرب: ${tasks.where((e) => !e.done).map((e) => e.title).take(2).join(' و')}. '
          'أنصح تخلص التأشيرة قبل ١٠ يناير.';
    }
    if (q.contains('حقيب') || q.contains('أحزم')) {
      return 'قائمة الحقيبة لإسطنبول في يناير: ملابس شتوية ثقيلة، جاكيت مقاوم للمطر، حذاء مريح، '
          'محول كهرباء، أدوية شخصية، نسخ من الجواز والتأشيرة.';
    }
    if (q.contains('فندق') || q.contains('حجز')) {
      return 'حجوزاتك: ${bookings.where((b) => b.tripId == (t?.id ?? '')).map((b) => b.title).join('، ')}. '
          'كلها مؤكدة ومواعيدها مطابقة لجدول الرحلة.';
    }
    return 'تمام، سجلت طلبك: «$q». أقدر أرتب لك خطة يوم كامل، أقسم الميزانية على البنود، '
        'أو أجهز قائمة حقيبة حسب الطقس في ${t?.city ?? 'وجهتك'}.';
  }

  void _seed() {
    final now = DateTime.now();
    final ist = Trip(id: 't1', title: 'رحلة إسطنبول', city: 'إسطنبول', country: 'تركيا',
      img: 'assets/img/ist2.jpg', start: DateTime(now.year, now.month, now.day).add(const Duration(days: 7)),
      end: DateTime(now.year, now.month, now.day).add(const Duration(days: 14)),
      spent: 5240, budget: 8500, kind: 'عمل');
    final cai = Trip(id: 't2', title: 'رحلة القاهرة', city: 'القاهرة', country: 'مصر',
      img: 'assets/img/galata.jpg', start: DateTime(now.year, 2, 22), end: DateTime(now.year, 2, 27),
      spent: 0, budget: 4200, kind: 'سياحة');
    trips = [ist, cai];

    tasks = [
      Task(id: 'k1', tripId: 't1', title: 'استخراج التأشيرة', note: 'السفارة التركية · الرياض',
        list: 'وثائق', priority: 'عاجل', due: now),
      Task(id: 'k2', tripId: 't1', title: 'تأكيد حجز الفندق', note: 'Novotel · ٧ ليال', list: 'حجوزات',
        priority: 'عادي', due: now.subtract(const Duration(days: 1)), done: true),
      Task(id: 'k3', tripId: 't1', title: 'تجهيز حقيبة السفر', note: 'ملابس شتوية وأدوية', list: 'سفر',
        priority: 'متوسط', due: now.add(const Duration(days: 5))),
      Task(id: 'k4', tripId: 't1', title: 'التأكد من صلاحية الجواز', note: 'ينتهي ١٢ مايو ٢٠٢٧',
        list: 'وثائق', priority: 'عاجل', due: now.add(const Duration(days: 2))),
      Task(id: 'k5', tripId: 't1', title: 'شراء تأمين السفر', note: 'تغطية ٣٠ يوم', list: 'وثائق',
        priority: 'متوسط', due: now.add(const Duration(days: 3))),
      Task(id: 'k6', tripId: 't1', title: 'حجز المطار والفندق', note: 'استقبال المطار', list: 'حجوزات',
        priority: 'عادي', due: now.add(const Duration(days: 4)), done: true),
      Task(id: 'k7', tripId: 't1', title: 'تحويل العملة', note: '٣٠٠٠ ليرة', list: 'ميزانية',
        priority: 'عادي', due: now.add(const Duration(days: 6))),
      Task(id: 'k8', tripId: 't1', title: 'طباعة التذاكر', note: 'TK 96', list: 'سفر',
        priority: 'عادي', due: now.add(const Duration(days: 6)), done: true),
      Task(id: 'k9', tripId: 't2', title: 'حجز الطيران', note: 'القاهرة · فبراير', list: 'حجوزات',
        priority: 'متوسط', due: now.add(const Duration(days: 20))),
    ];

    bookings = [
      Booking(id: 'b1', tripId: 't1', type: 'طيران', title: 'الطيران — TK 96', ref: 'TK 96',
        date: ist.start, price: 3120),
      Booking(id: 'b2', tripId: 't1', type: 'فندق', title: 'فندق Novotel', ref: 'NVT-4471',
        date: ist.start, price: 2400),
      Booking(id: 'b3', tripId: 't1', type: 'تأمين', title: 'تأمين السفر', ref: 'INS-902',
        date: ist.start, price: 180),
    ];

    docs = [
      Doc(id: 'd1', tripId: 't1', type: 'جواز سفر', title: 'جواز السفر', number: 'A 4471829',
        expires: DateTime(2027, 5, 12)),
      Doc(id: 'd2', tripId: 't1', type: 'تأشيرة', title: 'تأشيرة تركيا', number: 'TR-88421',
        expires: now.add(const Duration(days: 95)), status: 'قيد الإجراء'),
      Doc(id: 'd3', tripId: 't1', type: 'تأمين', title: 'تأمين السفر', number: 'INS-902',
        expires: DateTime(now.year + 1, 1, 12)),
      Doc(id: 'd4', tripId: 't1', type: 'تذكرة', title: 'تذكرة الطيران', number: 'TK 96'),
    ];

    expenses = [
      Expense(id: 'e1', tripId: 't1', title: 'تذاكر الطيران', category: 'طيران', amount: 3120, date: now.subtract(const Duration(days: 12))),
      Expense(id: 'e2', tripId: 't1', title: 'حجز الفندق', category: 'إقامة', amount: 1440, date: now.subtract(const Duration(days: 9))),
      Expense(id: 'e3', tripId: 't1', title: 'تأشيرة', category: 'وثائق', amount: 380, date: now.subtract(const Duration(days: 5))),
      Expense(id: 'e4', tripId: 't1', title: 'تأمين', category: 'وثائق', amount: 180, date: now.subtract(const Duration(days: 4))),
      Expense(id: 'e5', tripId: 't1', title: 'مستلزمات السفر', category: 'أخرى', amount: 120, date: now.subtract(const Duration(days: 2))),
    ];

    activities = [
      Activity(id: 'a1', tripId: 't1', title: 'الوصول وتسجيل الدخول', time: '٠٩:٣٠',
        place: 'مطار إسطنبول · TK 96'),
      Activity(id: 'a2', tripId: 't1', title: 'غداء', time: '١٣:٠٠', place: 'قريب من الفندق', price: 400),
      Activity(id: 'a3', tripId: 't1', title: 'آيا صوفيا', time: '١٦:٠٠', place: 'الفاتح', price: 350, status: 'تذكرة'),
    ];

    chat = [
      ChatMsg(role: 'ai', text: 'أهلاً محمد. أنا مساعد TravelMate. أقدر أرتب جدول يوم، أقسّم الميزانية، أو أجهز قائمة الحقيبة.'),
      ChatMsg(role: 'me', text: 'رتب لي خطة إسطنبول في ٨ أيام'),
      ChatMsg(role: 'ai', text: 'خطة مقترحة: يوم الوصول للراحة والسلطان أحمد، ثم متاحف يومين، البوسفور يوم، '
          'خليها داخل المدينة: بازار كبير، جولة بالقارب، ويوم للراحة قبل السفر.'),
    ];

    notices = [
      Notice(id: 'n1', title: 'التأشيرة قيد الإجراء', body: 'طلبك في السفارة التركية. المدة المتوقعة ٥ أيام عمل.',
        at: now.subtract(const Duration(hours: 3))),
      Notice(id: 'n2', title: 'باقي ٧ أيام على رحلتك', body: '٥ مهام مفتوحة قبل السفر. ابدأ بالتأشيرة.',
        at: now.subtract(const Duration(hours: 20))),
      Notice(id: 'n3', title: 'جواز السفر ينتهي قريباً', body: 'ينتهي ١٢ مايو ٢٠٢٧ — أقل من ٦ أشهر بعد الرحلة.',
        at: now.subtract(const Duration(days: 2)), read: true),
    ];
  }
}
