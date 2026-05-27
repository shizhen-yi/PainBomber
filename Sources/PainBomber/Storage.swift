import Foundation
import Combine

@MainActor
final class Storage: ObservableObject {
    static let shared = Storage()

    @Published var todos: [Todo] = []
    @Published var sorePoints: [SorePoint] = []
    @Published var chatMessages: [ChatMessage] = []
    @Published var apiKey: String = ""
    @Published var bombDurationMinutes: Int = 10

    private let defaults = UserDefaults.standard
    private enum Keys {
        static let todos = "pb.todos"
        static let sorePoints = "pb.sorePoints"
        static let chatMessages = "pb.chatMessages"
        static let apiKey = "pb.apiKey"
        static let bombDurationMinutes = "pb.bombDurationMinutes"
    }

    private init() {
        load()
    }

    func load() {
        todos = decode([Todo].self, key: Keys.todos) ?? []
        sorePoints = decode([SorePoint].self, key: Keys.sorePoints) ?? defaultSorePoints()
        chatMessages = decode([ChatMessage].self, key: Keys.chatMessages) ?? []
        apiKey = defaults.string(forKey: Keys.apiKey) ?? ""
        let saved = defaults.integer(forKey: Keys.bombDurationMinutes)
        bombDurationMinutes = saved > 0 ? saved : 10
    }

    private func defaultSorePoints() -> [SorePoint] {
        [
            SorePoint(text: "同龄人都年薪百万了"),
            SorePoint(text: "就这执行力你拿什么财富自由"),
            SorePoint(text: "你妈还在为你的工作发愁"),
        ]
    }

    func addTodo(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        todos.append(Todo(text: text))
        persistTodos()
    }

    func toggleTodo(_ id: UUID) {
        if let i = todos.firstIndex(where: { $0.id == id }) {
            todos[i].done.toggle()
            persistTodos()
        }
    }

    func deleteTodo(_ id: UUID) {
        todos.removeAll { $0.id == id }
        persistTodos()
    }

    func addSorePoint(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        sorePoints.append(SorePoint(text: text))
        persistSorePoints()
    }

    func deleteSorePoint(_ id: UUID) {
        sorePoints.removeAll { $0.id == id }
        persistSorePoints()
    }

    func appendChat(_ message: ChatMessage) {
        chatMessages.append(message)
        persistChat()
    }

    func clearChat() {
        chatMessages.removeAll()
        persistChat()
    }

    func setApiKey(_ key: String) {
        apiKey = key
        defaults.set(key, forKey: Keys.apiKey)
    }

    func setBombDuration(_ minutes: Int) {
        bombDurationMinutes = max(1, minutes)
        defaults.set(bombDurationMinutes, forKey: Keys.bombDurationMinutes)
    }

    var unfinishedTodos: [Todo] {
        todos.filter { !$0.done }
    }

    private func persistTodos() { encode(todos, key: Keys.todos) }
    private func persistSorePoints() { encode(sorePoints, key: Keys.sorePoints) }
    private func persistChat() { encode(chatMessages, key: Keys.chatMessages) }

    private func encode<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
