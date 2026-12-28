import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelmate/store.dart';
import 'package:travelmate/theme.dart';
import 'package:travelmate/ui.dart';
import 'package:travelmate/tools.dart';
import 'package:travelmate/screens/duas.dart';

Widget wrap(AppState s, Widget child) => MaterialApp(
      home: Scope(state: s, child: TM(p: Palette.light, mode: AppTheme.light, child: child)),
    );

void main() {
  final screens = <String, Widget>{
    'hub': const ToolsHub(),
    'packing': const PackingScreen(),
    'currency': const CurrencyScreen(),
    'prayer': const PrayerScreen(),
    'emergency': const EmergencyScreen(),
    'split': const SplitScreen(),
    'phrases': const PhrasesScreen(),
    'diary': const DiaryScreen(),
    'leave': const LeaveAirportScreen(),
    'visa': const VisaDaysScreen(),
    'savings': const SavingsScreen(),
    'baggage': const BaggageScreen(),
    'timediff': const TimeDiffScreen(),
    'medical': const MedicalCardScreen(),
    'readiness': const ReadinessScreen(),
    'gate': const GateSeatScreen(),
    'airports': const AirportCodesScreen(),
    'transit': const TransitScreen(),
    'tip': const TipScreen(),
    'units': const UnitsScreen(),
    'receipts': const ReceiptsScreen(),
    'search': const SearchScreen(),
    'lock': const LockScreen(),
    'theme': const ThemeScreen(),
    'font': const FontScreen(),
    'hijri': const HijriScreen(),
    'stats': const StatsScreen(),
    'archive': const AutoArchiveScreen(),
    'guide': const GuideScreen(),
    'kvlist': const KvListScreen('الأدوية', 'meds', 'اسم الدواء', Icons.medication_rounded),
    'needs': const WeatherScreen(),
    'duas': const TravelDuasScreen(),
  };

  for (final e in screens.entries) {
    testWidgets('renders ${e.key}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final s = AppState();
      await s.load();
      await tester.pumpWidget(wrap(s, e.value));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
