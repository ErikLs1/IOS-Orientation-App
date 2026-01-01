//
//  ActivitiesView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit
import OSLog
import SwiftData

enum SyncState: String, Hashable {
    case notSynced
    case syncing
    case synced
    case failed
    
    var title: LocalizedStringKey {
        switch self {
        case .notSynced: return L10n.Activities.SyncState.notSynced
        case .syncing: return L10n.Activities.SyncState.syncing
        case .synced: return L10n.Activities.SyncState.synced
        case .failed: return L10n.Activities.SyncState.failed
        }
    }

    var systemImage: String {
        switch self {
        case .notSynced: return Icons.Activities.SyncState.notSynced
        case .syncing: return Icons.Activities.SyncState.syncing
        case .synced: return Icons.Activities.SyncState.synced
        case .failed: return Icons.Activities.SyncState.failed
        }
    }

    var tint: Color {
        switch self {
        case .synced: return .green
        case .notSynced: return .yellow
        case .syncing: return .blue
        case .failed: return .red
        }
    }

    var textColor: Color {
        switch self {
        case .notSynced: return .black
        default: return .white
        }
    }
    
}

struct ActivitySession: Identifiable, Hashable {
    let id: UUID
    var name: String
    let recordedAt: Date
    let distanceMeters: Double
    let duration: TimeInterval
    
    let track: [CLLocationCoordinate2D]
    let checkpoints: [CLLocationCoordinate2D]
    let waypoint: CLLocationCoordinate2D?    
    
    var syncState: SyncState = .notSynced
    
    static func == (lhs: ActivitySession, rhs: ActivitySession) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct ActivitiesView: View {
    @Environment(\.modelContext) private var modelContext
    
    @StateObject private var activityManager = ActivityManager()
    @State private var selectedSession: ActivitySession?
    @State private var editModel: EditActivitySheet.Model?
    @State private var deleteCandidate: ActivitySession?
    @State private var shareModel: ShareActivitySheet.Model?
    
    var body: some View {
        List {
            ForEach(activityManager.sessions) { session in
                HStack(spacing: 12) {
                    
                    ActivityRow(session: session)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                    
                    ActivityRowMenu(
                        syncState: session.syncState,
                        onEdit: { beginEdit(session) },
                        onSync: {
                            Task { await activityManager.syncSession(id: session.id) }
                        },
                        onDelete: { deleteCandidate = session },
                        onExport: { exportGpx(session) }
                    )
                    
                    Button {
                        selectedSession = session
                    } label: {
                        Image(systemName: Icons.Navigation.chevronRight)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(width: 32, height: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle(L10n.Activities.title)
        
        .navigationDestination(item: $selectedSession) { session in
            ActivityHistoryMapView(session: session)
        }
        
        .editActivitySheet(model: $editModel) { sessionId, newName in
            activityManager.renameSession(id: sessionId, newName: newName)
        }

        .deleteActivityAlert(candidate: $deleteCandidate) { session in
            activityManager.deleteSession(id: session.id)
        }
        
        .sharedActivitySheet(model: $shareModel)
        
        .task {

            activityManager.loadSessions(using: modelContext)
        }
    }
    
    // MARK: - Actions
    private func beginEdit(_ session: ActivitySession) {
        editModel = .init(sessionId: session.id, initialName: session.name)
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
