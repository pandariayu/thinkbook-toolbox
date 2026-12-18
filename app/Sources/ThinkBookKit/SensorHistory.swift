import Foundation

/// The last few minutes of temperature and fan readings, for the panel's charts.
/// Kept in memory only; it starts empty when the app launches.
public struct SensorHistory: Equatable, Sendable {
    public struct Sample: Equatable, Sendable, Identifiable {
        public var date: Date
        public var sensors: Sensors
        public var id: Date { date }
    }

    public static let defaultWindow: TimeInterval = 10 * 60

    public private(set) var samples: [Sample] = []
    public let window: TimeInterval

    public init(window: TimeInterval = SensorHistory.defaultWindow) {
        self.window = window
    }

    /// Adds a reading and drops readings older than the window. Readings less than a second
    /// after the previous one (the panel refreshing as it opens) replace it instead of adding a point.
    public mutating func append(_ sensors: Sensors, at date: Date = Date()) {
        if let last = samples.last, date.timeIntervalSince(last.date) < 1, date >= last.date {
            samples[samples.count - 1] = Sample(date: date, sensors: sensors)
        } else {
            samples.append(Sample(date: date, sensors: sensors))
            samples.sort { $0.date < $1.date }
        }
        let cutoff = date.addingTimeInterval(-window)
        samples.removeAll { $0.date < cutoff }
    }

    public var isEmpty: Bool { samples.isEmpty }

    /// Lowest and highest value of `value` over the window (nil when empty).
    public func range(_ value: (Sensors) -> Int) -> ClosedRange<Int>? {
        let values = samples.map { value($0.sensors) }
        guard let lo = values.min(), let hi = values.max() else { return nil }
        return lo...hi
    }
}
