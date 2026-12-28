import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelmate/main.dart';
import 'package:travelmate/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const names = ['home','tasks','trips','trip','bookings','docs','doc','budget','schedule',
    'assistant','conversations','more','reports','notifications','backup','newtrip','task','login'];
  for (final n in names) {
    testWidgets('screen $n builds', (tester) async {
      tester.view.physicalSize = const Size(390*3, 844*3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState();
      await s.load();
      s.onboarded = true; s.signedIn = true;
      kShotOverride = n == 'home' ? null : n;
      await tester.pumpWidget(TMApp(state: s));
      await tester.pump(const Duration(milliseconds: 300));
      final ex = tester.takeException();
      if (ex != null) debugPrint('EXCEPTION[$n]: $ex');
      expect(ex, isNull);
      final size = tester.getSize(find.byType(MaterialApp));
      debugPrint('SIZE[$n]: $size');
    });
  }
}
