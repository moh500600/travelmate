import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

// ---------------------------------------------------------------- PDF
Future<pw.Font> _cairo() async =>
    pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-400.ttf'));

Future<pw.Font> _cairoBold() async =>
    pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-700.ttf'));

Future<String> buildTripPdf(AppState s, Trip t) async {
  final font = await _cairo();
  final bold = await _cairoBold();
  final doc = pw.Document();
  final tasks = s.tasksOf(t.id);
  final bookings = s.bookingsOf(t.id);
  final expenses = s.expensesOf(t.id);
  final acts = s.activitiesOf(t.id);

  pw.Widget line(String k, String v) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(k, style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey700)),
          pw.Text(v, style: pw.TextStyle(font: bold, fontSize: 11)),
        ]),
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    textDirection: pw.TextDirection.rtl,
    margin: const pw.EdgeInsets.all(36),
    build: (ctx) => [
      pw.Container(
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          color: const PdfColor.fromInt(0xFF05AEB1),
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('TravelMate', style: pw.TextStyle(font: bold, fontSize: 20, color: PdfColors.white)),
          pw.SizedBox(height: 4),
          pw.Text('${t.city}، ${t.country}',
              style: pw.TextStyle(font: bold, fontSize: 16, color: PdfColors.white)),
          pw.Text('${dFull(t.start)} — ${dFull(t.end)} · ${t.days} أيام',
              style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.white)),
        ]),
      ),
      pw.SizedBox(height: 16),
      pw.Text('الملخص', style: pw.TextStyle(font: bold, fontSize: 14)),
      pw.SizedBox(height: 6),
      line('الميزانية', money(t.budget)),
      line('المصروف', money(t.spent)),
      line('الباقي', money(t.budget - t.spent)),
      line('المهام', '${tasks.where((e) => e.done).length} من ${tasks.length} منجزة'),
      pw.SizedBox(height: 14),
      pw.Text('المهام', style: pw.TextStyle(font: bold, fontSize: 14)),
      ...tasks.map((e) => pw.Bullet(
            text: '${e.title}${e.note.isEmpty ? '' : ' — ${e.note}'}${e.done ? ' (منجزة)' : ''}',
            style: pw.TextStyle(font: font, fontSize: 11),
          )),
      pw.SizedBox(height: 14),
      pw.Text('الحجوزات', style: pw.TextStyle(font: bold, fontSize: 14)),
      ...bookings.map((b) => line(b.title, '${b.ref} · ${dShort(b.date)} · ${money(b.price)}')),
      pw.SizedBox(height: 14),
      pw.Text('الجدول', style: pw.TextStyle(font: bold, fontSize: 14)),
      ...acts.map((a) => line('${a.time} · ${a.title}', a.place)),
      pw.SizedBox(height: 14),
      pw.Text('المصروفات', style: pw.TextStyle(font: bold, fontSize: 14)),
      ...expenses.map((e) => line('${e.title} · ${e.category}', money(e.amount))),
      pw.SizedBox(height: 18),
      pw.Text('أُنشئ من تطبيق TravelMate',
          style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600)),
    ],
  ));

  final bytes = await doc.save();
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/TravelMate-${t.city}.pdf');
  await file.writeAsBytes(bytes);
  return file.path;
}

Future<void> shareTripPdf(AppState s, Trip t) async {
  final path = await buildTripPdf(s, t);
  await Share.shareXFiles([XFile(path)],
      text: 'خطة رحلة ${t.city} من TravelMate');
}

Future<void> shareText(String text, {String? subject}) async {
  await Share.share(text, subject: subject);
}

// ---------------------------------------------------------------- backup
String backupJson(AppState s) => jsonEncode(s.toBackupMap());

Future<void> shareBackup(AppState s) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/travelmate-backup.json');
  await file.writeAsString(backupJson(s));
  await Share.shareXFiles([XFile(file.path, mimeType: 'application/json')],
      text: 'نسخة احتياطية من TravelMate');
}

Future<bool> restoreBackup(AppState s) async {
  final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
  final path = res?.files.single.path;
  if (path == null) return false;
  final raw = await File(path).readAsString();
  final data = jsonDecode(raw);
  if (data is! Map<String, dynamic>) return false;
  await s.restoreFromBackup(data);
  return true;
}

Future<String?> pickAttachmentPath() async {
  final res = await FilePicker.platform.pickFiles(allowMultiple: false);
  return res?.files.single.path;
}

// ---------------------------------------------------------------- calendar (ics)
String icsForBooking(Booking b) {
  String two(int v) => v.toString().padLeft(2, '0');
  String stamp(DateTime d) =>
      '${d.year}${two(d.month)}${two(d.day)}T${two(d.hour)}${two(d.minute)}00';
  return 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//TravelMate//AR//EN\r\n'
      'BEGIN:VEVENT\r\nUID:${b.id}@travelmate\r\nDTSTAMP:${stamp(DateTime.now())}\r\n'
      'DTSTART:${stamp(b.date)}\r\nDTEND:${stamp(b.date.add(const Duration(hours: 2)))}\r\n'
      'SUMMARY:${b.title}\r\nDESCRIPTION:${b.ref} · ${money(b.price)}\r\n'
      'END:VEVENT\r\nEND:VCALENDAR\r\n';
}

Future<void> addBookingToCalendar(Booking b) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/travelmate-${b.id}.ics');
  await file.writeAsString(icsForBooking(b));
  await Share.shareXFiles([XFile(file.path, mimeType: 'text/calendar')],
      text: 'أضف الحجز إلى تقويمك');
}

// ---------------------------------------------------------------- biometrics
final LocalAuthentication _auth = LocalAuthentication();

Future<bool> canUseBiometrics() async {
  try {
    return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
  } catch (_) {
    return false;
  }
}

Future<bool> authenticateBiometric() async {
  try {
    return await _auth.authenticate(
      localizedReason: 'افتح TravelMate',
      options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
    );
  } catch (_) {
    return false;
  }
}

// ---------------------------------------------------------------- reminders
final FlutterLocalNotificationsPlugin _notif = FlutterLocalNotificationsPlugin();
bool _notifReady = false;

Future<void> initNotifications() async {
  if (_notifReady) return;
  try {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _notif.initialize(const InitializationSettings(android: android, iOS: ios));
    await _notif
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _notifReady = true;
  } catch (_) {}
}

Future<void> scheduleReminder(int id, String title, String body, DateTime when) async {
  await initNotifications();
  try {
    await _notif.zonedSchedule(
      id,
      title,
      body,
      _tz(when),
      const NotificationDetails(
        android: AndroidNotificationDetails('travelmate', 'تذكيرات TravelMate',
            channelDescription: 'تذكيرات المهام والوثائق والرحلات',
            importance: Importance.max, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  } catch (_) {}
}

tz.TZDateTime _tz(DateTime d) {
  tzdata.initializeTimeZones();
  final l = tz.local;
  return tz.TZDateTime(l, d.year, d.month, d.day, d.hour, d.minute);
}

Future<void> cancelAllReminders() async {
  try {
    await _notif.cancelAll();
  } catch (_) {}
}
