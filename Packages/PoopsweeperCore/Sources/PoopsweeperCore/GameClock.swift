import Foundation

/// Tracks play time. Pure value type: the caller supplies "now", which keeps it deterministic and testable.
public struct GameClock: Hashable, Codable, Sendable {
    public enum State: Hashable, Codable, Sendable {
        case idle
        case running(since: Date)
        case paused
        case stopped
    }

    public private(set) var state: State = .idle
    /// Time accumulated before the current running interval.
    public private(set) var accumulated: TimeInterval = 0

    public init() {}

    public var isRunning: Bool {
        if case .running = state { return true }
        return false
    }

    public func elapsed(at now: Date) -> TimeInterval {
        if case .running(let since) = state {
            return accumulated + max(0, now.timeIntervalSince(since))
        }
        return accumulated
    }

    public mutating func start(at now: Date) {
        guard state == .idle else { return }
        state = .running(since: now)
    }

    public mutating func pause(at now: Date) {
        guard case .running = state else { return }
        accumulated = elapsed(at: now)
        state = .paused
    }

    public mutating func resume(at now: Date) {
        guard state == .paused else { return }
        state = .running(since: now)
    }

    public mutating func stop(at now: Date) {
        switch state {
        case .running: accumulated = elapsed(at: now)
        case .idle, .paused, .stopped: break
        }
        state = .stopped
    }
}
