import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../utils/format_rupiah.dart';

class NotifikasiService {
  static final _notif = FlutterLocalNotificationsPlugin();

  // Kalau user menolak prompt izin, semua jadwal di bawah tetap dibuat tapi
  // tidak pernah muncul di layar. Hasilnya disimpan di sini biar bisa dicek.
  static bool izinDiberikan = true;

  // Nama berkas nada dering, tanpa ekstensi untuk Android (res/raw) dan
  // dengan ekstensi untuk iOS (ikut di-bundle lewat Xcode).
  static const _namaDering = 'dering_arisan';

  // Channel Android TIDAK BISA diubah setelah dibuat: kalau suara atau
  // getarnya diganti, channel lamanya harus diganti ID juga. Makanya ID-nya
  // diberi akhiran versi. Naikkan versinya kalau nanti deringnya diganti lagi.
  static const _idChannel = 'arisanku_reminder_v2';

  // Getar: tunggu 0 ms, getar 600, diam 300, getar 600, diam 300, getar 900.
  // Sengaja panjang biar kerasa walau HP ada di dalam tas.
  static final _polaGetar = Int64List.fromList([0, 600, 300, 600, 300, 900]);

  /// Satu sumber untuk semua notifikasi, biar dering dan getarnya seragam.
  static NotificationDetails get _details => NotificationDetails(
        android: AndroidNotificationDetails(
          _idChannel,
          'Pengingat Arisan',
          channelDescription: 'Pengingat jatuh tempo arisan',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
          playSound: true,
          sound: const RawResourceAndroidNotificationSound(_namaDering),
          // Dibunyikan seperti alarm, jadi tetap kedengaran walau volume
          // notifikasi biasa sedang kecil.
          audioAttributesUsage: AudioAttributesUsage.alarm,
          enableVibration: true,
          vibrationPattern: _polaGetar,
          enableLights: true,
        ),
        // Tanpa ini, di iPhone notifnya tidak muncul kalau app lagi dibuka
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: '$_namaDering.caf',
          // iOS tidak bisa diatur pola getarnya; getarnya ikut suara notif
          // sesuai setelan Haptics di HP masing-masing.
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      );

  static Future<void> init() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {}
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Tanpa setting iOS, initialize() melempar error dan app gagal jalan di iPhone
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const setting = InitializationSettings(android: android, iOS: ios);
    await _notif.initialize(setting);

    final iosPlugin = _notif.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      final ok = await iosPlugin.requestPermissions(alert: true, badge: true, sound: true);
      izinDiberikan = ok ?? false;
    }

    final androidPlugin = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final ok = await androidPlugin.requestNotificationsPermission();
      izinDiberikan = ok ?? false;
      await androidPlugin.requestExactAlarmsPermission();
      // Channel versi lama tidak punya dering dan pola getar ini, dan isinya
      // tidak bisa diubah. Dibuang biar tidak nyangkut di setelan HP user.
      await androidPlugin.deleteNotificationChannel('arisanku_reminder');
    }
  }

  /// Berapa notifikasi yang benar-benar masih terpasang. Dipakai buat ngecek
  /// kalau notifnya tidak muncul: kalau 0, berarti memang tidak ada jadwal.
  static Future<int> jumlahTertunda() async {
    try {
      final pending = await _notif.pendingNotificationRequests();
      return pending.length;
    } catch (_) {
      return 0;
    }
  }

  // ID arisan dibuat dari milidetik, terlalu besar buat ID notifikasi Android
  // (maksimal 2.147.483.647). Dipotong dulu biar muat, tapi tetap nyambung
  // ke arisannya, jadi notifnya bisa dibatalkan atau dijadwal ulang.
  static int _idNotif(int idArisan) => idArisan % 100000000;

  // Ubah 'HH:mm' jadi angka jam dan menit. Kalau formatnya aneh, pakai 08:00.
  static (int, int) pecahJam(String jamBayar) {
    try {
      final bagian = jamBayar.split(':');
      final j = int.parse(bagian[0]);
      final m = int.parse(bagian[1]);
      if (j >= 0 && j <= 23 && m >= 0 && m <= 59) return (j, m);
    } catch (_) {}
    return (8, 0);
  }

  /// Mengembalikan jumlah notifikasi yang berhasil dipasang (0, 1, atau 2).
  /// 0 berarti tanggal dan jamnya sudah lewat, jadi tidak ada yang dijadwalkan.
  static Future<int> jadwalkan({
    required int id,
    required String namaArisan,
    required String owner,
    required int nominal,
    required DateTime tanggalBayar,
    required String jamBayar,
  }) async {
    final (jam, menit) = pecahJam(jamBayar);
    var terpasang = 0;
    final details = _details;
    final hMin1 = tanggalBayar.subtract(const Duration(days: 1));
    final jadwalHMin1 = tz.TZDateTime(tz.local, hMin1.year, hMin1.month, hMin1.day, jam, menit);
    if (jadwalHMin1.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notif.zonedSchedule(
        _idNotif(id) * 10 + 1,
        'Besok Bayar Arisan!',
        'Besok bayar $namaArisan ${formatRp(nominal)} ke $owner ya!',
        jadwalHMin1,
        details,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      terpasang++;
    }
    final jadwalHariH = tz.TZDateTime(tz.local, tanggalBayar.year, tanggalBayar.month, tanggalBayar.day, jam, menit);
    if (jadwalHariH.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notif.zonedSchedule(
        _idNotif(id) * 10 + 2,
        'Saatnya Bayar!',
        'Hari ini bayar $namaArisan ${formatRp(nominal)} ke $owner!',
        jadwalHariH,
        details,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      terpasang++;
    }
    return terpasang;
  }

  static Future<void> batalkan(int id) async {
    await _notif.cancel(_idNotif(id) * 10 + 1);
    await _notif.cancel(_idNotif(id) * 10 + 2);
  }

  static Future<void> tesJadwal() async {
    final details = _details;
    try {
      final jadwal = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));
      await _notif.zonedSchedule(
        999,
        'Tes Terjadwal ArisanKu',
        'Ini tes 1 menit, kalau muncul berarti berhasil!',
        jadwal,
        details,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      final pending = await _notif.pendingNotificationRequests();
      await _notif.show(
        998,
        'Pending: ${pending.length} Zona: ${tz.local.name}',
        'Jadwal: $jadwal',
        details,
      );
    } catch (e) {
      await _notif.show(998, 'Debug ERROR', 'Errornya: $e', details);
    }
  }
}