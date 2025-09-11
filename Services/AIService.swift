import Foundation

struct AISessionResponse: Decodable {
    let session_id: String
    let script: String
    let duration_seconds: Int
}

struct JournalAnalysis: Decodable {
    let sentiment: String
    let score: Double
    let recommendations: [String]
}

final class AIService {
    static let shared = AIService()
    private init() {}

    private var baseURLString = "https://api.your-backend.com" // update when you have an endpoint

    private func request(_ path: String) -> URLRequest {
        let url = URL(string: baseURLString + path)!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return req
    }

    func createSession(userId: String, type: String, context: [String:Any]) async throws -> AISessionResponse {
        var req = request("/ai/session")
        let body: [String:Any] = ["user_id": userId, "type": type, "context": context]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        return try await NetworkClient.shared.request(req)
    }

    func analyzeJournal(userId: String, text: String) async throws -> JournalAnalysis {
        var req = request("/ai/analyze_journal")
        let body = ["user_id": userId, "text": text]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        return try await NetworkClient.shared.request(req)
    }
}
