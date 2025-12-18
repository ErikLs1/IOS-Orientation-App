//
//  ActivitiesView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit

enum SyncState: String, Hashable {
    case notSynced
    case syncing
    case synced
    case failed
}

// MARK: - Model + Mock data (UI-only)  ✅ keep for now, move later to Persistence/Domain
struct ActivitySession: Identifiable, Hashable {
    let id: UUID
    var name: String
    let recordedAt: Date
    let distanceMeters: Double
    let duration: TimeInterval
    
    let track: [CLLocationCoordinate2D]          // LOC points
    let checkpoints: [CLLocationCoordinate2D]    // CP markers
    let waypoint: CLLocationCoordinate2D?        // WP marker (optional)
    
    var syncState: SyncState = .notSynced
    
    static func == (lhs: ActivitySession, rhs: ActivitySession) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum MockActivities {
    static let sessions: [ActivitySession] = {
        let now = Date()
        
        let track1: [CLLocationCoordinate2D] = [
            .init(latitude: 59.4378, longitude: 24.7535),
            .init(latitude: 59.4382, longitude: 24.7552),
            .init(latitude: 59.4389, longitude: 24.7571),
            .init(latitude: 59.4396, longitude: 24.7592),
            .init(latitude: 59.4403, longitude: 24.7610),
        ]
        
        let track2: [CLLocationCoordinate2D] = [
            .init(latitude: 59.4249, longitude: 24.6990),
            .init(latitude: 59.4255, longitude: 24.7014),
            .init(latitude: 59.4262, longitude: 24.7040),
            .init(latitude: 59.4270, longitude: 24.7067),
        ]
        
        return [
            ActivitySession(
                id: UUID(),
                name: "Evening Run",
                recordedAt: now.addingTimeInterval(-3600 * 24 * 2),
                distanceMeters: 5200,
                duration: 31 * 60,
                track: track1,
                checkpoints: [track1[2]],
                waypoint: track1.last
            ),
            ActivitySession(
                id: UUID(),
                name: "Forest Walk",
                recordedAt: now.addingTimeInterval(-3600 * 24 * 7),
                distanceMeters: 3100,
                duration: 45 * 60,
                track: track2,
                checkpoints: [track2[1], track2[3]],
                waypoint: nil
            )
        ]
    }()
}

// MARK: - Activities screen

struct ActivitiesView: View {
    @State private var sessions: [ActivitySession] = MockActivities.sessions
    
    @State private var selectedSession: ActivitySession?
    
    // Edit
    @State private var editModel: EditActivitySheet.Model?
    
    // Delete
    @State private var deleteCandidate: ActivitySession?
    
    // Share GPX
    @State private var shareModel: ShareActivitySheet.Model?
    
    var body: some View {
        List {
            ForEach(sessions) { session in
                HStack(spacing: 12) {

                    ActivityRow(session: session)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)

                    ActivityRowMenu(
                        syncState: session.syncState,
                        onEdit: { beginEdit(session) },
                        onSync: { sync(session) },
                        onDelete: { deleteCandidate = session },
                        onExport: { exportGpx(session) }
                    )

                    Button {
                        selectedSession = session
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(width: 32, height: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Activities")
        
        .navigationDestination(item: $selectedSession) { session in
            ActivityHistoryMapView(session: session)
        }
        
        .editActivitySheet(model: $editModel) { sessionId, newName in
            renameSession(sessionId: sessionId, newName: newName)
        }
        
        .deleteActivityAlert(candidate: $deleteCandidate) { session in
            sessions.removeAll { $0.id == session.id }
        }
        
        .sharedActivitySheet(model: $shareModel)
    }
    
    // MARK: - Actions
    
    private func beginEdit(_ session: ActivitySession) {
        editModel = .init(sessionId: session.id, initialName: session.name)
    }
    
    private func sync(_ session: ActivitySession) {
        // TODO: implement later
        print("Sync session \(session.id)")
    }
    
    private func renameSession(sessionId: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        if let idx = sessions.firstIndex(where: { $0.id == sessionId }) {
            sessions[idx].name = cleaned
        }
    }
    
    private func exportGpx(_ session: ActivitySession) {
        let url = GPXExporter.writeTempGpx(for: session)
        shareModel = .init(url: url)
    }
}

// MARK: - Minimal GPX exporter (still UI-focused)
// TODO: REFACTOR LATER TO SEPARET SERVICE
enum GPXExporter {
    static func writeTempGpx(for session: ActivitySession) -> URL {
        let xml = makeGpx(session)
        let safeName = session.name.replacingOccurrences(of: "/", with: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(safeName).gpx")
        
        try? xml.data(using: .utf8)?.write(to: url, options: .atomic)
        return url
    }
    
    private static func makeGpx(_ session: ActivitySession) -> String {
        let iso = ISO8601DateFormatter()
        let start = session.recordedAt
        
        func trkpt(_ c: CLLocationCoordinate2D, _ t: Date) -> String {
            #"<trkpt lat="\#(c.latitude)" lon="\#(c.longitude)"><time>\#(iso.string(from: t))</time></trkpt>"#
        }
        
        func wpt(_ c: CLLocationCoordinate2D, name: String, _ t: Date) -> String {
            #"<wpt lat="\#(c.latitude)" lon="\#(c.longitude)"><name>\#(name)</name><time>\#(iso.string(from: t))</time></wpt>"#
        }
        
        let trk = session.track.enumerated().map { idx, c in
            trkpt(c, start.addingTimeInterval(TimeInterval(idx * 5)))
        }.joined(separator: "\n")
        
        let cps = session.checkpoints.enumerated().map { idx, c in
            wpt(c, name: "CP \(idx + 1)", start.addingTimeInterval(TimeInterval(idx * 30)))
        }.joined(separator: "\n")
        
        let wp = session.waypoint.map { wpt($0, name: "WP", start.addingTimeInterval(10)) } ?? ""
        
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="OrientationApp" xmlns="http://www.topografix.com/GPX/1/1">
        \(cps)
        \(wp)
        <trk><name>\(session.name)</name><trkseg>
        \(trk)
        </trkseg></trk>
        </gpx>
        """
    }
}

#Preview {
    NavigationStack { ActivitiesView() }
}
