import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotifikasiService {
  static final _notif = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const setting = InitializationSettings(android: android);
    await _notif.initialize(setting);
    await _notif.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
  }

  static Future<void> jadwalkan({
    required int id,
    required String namaArisan,
    required String owner,
    required int nominal,
    required DateTime tanggalBayar,
  }) async {
    // TES 10 DETIK - OTOMATIS IKUT KEJADWAL PAS SIMPAN
    await _notif.zonedSchedule(
      999,
      'ArisanKu 💕 - TES NOTIF!',
      'Kalau ini muncul, berarti notif kamu UDAH AKTIF!',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'arisanku_reminder',
          'Pengingat Arisan',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );

    final hMin1 = tanggalBayar.subtract(const Duration(days: 1));

    await _notif.zonedSchedule(
      id * 10 + 1,
      'Besok Bayar Arisan!',
      'Besok bayar $namaArisan Rp $nominal ke $owner ya!',
      tz.TZDateTime(tz.local, hMin1.year, hMin1.month, hMin1.day, 8, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'arisanku_reminder',
          'Pengingat Arisan',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );

    await _notif.zonedSchedule(
      id * 10 + 2,
      'Saatnya Bayar!',
      'Hari ini bayar $namaArisan Rp $nominal ke $owner!',
      tz.TZDateTime(tz.local, tanggalBayar.year, tanggalBayar.month, tanggalBayar.day, 8, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'arisanku_reminder',
          'Pengingat Arisan',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> batalkan(int id) async {
    await _notif.cancel(id * 10 + 1);
    await _notif.cancel(id * 10 + 2);
  }
}