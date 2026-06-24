import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private func googleMapsApiKey() -> String? {
    guard let rawApiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String else {
      return nil
    }
    let apiKey = rawApiKey.trimmingCharacters(in: .whitespacesAndNewlines)
    if apiKey.isEmpty || apiKey.hasPrefix("$(") {
      return nil
    }
    return apiKey
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let apiKey = googleMapsApiKey() {
      GMSServices.provideAPIKey(apiKey)
      NSLog("AppDelegate: Google Maps API key configured.")
    } else {
      NSLog("AppDelegate: Google Maps API key is missing.")
    }

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "local_transport/maps",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "isGoogleMapsAvailable":
          let isAvailable = self.googleMapsApiKey() != nil
          if isAvailable {
            NSLog("AppDelegate: Google Maps availability check passed.")
          } else {
            NSLog("AppDelegate: Google Maps availability check failed.")
          }
          result(isAvailable)
        case "getGoogleMapsApiKey":
          let apiKey = self.googleMapsApiKey() ?? ""
          NSLog("AppDelegate: Google Maps API key requested by Dart: \(apiKey.isEmpty == false).")
          result(apiKey)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
