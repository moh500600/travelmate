import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends State<OnboardingScreen> {
  final ctrl = PageController();
  int page = 0;
  final pages = const [
    ('كل رحلتك في مكان واحد', 'رحلات، مهام، حجوزات، وثائق وميزانية — تخطيط ذكي يرتب لك كل شي قبل ما تسافر.'),
    ('مهامك مرتبة قبل السفر', 'قوائم جاهزة، تذكيرات بمواعيد الوثائق، ونسبة إنجاز تشوفها بنظرة.'),
    ('ميزانيتك تحت السيطرة', 'كل مصروف مربوط برحلته، وتعرف كم باقي لك قبل ما توصل المطار.'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(body: Container(
      decoration: BoxDecoration(gradient: p.dark
        ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF12474B), Color(0xFF0C3538), Color(0xFF08292C)])
        : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4FD6D2), Color(0xFF0BB6B8), Color(0xFF068C90)])),
      child: SafeArea(child: Column(children: [
        Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(left: 22, top: 8),
          child: TextButton(onPressed: s.setOnboarded, child: Text('تخطي',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withOpacity(.9)))))),
        Expanded(child: PageView(controller: ctrl, onPageChanged: (v) => setState(() => page = v),
          children: pages.map((pg) => Padding(padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Illustration(seed: page),
              const SizedBox(height: 34),
              Text(pg.$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Tajawal',
                fontSize: 25, fontWeight: FontWeight.w800, color: Colors.white, height: 1.35)),
              const SizedBox(height: 12),
              Text(pg.$2, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo',
                fontSize: 13.5, height: 1.9, color: Colors.white.withOpacity(.92))),
            ]))).toList())),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pages.length, (i) =>
          AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == page ? 20 : 7, height: 7, decoration: BoxDecoration(
              color: i == page ? Colors.white : Colors.white.withOpacity(.45), borderRadius: BorderRadius.circular(99))))),
        const SizedBox(height: 18),
        Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 26), child: SizedBox(width: double.infinity,
          child: Material(color: Colors.white, borderRadius: BorderRadius.circular(99), child: InkWell(
            borderRadius: BorderRadius.circular(99), onTap: () {
              if (page < pages.length - 1) {
                ctrl.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
              } else {
                s.setOnboarded();
              }
            },
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Center(child: Text(
              page < pages.length - 1 ? 'التالي' : 'يلا نبدأ', style: TextStyle(fontFamily: 'Tajawal',
                fontSize: 16, fontWeight: FontWeight.w800, color: p.dark ? p.primary : const Color(0xFF068C90))))))))),
      ])),
    ));
  }
}

class _Illustration extends StatelessWidget {
  final int seed;
  const _Illustration({this.seed = 0});
  @override
  Widget build(BuildContext context) {
    return Container(width: 210, height: 210, decoration: BoxDecoration(color: Colors.white.withOpacity(.14), shape: BoxShape.circle),
      child: Center(child: Container(width: 132, height: 132, decoration: BoxDecoration(
        color: Colors.white.withOpacity(.95), borderRadius: BorderRadius.circular(34),
        boxShadow: [BoxShadow(color: const Color(0xFF034A4C).withOpacity(.35), blurRadius: 40, offset: const Offset(0, 18), spreadRadius: -12)]),
        child: Icon([Icons.luggage_rounded, Icons.checklist_rounded, Icons.account_balance_wallet_rounded][seed % 3],
          size: 62, color: const Color(0xFF068C90)))));
  }
}

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});
  @override
  Widget build(BuildContext context) => const LoginScreen(startSignup: true);
}

class LoginScreen extends StatefulWidget {
  final bool startSignup;
  const LoginScreen({super.key, this.startSignup = false});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final email = TextEditingController(text: 'mohammed@example.com');
  final pass = TextEditingController(text: 'travelmate');
  bool signup = false;
  String? err;
  @override
  void initState() {
    super.initState();
    signup = widget.startSignup;
  }
  final name = TextEditingController(text: 'محمد');

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(body: ListView(padding: EdgeInsets.zero, children: [
      Container(height: 210, decoration: BoxDecoration(
        image: const DecorationImage(image: AssetImage('assets/img/ist2.jpg'), fit: BoxFit.cover),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30))),
        child: Container(decoration: BoxDecoration(borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(.15), Colors.black.withOpacity(.78)])),
          padding: const EdgeInsets.all(22), child: Column(mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('TravelMate', style: TextStyle(fontFamily: 'Tajawal', fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white.withOpacity(.98))),
              const SizedBox(height: 4),
              Text(signup ? 'أنشئ حسابك وابدأ رحلتك' : 'أهلاً برجوعك، كمّل رحلتك',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white.withOpacity(.9))),
            ]))),
      Padding(padding: const EdgeInsets.fromLTRB(22, 24, 22, 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (signup) ...[_label(p, 'الاسم'), const SizedBox(height: 6),
          _input(p, name, 'محمد', false), const SizedBox(height: 16)],
        _label(p, 'البريد الإلكتروني'), const SizedBox(height: 6), _input(p, email, 'you@example.com', false),
        const SizedBox(height: 16),
        _label(p, 'كلمة المرور'), const SizedBox(height: 6), _input(p, pass, '••••••••', true),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Text('تذكرني', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.muted))),
          Text('نسيت كلمة المرور؟', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: p.primary)),
        ]),
        const SizedBox(height: 22),
        if (err != null) ...[
          Text(err!, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: p.danger)),
          const SizedBox(height: 8),
        ],
        GradButton(signup ? 'إنشاء الحساب' : 'دخول', onTap: () {
          final v = pass.text;
          if (v.trim().length < 4) {
            setState(() => err = 'كلمة المرور قصيرة (٤ أحرف على الأقل)');
            return;
          }
          if (signup) {
            s.setPassword(v);
            s.signIn(name.text, email.text);
          } else if (!s.hasAccount()) {
            s.setPassword(v);
            s.signIn(name.text, email.text);
          } else if (s.checkPassword(v)) {
            s.signIn(name.text, email.text);
          } else {
            setState(() => err = 'كلمة المرور غير صحيحة');
          }
        }),
        const SizedBox(height: 12),
        GradButton('الدخول بـ Google', ghost: true, leading: const Text('G', style: TextStyle(fontFamily: 'Tajawal', fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))), onTap: () => s.signIn(name.text, email.text)),
        if (!signup && !s.hasAccount()) ...[
          const SizedBox(height: 10),
          Text('أول دخول يحفظ كلمة المرور على هذا الجهاز.',
            textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: p.muted)),
        ],
        const SizedBox(height: 18),
        Center(child: GestureDetector(onTap: () => setState(() => signup = !signup), child: RichText(
          text: TextSpan(style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: p.muted), children: [
            TextSpan(text: signup ? 'عندك حساب؟ ' : 'ما عندك حساب؟ '),
            TextSpan(text: signup ? 'سجّل دخول' : 'أنشئ حساب', style: TextStyle(color: p.primary, fontWeight: FontWeight.w700)),
          ])))),
      ])),
    ]));
  }

  Widget _label(Palette p, String t) => Text(t, style: TextStyle(fontFamily: 'Cairo', fontSize: 12,
      fontWeight: FontWeight.w600, color: p.muted));
  Widget _input(Palette p, TextEditingController c, String hint, bool obscure) => Container(
    decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), boxShadow: [softShadow(p)]),
    child: TextField(controller: c, obscureText: obscure, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: p.ink),
      decoration: InputDecoration(hintText: hint, border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(fontFamily: 'Cairo', color: p.muted, fontSize: 13))));
}
