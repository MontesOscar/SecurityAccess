import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var canalDescargas: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    canalDescargas = FlutterMethodChannel(
      name: "com.example.security_access/descargas",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    canalDescargas?.setMethodCallHandler { call, result in
      guard call.method == "guardarCsv" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let argumentos = call.arguments as? [String: Any],
        let nombre = argumentos["nombre"] as? String,
        let contenido = argumentos["contenido"] as? String
      else {
        result(
          FlutterError(
            code: "descarga",
            message: "Faltan los datos del archivo.",
            details: nil
          )
        )
        return
      }
      do {
        try Self.guardarCsv(nombre: nombre, contenido: contenido)
        result(nil)
      } catch {
        result(
          FlutterError(
            code: "descarga",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }
  }

  private static func guardarCsv(nombre: String, contenido: String) throws {
    let seguro = nombre
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "\\", with: "_")
    guard let datos = contenido.data(using: .utf8) else {
      throw CocoaError(.fileWriteUnknown)
    }
    let carpeta = FileManager.default.urls(
      for: .documentDirectory,
      in: .userDomainMask
    )[0]
    try datos.write(to: carpeta.appendingPathComponent(seguro), options: .atomic)
  }
}
