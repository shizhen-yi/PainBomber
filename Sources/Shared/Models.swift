import Foundation

struct Todo: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var text: String
    var createdAt: Date = Date()
    var done: Bool = false
}

struct SorePoint: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var text: String
    var createdAt: Date = Date()
}

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var role: Role
    var text: String
    var createdAt: Date = Date()

    enum Role: String, Codable, Hashable {
        case user
        case ai
        case system
    }
}
