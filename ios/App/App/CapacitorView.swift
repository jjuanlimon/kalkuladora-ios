import SwiftUI
import Capacitor
import LocalAuthentication

public struct CapacitorView: UIViewControllerRepresentable {
    public func makeUIViewController(context: Context) -> CAPBridgeViewController {
        KalkuladoraViewController()
    }

    public func updateUIViewController(_ vc: CAPBridgeViewController, context: Context) {}
}

class KalkuladoraViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(BiometriaPlugin())
    }
}

@objc(BiometriaPlugin)
public class BiometriaPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "BiometriaPlugin"
    public let jsName = "Biometria"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "isAvailable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "authenticate", returnType: CAPPluginReturnPromise)
    ]

    @objc func isAvailable(_ call: CAPPluginCall) {
        let ctx = LAContext()
        var err: NSError?
        let ok = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        call.resolve(["available": ok])
    }

    @objc func authenticate(_ call: CAPPluginCall) {
        let reason = call.getString("reason") ?? "Desbloquear Kalkuladora"
        let ctx = LAContext()
        ctx.localizedFallbackTitle = "Usar PIN"
        ctx.localizedCancelTitle = "Cancelar"
        ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { ok, error in
            DispatchQueue.main.async {
                if ok {
                    call.resolve(["ok": true])
                } else {
                    call.reject(error?.localizedDescription ?? "Cancelado")
                }
            }
        }
    }
}
