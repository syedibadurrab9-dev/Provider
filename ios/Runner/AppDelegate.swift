import UIKit
import Flutter
import AppAuth

@main
@objc class AppDelegate: FlutterAppDelegate {

  override func application(
    _ application: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey : Any] = [:]
  ) -> Bool {

    if let scheme = url.scheme, scheme.contains("msauth") {
      // Handle the AppAuth redirect URL
      if OIDAuthState.handleRedirectURL(url) {
        return true
      }
    }

    return false
  }
}
