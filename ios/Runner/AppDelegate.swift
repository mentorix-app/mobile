import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // До конца запуска: иначе нажатие, которым открыли закрытое приложение, теряется.
    UNUserNotificationCenter.current().delegate = PushNotifications.shared
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    PushNotifications.shared.connect(messenger: engineBridge.applicationRegistrar.messenger())
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    PushNotifications.shared.didRegister(deviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
    PushNotifications.shared.didFailToRegister(error: error)
  }
}

/// APNs: токен устройства и нажатия на push. Канал — `mentorix/push`, вторая
/// сторона — `lib/features/push/data/apns_push_messaging.dart`.
final class PushNotifications: NSObject, UNUserNotificationCenterDelegate {
  static let shared = PushNotifications()

  private var channel: FlutterMethodChannel?

  /// Dart вызвал `attach` и слушает канал; до этого нажатие ждёт в `pendingRoute`.
  private var isAttached = false
  private var pendingRoute: String?

  /// Одно нажатие при запуске приходит и в сцену, и в делегат центра уведомлений.
  private var handledResponse: String?

  func connect(messenger: FlutterBinaryMessenger) {
    isAttached = false
    let channel = FlutterMethodChannel(name: "mentorix/push", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "attach":
      isAttached = true
      result(pendingRoute)
      pendingRoute = nil
    case "register":
      UIApplication.shared.registerForRemoteNotifications()
      result(nil)
    case "unregister":
      UIApplication.shared.unregisterForRemoteNotifications()
      result(nil)
    case "canAskPermission":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        DispatchQueue.main.async { result(settings.authorizationStatus == .notDetermined) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func didRegister(deviceToken: Data) {
    channel?.invokeMethod(
      "token",
      arguments: [
        "token": deviceToken.map { String(format: "%02x", $0) }.joined(),
        "environment": Self.apnsEnvironment,
      ])
  }

  func didFailToRegister(error: Error) {
    let error = error as NSError
    channel?.invokeMethod("registrationFailed", arguments: "\(error.domain) \(error.code)")
  }

  func handle(response: UNNotificationResponse) {
    let request = response.notification.request
    guard request.trigger is UNPushNotificationTrigger,
      response.actionIdentifier == UNNotificationDefaultActionIdentifier
    else { return }

    let id = "\(request.identifier) \(response.notification.date.timeIntervalSince1970)"
    guard id != handledResponse else { return }
    handledResponse = id

    guard let route = request.content.userInfo["route"] as? String else { return }
    if isAttached {
      channel?.invokeMethod("tap", arguments: route)
    } else {
      pendingRoute = route
    }
  }

  // MARK: - UNUserNotificationCenterDelegate

  /// Push при открытом приложении показываем баннером. Локальные (напоминания,
  /// таймер) при открытом приложении не показывались и раньше.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let isPush = notification.request.trigger is UNPushNotificationTrigger
    completionHandler(isPush ? [.banner, .list, .sound] : [])
  }

  /// Нажатие на локальное уведомление просто открывает приложение, как и раньше.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    handle(response: response)
    completionHandler()
  }

  // MARK: - Среда APNs

  /// `sandbox` или `production` — по entitlement `aps-environment` из профиля,
  /// которым подписана сборка, а не по debug/release: release из Xcode тоже
  /// sandbox. В сборке из TestFlight и App Store профиля нет — это production.
  /// Пустая строка — профиль есть, но среда в нём не указана.
  private static let apnsEnvironment: String = {
    #if targetEnvironment(simulator)
      return "sandbox"
    #else
      guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision")
      else { return "production" }

      // Файл — подписанный контейнер, внутри которого лежит обычный plist.
      guard let data = try? Data(contentsOf: url),
        let start = data.range(of: Data("<?xml".utf8)),
        let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex),
        let plist = try? PropertyListSerialization.propertyList(
          from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil)
          as? [String: Any],
        let entitlements = plist["Entitlements"] as? [String: Any]
      else { return "" }

      switch entitlements["aps-environment"] as? String {
      case "development": return "sandbox"
      case "production": return "production"
      default: return ""
      }
    #endif
  }()
}
