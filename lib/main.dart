import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'theme.dart';
import 'store.dart';
import 'ui.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'screens/dashboard.dart';
import 'screens/extra.dart';
import 'screens/trip_detail.dart';
import 'screens/tasks.dart';
import 'screens/trips.dart';
import 'screens/bookings.dart';
import 'screens/documents.dart';
import 'screens/budget.dart';
import 'screens/schedule.dart';
import 'screens/assistant.dart';
import 'screens/notifications.dart';
import 'screens/more.dart';

Widget shotScreen(String q, AppState s) {
  final trip = s.trips.isEmpty ? 't1' : s.trips.first.id;
  switch (q) {
    case 'login': return const LoginScreen();
    case 'signup': return const SignupScreen();
    case 'onboard': return const OnboardingScreen();
    case 'tasknew': return TaskEditScreen(tripId: trip);
    case 'addbook': return AddBookingScreen(tripId: trip);
    case 'adddoc': return AddDocScreen(tripId: trip);
    case 'addexp': return AddExpenseScreen(tripId: trip);
    case 'addact': return AddActivityScreen(tripId: trip);
    case 'dash': return const DashboardScreen();
    case 'archive': return const ArchiveScreen();
    case 'manage': return ManageTripScreen(tripId: trip);
    case 'lists': return const ListsScreen();
    case 'attach': return const AttachmentsScreen();
    case 'bookdet': return BookingDetailScreen(bookingId: s.bookings.isEmpty ? 'b1' : s.bookings.first.id);
    case 'calendar': return CalendarScreen(tripId: trip);
    case 'plan': return const PlanScreen();
    case 'compare': return const CompareScreen();
    case 'settings': return const SettingsScreen();
    case 'shell': return const Shell();
    case 'tasks': return const TasksScreen();
    case 'trips': return const TripsScreen();
    case 'trip': return TripDetailScreen(tripId: trip);
    case 'bookings': return BookingsScreen(tripId: trip);
    case 'docs': return DocumentsScreen(tripId: trip);
    case 'doc': return DocDetailScreen(docId: s.docs.isEmpty ? 'd1' : s.docs.first.id);
    case 'budget': return BudgetScreen(tripId: trip);
    case 'schedule': return ScheduleScreen(tripId: trip);
    case 'assistant': return const AssistantScreen();
    case 'conversations': return const ConversationsScreen();
    case 'more': return const MoreScreen();
    case 'reports': return const ReportsScreen();
    case 'notifications': return const NotificationsScreen();
    case 'backup': return const BackupScreen();
    case 'newtrip': return const NewTripScreen();
    case 'task': return TaskDetailScreen(taskId: s.tasks.isEmpty ? 'k1' : s.tasks.first.id);
    default: return const Shell();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(TMApp(state: state));
}

class TMApp extends StatelessWidget {
  final AppState state;
  const TMApp({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: state, builder: (context, _) {
      final q0 = kShots ? (kShotOverride ?? Uri.base.queryParameters['s'] ?? '') : '';
      final shotsNight = q0.endsWith('_night');
      final p = (state.night || shotsNight) ? Palette.night : Palette.light;
      return Scope(state: state, child: TM(p: p, mode: state.night ? AppTheme.night : AppTheme.light,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TravelMate',
          theme: buildTheme(p),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const Root(),
        )));
    });
  }
}

const kShots = bool.fromEnvironment('SHOTS');
String? kShotOverride;

class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    if (kShots) {
      var q = kShotOverride ?? Uri.base.queryParameters['s'];
      if (q != null && q.endsWith('_night')) q = q.substring(0, q.length - 6);
      if (q != null && q.isNotEmpty) {
        if (!s.onboarded || !s.signedIn) { s.onboarded = true; s.signedIn = true; }
        return shotScreen(q, s);
      }
    }
    if (!s.onboarded) return const OnboardingScreen();
    if (!s.signedIn) return const LoginScreen();
    return const Shell();
  }
}
