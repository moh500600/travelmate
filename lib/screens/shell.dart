import 'package:flutter/material.dart';
import '../theme.dart';
import '../store.dart';
import '../ui.dart';
import 'dashboard.dart';
import 'tasks.dart';
import 'trips.dart';
import 'more.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    final p = TM.of(context);
    final pages = const [DashboardScreen(), TasksScreen(), TripsScreen(), MoreScreen()];
    return Scaffold(
      backgroundColor: p.bg,
      body: IndexedStack(index: i, children: pages),
      bottomNavigationBar: BottomBar(index: i, onTap: (v) => setState(() => i = v)),
    );
  }
}
