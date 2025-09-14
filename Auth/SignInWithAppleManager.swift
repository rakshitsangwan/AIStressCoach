import Foundation
import AuthenticationServices
import CryptoKit
import SwiftUI

final class SignInWithAppleManager: NSObject, ObservableObject {
    static let shared = SignInWithAppleManager()
    @Published var userId: String?

    private var currentNonce: String?

    func startSignInWithAppleFlow() async throws {
        let nonce = Self.randomNonceString()
        currentNonce = nonce

        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.sha256(nonce)

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    // Helpers
    private static func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }

    private static func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] =
          Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remaining = length

        while remaining > 0 {
            let randoms: [UInt8] = (0 ..< 16).map { _ in
                var b: UInt8 = 0
                let _ = SecRandomCopyBytes(kSecRandomDefault, 1, &b)
                return b
            }
            randoms.forEach { r in
                if remaining == 0 { return }
                if r < charset.count {
                    result.append(charset[Int(r) % charset.count])
                    remaining -= 1
                }
            }
        }
        return result
    }
}

// MARK: - ASAuthorizationControllerDelegate & Presentation
extension SignInWithAppleManager: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }
        let userIdentifier = credential.user
        userId = userIdentifier

        if let identityToken = credential.identityToken, let tokenString = String(data: identityToken, encoding: .utf8) {
            KeychainHelper.standard.save(tokenString, service: "com.yourcompany.aistresscoach", account: "apple_id_token")
        }

        print("Signed in Apple user:", userIdentifier)
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Sign in with Apple error:", error)
    }
}
