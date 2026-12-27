import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'extra.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantState();
}

class _AssistantState extends State<AssistantScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  static const prompts = ['رتب لي خطة إسطنبول في ٨ أيام', 'كم باقي من الميزانية؟', 'جهز لي قائمة الحقيبة', 'ايش مهامي العاجلة؟'];

  void send(String text) {
    final s = Scope.of(context);
    if (text.trim().isEmpty) return;
    s.addChat(ChatMsg(role: 'me', text: text.trim()));
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      s.addChat(ChatMsg(role: 'ai', text: s.assistantReply(text)));
      Future.delayed(const Duration(milliseconds: 120), () {
        if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      });
    });
    input.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('المساعد', action: 'خطة مقترحة', onAction: () => go(context, const PlanScreen())),
      Expanded(child: ListView(controller: scroll, padding: const EdgeInsets.all(kGutter), children: [
        for (final m in s.chat) _bubble(p, m),
        if (s.chat.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 60), child: EmptyState(
          icon: Icons.auto_awesome_rounded, title: 'كيف أساعدك؟', body: 'أقدر أرتب جدولك، أقسّم الميزانية، أو أجهز قائمة الحقيبة.')),
      ])),
      SizedBox(height: 44, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: kGutter),
        children: [for (final q in prompts) Padding(padding: const EdgeInsets.only(left: 8),
          child: Chip2(q, onTap: () => send(q)))])),
      const SizedBox(height: 10),
      Padding(padding: EdgeInsets.fromLTRB(kGutter, 0, kGutter, 16 + MediaQuery.of(context).padding.bottom),
        child: Row(children: [
          Expanded(child: Container(decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(99),
            boxShadow: [softShadow(p)]), child: TextField(controller: input, onSubmitted: send,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: p.ink),
            decoration: InputDecoration(hintText: 'اكتب رسالتك…', border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: p.muted))))),
          const SizedBox(width: 10),
          GestureDetector(onTap: () => send(input.text), child: Container(width: 48, height: 48,
            decoration: BoxDecoration(gradient: p.tealButton, shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: p.primary2.withOpacity(.4), blurRadius: 18, offset: const Offset(0, 8), spreadRadius: -8)]),
            child: const Icon(Icons.send_rounded, size: 20, color: Colors.white))),
        ])),
    ]));
  }

  Widget _bubble(Palette p, ChatMsg m) {
    final me = m.role == 'me';
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(
      mainAxisAlignment: me ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!me) ...[Container(width: 32, height: 32, decoration: BoxDecoration(
          gradient: p.tealButton, borderRadius: BorderRadius.circular(11)),
          child: const Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.white)), const SizedBox(width: 8)],
        Flexible(child: Container(constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: me ? p.primary : p.surface,
            borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(me ? 16 : 4), bottomRight: Radius.circular(me ? 4 : 16)),
            boxShadow: me ? null : [softShadow(p)]),
          child: Text(m.text, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.8,
            color: me ? Colors.white : p.ink)))),
      ]));
  }
}

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final s = Scope.of(context);
    return Scaffold(backgroundColor: p.bg, body: Column(children: [
      BackBar('المحادثات'),
      Expanded(child: ListView(padding: const EdgeInsets.all(kGutter), children: [
        for (final c in s.conversations) ...[
          TmCard(onTap: () => go(context, const AssistantScreen()), child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: p.primary.withOpacity(.1), borderRadius: BorderRadius.circular(13)),
              child: Icon(Icons.chat_bubble_outline_rounded, size: 19, color: p.primary)),
            const SizedBox(width: 12),
            Expanded(child: Text(c, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink))),
            Icon(Icons.chevron_left_rounded, size: 20, color: p.muted),
          ])),
          const SizedBox(height: 10),
        ],
      ])),
    ]));
  }
}
