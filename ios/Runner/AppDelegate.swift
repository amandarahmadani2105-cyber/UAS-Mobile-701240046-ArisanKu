import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // WAJIB buat flutter_local_notifications di iOS.
    // Tanpa baris ini, notifikasi yang waktunya tiba saat app lagi DIBUKA
    // ditelan sistem tanpa pesan error: jadwalnya jalan, tapi tidak ada yang
    // muncul di layar. Yang muncul cuma kalau app sedang ditutup/di belakang,
    // makanya kelihatannya kadang muncul kadang tidak.
    // DarwinNotificationDetails(presentAlert: true) baru dipakai kalau
    // delegate-nya diisi di sini.
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
