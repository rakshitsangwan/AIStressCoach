import Foundation

enum NetworkError: Error {
    case invalidURL, transport(Error), server(Int, Data?)
}

final class NetworkClient {
    static let shared = NetworkClient()
    private let session: URLSession

    private init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: cfg)
    }

    func request<T: Decodable>(_ endpoint: URLRequest) async throws -> T {
        do {
            let (data, resp) = try await session.data(for: endpoint)
            guard let http = resp as? HTTPURLResponse else {
                throw NetworkError.invalidURL
            }
            guard (200..<300).contains(http.statusCode) else {
                throw NetworkError.server(http.statusCode, data)
            }
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            throw NetworkError.transport(error)
        }
    }
}
