import Foundation

struct Session: Identifiable, Codable {
    let id: String
    let script: String
    let duration: TimeInterval
    let createdAt: Date
}
