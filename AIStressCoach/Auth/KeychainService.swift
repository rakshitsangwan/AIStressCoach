import Foundation

final class KeychainService {
    static let shared = KeychainService()
    private init() {}

    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "ai.token") // placeholder; replace with Keychain API in prod
    }

    func getToken() -> String? {
        return UserDefaults.standard.string(forKey: "ai.token")
    }
}
