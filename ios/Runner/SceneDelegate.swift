import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    // Приложение было закрыто, и его открыли нажатием на уведомление.
    if let response = connectionOptions.notificationResponse {
      PushNotifications.shared.handle(response: response)
    }
  }
}
