// LiveActivityAttributes.swift
// ActivityKit attribute set bridged from JS `startActivity(snapshot)`.

import ActivityKit
import Foundation

public struct TravelGateActivityAttributes: ActivityAttributes {
    public typealias ContentState = State

    public struct State: Codable, Hashable {
        public var snapshot: FlightSnapshot

        public init(snapshot: FlightSnapshot) {
            self.snapshot = snapshot
        }
    }

    public let flightNumber: String
    public let origin: String
    public let destination: String

    public init(flightNumber: String, origin: String, destination: String) {
        self.flightNumber = flightNumber
        self.origin = origin
        self.destination = destination
    }
}
