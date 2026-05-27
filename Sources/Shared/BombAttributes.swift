import ActivityKit
import Foundation

struct BombAttributes: ActivityAttributes {
    public typealias ContentState = State

    public struct State: Codable, Hashable {
        var insult: String
        var todoSummary: String
        var elapsedSeconds: Int
        var stage: Stage

        enum Stage: String, Codable, Hashable {
            case warming
            case bombing
            case escalating
        }
    }

    var startedAt: Date
}
