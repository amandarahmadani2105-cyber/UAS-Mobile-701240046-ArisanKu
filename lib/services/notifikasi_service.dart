import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotifikasiService {
  static final _notif = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {}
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
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'arisanku_reminder',
        'Pengingat Arisan',
        channelDescription: 'Pengingat jatuh tempo arisan',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
      ),
    );

    // JADWAL ASLI - H-1 jam 08:00
    final hMin1 = tanggalBayar.subtract(const Duration(days: 1));
    final jadwalHMin1 = tz.TZDateTime(tz.local, hMin1.year, hMin1.month, hMin1.day, 8, 0);
    if (jadwalHMin1.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notif.zonedSchedule(
        id * 10 + 1,
        'Besok Bayar Arisan!',
        'Besok bayar $namaArisan Rp $nominal ke $owner ya!',
        jadwalHMin1,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    // JADWAL ASLI - HARI H jam 08:00
    final jadwalHariH = tz.TZDateTime(tz.local, tanggalBayar.year, tanggalBayar.month, tanggalBayar.day, 8, 0);
    if (jadwalHariH.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notif.zonedSchedule(
        id * 10 + 2,
        'Saatnya Bayar!',
        'Hari ini bayar $namaArisan Rp $nominal ke $owner!',
        jadwalHariH,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  static Future<void> batalkan(int id) async {
    await _notif.cancel(id * 10 + 1);
    await _notif.cancel(id * 10 + 2);
  }
}