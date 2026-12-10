import CoreLocation
import CryptoKit
import Flutter
import Security
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let compass = QiblaCompass()
  private var compassChannel: FlutterEventChannel?
  private let prayerReminders = PrayerReminders()
  private var journalProtectionChannel: FlutterMethodChannel?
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
    let headingChannel = FlutterEventChannel(
      name: "uz.vasl.app/compass",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    headingChannel.setStreamHandler(compass)
    compassChannel = headingChannel
    let protectionChannel = FlutterMethodChannel(
      name: "uz.vasl.app/prayer_journal_protection",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    let protection = PrayerJournalProtection()
    protectionChannel.setMethodCallHandler(protection.handle)
    journalProtectionChannel = protectionChannel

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

private struct PrayerJournalProtection {
  private enum ProtectionError: Error {
    case keychain
    case invalidPayload
  }

  private var query: [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "uz.vasl.app",
      kSecAttrAccount as String: "prayerJournal.v1",
    ]
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "seal" || call.method == "open" else {
      result(FlutterMethodNotImplemented)
      return
    }
    do {
      guard let payload = (call.arguments as? FlutterStandardTypedData)?.data else {
        throw ProtectionError.invalidPayload
      }
      let existing = try loadKey()
      if call.method == "seal" {
        let key = try existing ?? createKey()
        guard let sealed = try AES.GCM.seal(payload, using: key).combined else {
          throw ProtectionError.invalidPayload
        }
        result(FlutterStandardTypedData(bytes: identifier(for: key) + sealed))
      } else {
        guard payload.count >= 16 + 12 + 16 else {
          throw ProtectionError.invalidPayload
        }
        guard let key = existing, payload.prefix(16) == identifier(for: key) else {
          result(nil)
          return
        }
        let sealed = try AES.GCM.SealedBox(combined: Data(payload.dropFirst(16)))
        result(FlutterStandardTypedData(bytes: try AES.GCM.open(sealed, using: key)))
      }
    } catch {
      result(FlutterError(
        code: "journal_protection",
        message: "Could not access the protected journal",
        details: nil
      ))
    }
  }

  private func identifier(for key: SymmetricKey) -> Data {
    key.withUnsafeBytes { Data(SHA256.hash(data: Data($0)).prefix(16)) }
  }

  private func loadKey() throws -> SymmetricKey? {
    var attributes = query
    attributes[kSecReturnData as String] = true
    attributes[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(attributes as CFDictionary, &item)
    if status == errSecItemNotFound { return nil }
    guard status == errSecSuccess, let data = item as? Data, data.count == 32 else {
      throw ProtectionError.keychain
    }
    return SymmetricKey(data: data)
  }

  private func createKey() throws -> SymmetricKey {
    let key = SymmetricKey(size: .bits256)
    var attributes = query
    attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    attributes[kSecValueData as String] = key.withUnsafeBytes { Data($0) }
    let status = SecItemAdd(attributes as CFDictionary, nil)
    if status == errSecDuplicateItem, let existing = try loadKey() { return existing }
    guard status == errSecSuccess else { throw ProtectionError.keychain }
    return key
  }
}

private final class QiblaCompass: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private lazy var manager: CLLocationManager = {
    let manager = CLLocationManager()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyKilometer
    return manager
  }()
  private var sink: FlutterEventSink?
  private var updating = false

  override init() {
    super.init()
    let notifications = NotificationCenter.default
    notifications.addObserver(
      self, selector: #selector(refresh), name: UIApplication.didBecomeActiveNotification,
      object: nil
    )
    notifications.addObserver(
      self, selector: #selector(pause), name: UIApplication.willResignActiveNotification,
      object: nil
    )
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError? {
    sink = events
    refresh()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    pause()
    return nil
  }

  @objc private func refresh() {
    guard sink != nil, UIApplication.shared.applicationState == .active else { return }
    let authorized = manager.authorizationStatus == .authorizedWhenInUse
      || manager.authorizationStatus == .authorizedAlways
    guard CLLocationManager.headingAvailable(), authorized else {
      pause()
      return
    }
    guard !updating else { return }
    manager.headingOrientation = displayOrientation
    updating = true
    manager.startUpdatingLocation()
    manager.startUpdatingHeading()
  }

  @objc private func pause() {
    if updating {
      updating = false
      manager.stopUpdatingHeading()
      manager.stopUpdatingLocation()
    }
    sink?([String: Any]())
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    refresh()
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading heading: CLHeading) {
    guard updating else { return }
    let orientation = displayOrientation
    if manager.headingOrientation != orientation {
      manager.headingOrientation = orientation
      return
    }
    if heading.headingAccuracy < 0 {
      sink?(["needsCalibration": true])
    } else if heading.trueHeading >= 0 {
      sink?(["heading": heading.trueHeading])
    } else {
      sink?([String: Any]())
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    if updating {
      sink?([String: Any]())
    }
  }

  private var displayOrientation: CLDeviceOrientation {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    switch scene?.interfaceOrientation {
    case .landscapeLeft: return .landscapeRight
    case .landscapeRight: return .landscapeLeft
    case .portraitUpsideDown: return .portraitUpsideDown
    default: return .portrait
    }
  }
}
