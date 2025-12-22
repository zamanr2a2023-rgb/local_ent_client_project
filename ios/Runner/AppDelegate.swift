import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !apiKey.isEmpty {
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
        if call.method == "isGoogleMapsAvailable" {
          let apiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String
          let isAvailable = (apiKey?.isEmpty == false)
          if isAvailable {
            NSLog("AppDelegate: Google Maps availability check passed.")
          } else {
            NSLog("AppDelegate: Google Maps availability check failed.")
          }
          result(isAvailable)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
