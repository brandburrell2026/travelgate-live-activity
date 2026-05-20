import ActivityKit
import ExpoModulesCore
import Foundation

private let oneHourMs: Double = 60 * 60_000
private let sixHoursMs: Double = 6 * oneHourMs

public class TravelGateLiveActivityModule: Module {
    private static var currentActivity: Any?

    public func definition() -> ModuleDefinition {
        Name("TravelGateLiveActivity")

        AsyncFunction("isSupported") { () -> Bool in
            guard #available(iOS 16.2, *) else { return false }
            return ActivityAuthorizationInfo().areActivitiesEnabled
        }

        AsyncFunction("startActivity") { (raw: [String: Any]) -> String? in
            guard #available(iOS 16.2, *) else { return nil }
            guard let snapshot = Self.decodeSnapshot(raw) else { return nil }
            SnapshotStore.write(snapshot)
            return await Self.start(snapshot: snapshot)
        }

        AsyncFunction("updateActivity") { (raw: [String: Any]) async in
            guard #available(iOS 16.2, *) else { return }
            guard let snapshot = Self.decodeSnapshot(raw) else { return }
            SnapshotStore.write(snapshot)
            await Self.update(snapshot: snapshot)
        }

        AsyncFunction("endActivity") { () async in
            guard #available(iOS 16.2, *) else { return }
            await Self.endAll()
        }

        AsyncFunction("syncWidget") { (raw: [String: Any]) in
            guard let snapshot = Self.decodeSnapshot(raw) else { return }
            SnapshotStore.write(snapshot)
        }

        AsyncFunction("getPushToken") { () -> String? in
            guard #available(iOS 16.2, *) else { return nil }
            return Self.pushTokenHex()
        }
    }

    // MARK: - Snapshot helpers

    static func decodeSnapshot(_ raw: [String: Any]) -> FlightSnapshot? {
        guard JSONSerialization.isValidJSONObject(raw),
              let data = try? JSONSerialization.data(withJSONObject: raw) else {
            return nil
        }
        return try? JSONDecoder().decode(FlightSnapshot.self, from: data)
    }

    /// Mirrors `shouldTrackTrip` / pre-departure window in `flightSnapshot.ts`.
    static func snapshotIsExpired(_ snapshot: FlightSnapshot, nowMs: Double = Date().timeIntervalSince1970 * 1000) -> Bool {
        if snapshot.status == .cancelled {
            return nowMs - snapshot.updatedAt > 30 * 60_000
        }

        if let actual = snapshot.actualDeparture {
            return nowMs - actual >= oneHourMs
        }

        if snapshot.status == .departed {
            let dep = snapshot.actualDeparture ?? snapshot.estimatedDeparture
            return nowMs - dep >= oneHourMs
        }

        if snapshot.status == .landed {
            return true
        }

        return nowMs >= snapshot.scheduledDeparture + sixHoursMs
    }

    @available(iOS 16.2, *)
    static func staleDate(for snapshot: FlightSnapshot) -> Date? {
        if snapshotIsExpired(snapshot) { return Date() }
        let horizon = max(snapshot.leaveDate, snapshot.boardingEndsDate)
        return horizon.addingTimeInterval(6 * 60 * 60)
    }

    // MARK: - ActivityKit

    @available(iOS 16.2, *)
    private static func typedActivity() -> Activity<TravelGateActivityAttributes>? {
        currentActivity as? Activity<TravelGateActivityAttributes>
    }

    @available(iOS 16.2, *)
    private static func start(snapshot: FlightSnapshot) async -> String? {
        await endAll()

        let attributes = TravelGateActivityAttributes(
            flightNumber: snapshot.flightNumber,
            origin: snapshot.origin,
            destination: snapshot.destination
        )
        let state = TravelGateActivityAttributes.State(snapshot: snapshot)
        let content = ActivityContent(state: state, staleDate: staleDate(for: snapshot))

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: .token
            )
            currentActivity = activity
            return activity.id
        } catch {
            do {
                let activity = try Activity.request(
                    attributes: attributes,
                    content: content,
                    pushType: nil
                )
                currentActivity = activity
                return activity.id
            } catch {
                return nil
            }
        }
    }

    @available(iOS 16.2, *)
    private static func update(snapshot: FlightSnapshot) async {
        guard let activity = typedActivity() else {
            _ = await start(snapshot: snapshot)
            return
        }
        let state = TravelGateActivityAttributes.State(snapshot: snapshot)
        let content = ActivityContent(state: state, staleDate: staleDate(for: snapshot))
        await activity.update(content)
    }

    @available(iOS 16.2, *)
    private static func endAll() async {
        for activity in Activity<TravelGateActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        currentActivity = nil
    }

    @available(iOS 16.2, *)
    private static func pushTokenHex() -> String? {
        guard let activity = typedActivity(),
              let token = activity.pushToken else {
            return nil
        }
        return token.map { String(format: "%02x", $0) }.joined()
    }
}
