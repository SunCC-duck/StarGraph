import Foundation

/// 从 Secrets.plist 加载敏感配置
/// 该文件不应提交到 Git (.gitignore)
final class Secrets {
    static let shared = Secrets()

    let workerURL: String
    let appSecret: String

    private init() {
        guard let path = Bundle.main.path(forResource: "Secrets", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path) as? [String: String]
        else {
            fatalError("Secrets.plist not found. See Secrets.example.plist for template.")
        }

        self.workerURL = dict["WORKER_URL"] ?? ""
        self.appSecret = dict["APP_SECRET"] ?? ""

        guard !workerURL.isEmpty, !appSecret.isEmpty else {
            fatalError("Secrets.plist missing required keys: WORKER_URL, APP_SECRET")
        }
    }
}
