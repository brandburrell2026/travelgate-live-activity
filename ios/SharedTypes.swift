// SharedTypes.swift
// TravelGate Live Activity native module
//
// Mirrors the JS LiveActivitySnapshot type defined in
// `types/liveActivity.ts`. Keep in sync with `targets/widget/SharedTypes.swift`.

import Foundation
import SwiftUI

public let kAppGroupID = "group.com.travelgate.shared"
public let kSnapshotKey = "travelgate.snapshot.v1"

public enum FlightStatus: String, Codable, CaseIterable {
    case onTime = "on_time"
    case delayed
    case boarding
    case departed
    case landed
    case cancelled

    public var label: String {
        switch self {
        case .onTime: return "On time"
        case .delayed: return "Delayed"
        case .boarding: return "Boarding"
        case .departed: return "Departed"
        case .landed: return "Landed"
        case .cancelled: return "Cancelled"
        }
    }

    public var color: Color {
        switch self {
        case .onTime: return Theme.good
        case .delayed: return Theme.warn
        case .boarding: return Theme.primary
        case .departed: return Theme.primary
        case .landed: return Theme.textMuted
        case .cancelled: return Theme.danger
        }
    }
}

public enum RiskLevel: String, Codable {
    case low, moderate, elevated, critical
}

public struct FlightSnapshot: Codable, Hashable {
    public let flightNumber: String
    public let airline: String
    public let origin: String
    public let destination: String
    public let scheduledDeparture: Double
    public let estimatedDeparture: Double
    public let actualDeparture: Double?
    public let delayMinutes: Int
    public let status: FlightStatus
    public let gate: String?
    public let terminal: String?
    public let leaveAt: Double
    public let boardingAt: Double
    public let boardingEndsAt: Double
    public let walkMinutes: Int
    public let groundMinutes: Int
    public let riskLevel: RiskLevel
    public let message: String
    public let updatedAt: Double

    public var scheduledDate: Date { Date(timeIntervalSince1970: scheduledDeparture / 1000.0) }
    public var estimatedDate: Date { Date(timeIntervalSince1970: estimatedDeparture / 1000.0) }
    public var actualDepartureDate: Date? {
        guard let actualDeparture else { return nil }
        return Date(timeIntervalSince1970: actualDeparture / 1000.0)
    }
    public var leaveDate: Date { Date(timeIntervalSince1970: leaveAt / 1000.0) }
    public var boardingDate: Date { Date(timeIntervalSince1970: boardingAt / 1000.0) }
    public var boardingEndsDate: Date { Date(timeIntervalSince1970: boardingEndsAt / 1000.0) }
    public var updatedDate: Date { Date(timeIntervalSince1970: updatedAt / 1000.0) }
}

public enum SnapshotStore {
    public static var defaults: UserDefaults? {
        UserDefaults(suiteName: kAppGroupID)
    }

    public static func read() -> FlightSnapshot? {
        guard let data = defaults?.data(forKey: kSnapshotKey) else { return nil }
        return try? JSONDecoder().decode(FlightSnapshot.self, from: data)
    }

    public static func write(_ snapshot: FlightSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults?.set(data, forKey: kSnapshotKey)
    }

    public static func clear() {
        defaults?.removeObject(forKey: kSnapshotKey)
    }
}
