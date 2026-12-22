import UIKit
import WebKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = WebVC()
        window?.makeKeyAndVisible()
        return true
    }
}

class WebVC: UIViewController, WKScriptMessageHandler {
    var web: WKWebView!
    var buffer = Data()

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "guardar")
        web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1)
        view = web
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .all }

    // Recibe el archivo guardado desde el HTML, por partes, y abre "Guardar en Archivos"
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any],
              let name = d["name"] as? String, let b64 = d["chunk"] as? String,
              let i = d["i"] as? Int, let last = d["last"] as? Bool,
              let part = Data(base64Encoded: b64) else { return }
        if i == 0 { buffer = Data() }
        buffer.append(part)
        guard last else { return }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = docs.appendingPathComponent((name as NSString).lastPathComponent)
        try? buffer.write(to: url)
        buffer = Data()
        let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        share.popoverPresentationController?.sourceView = view
        share.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
        present(share, animated: true)
    }
}
