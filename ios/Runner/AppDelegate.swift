import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerBackupExclusion(engineBridge.pluginRegistry)
  }

  /// Schließt die Reflexionsdaten von iCloud- und Computer-Sicherungen aus
  /// (ADR-019, P8c). Aufruf aus Dart: `excludeReflectionDataFromBackup`.
  /// Setzt die Markierung auf den Ordner und alle enthaltenen Dateien, weil
  /// sie bei Dateioperationen zurückgesetzt werden kann.
  private func registerBackupExclusion(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "MeinLebensplanBackupExclusion") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "de.mahnke.meinlebensplan/backup",
      binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup",
        let args = call.arguments as? [String: Any],
        let path = args["path"] as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        var urls = [URL(fileURLWithPath: path, isDirectory: true)]
        let contents = try FileManager.default.contentsOfDirectory(atPath: path)
        urls += contents.map { URL(fileURLWithPath: path).appendingPathComponent($0) }
        for var url in urls {
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          try url.setResourceValues(values)
        }
        result(true)
      } catch {
        result(FlutterError(
          code: "exclude_failed", message: error.localizedDescription, details: nil))
      }
    }
  }
}
