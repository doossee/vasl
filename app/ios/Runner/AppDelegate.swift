import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let prayerReminders = PrayerReminders()
  private var reminderChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = prayerReminders
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(reminderClockChanged),
      name: UIApplication.significantTimeChangeNotification,
      object: nil
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "uz.vasl.app/prayer_reminders",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler(prayerReminders.handle)
    reminderChannel = channel
    prayerReminders.onFajrAlarmDelivered = { [weak self] in
      self?.reminderChannel?.invokeMethod("fajrAlarmDelivered", arguments: nil)
    }
  }

  @objc private func reminderClockChanged() {
    reminderChannel?.invokeMethod("changed", arguments: nil)
  }
}

private final class PrayerReminders: NSObject, UNUserNotificationCenterDelegate {
  private let center = UNUserNotificationCenter.current()
  private let prefix = "vasl.prayer."
  var onFajrAlarmDelivered: (() -> Void)?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "status":
      center.getNotificationSettings { settings in
        let allowed: Bool
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: allowed = true
        default: allowed = false
        }
        result([
          "notificationsAllowed": allowed,
          "exactAlarmsAllowed": true,
          "batteryRestricted": false,
        ])
      }
    case "pending":
      center.getPendingNotificationRequests { requests in
        var pending: [String: [String: Any]] = [:]
        for request in requests where request.identifier.hasPrefix(self.prefix) {
          guard let at = request.content.userInfo["at"] as? NSNumber,
                let mode = request.content.userInfo["mode"] as? String else { continue }
          pending[request.identifier] = ["at": at, "mode": mode]
        }
        result(pending)
      }
    case "schedule":
      guard let id = arguments["id"] as? String, id.hasPrefix(prefix),
            let time = arguments["at"] as? NSNumber,
            let mode = arguments["mode"] as? String,
            let title = arguments["title"] as? String else {
        result(FlutterError(code: "prayer_reminders", message: "Invalid reminder", details: nil))
        return
      }
      schedule(id: id, time: time, mode: mode, title: title, result: result)
    case "cancel":
      guard let id = arguments["id"] as? String, id.hasPrefix(prefix) else {
        result(FlutterError(code: "prayer_reminders", message: "Invalid identifier", details: nil))
        return
      }
      center.removePendingNotificationRequests(withIdentifiers: [id])
      result(nil)
    case "openSettings":
      guard arguments["recovery"] as? String == "notifications" else {
        result(FlutterError(code: "prayer_reminders", message: "Unsupported settings", details: nil))
        return
      }
      openNotificationSettings(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func schedule(id: String, time: NSNumber, mode: String, title: String,
                        result: @escaping FlutterResult) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.sound = mode == "vibration" ? nil : .default
    content.userInfo = ["at": time, "mode": mode]

    let instant = Date(timeIntervalSince1970: time.doubleValue / 1000)
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let components = calendar.dateComponents(
      [.calendar, .timeZone, .year, .month, .day, .hour, .minute, .second], from: instant
    )
    let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
    let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    center.add(request) { error in
      if let error {
        result(FlutterError(code: "prayer_reminders", message: error.localizedDescription,
                            details: nil))
      } else {
        result(nil)
      }
    }
  }

  private func openNotificationSettings(result: @escaping FlutterResult) {
    center.getNotificationSettings { settings in
      if settings.authorizationStatus == .notDetermined {
        self.center.requestAuthorization(options: [.alert, .sound]) { _, error in
          if let error {
            result(FlutterError(code: "prayer_reminders", message: error.localizedDescription,
                                details: nil))
          } else {
            result(nil)
          }
        }
      } else {
        DispatchQueue.main.async {
          guard let url = URL(string: UIApplication.openSettingsURLString) else {
            result(FlutterError(code: "prayer_reminders", message: "Settings unavailable",
                                details: nil))
            return
          }
          UIApplication.shared.open(url) { opened in
            result(opened ? nil : FlutterError(code: "prayer_reminders",
                                               message: "Settings unavailable", details: nil))
          }
        }
      }
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound])
    } else {
      completionHandler([.alert, .sound])
    }
    if notification.request.identifier == "vasl.prayer.wake-up.fajr" {
      DispatchQueue.main.async { [weak self] in
        self?.onFajrAlarmDelivered?()
      }
    }
  }
}
