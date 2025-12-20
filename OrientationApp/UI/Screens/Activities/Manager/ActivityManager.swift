//
//  ActivityManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import Foundation
import CoreLocation
import MapKit
import Combine
import OSLog

final class ActivityManager: ObservableObject {
    @Published private(set) var sessions: [ActivitySession] = [] {
        didSet {
            AppLog.activity.debug("sessions updated -> count=\(self.sessions.count)")
        }
    }
    
    @Published var lastErrorMessage: String?

    // MARK: - Init

    init(loadMock: Bool = true) {
        AppLog.activity.info("ActivityManager init (loadMock=\(loadMock))")
        // TODO: LATER SOME LOADING ANIMATION
        if loadMock {
            loadMockSessions()
        }
    }
    
    // MARK: - Loading

    func loadSessions() {
        AppLog.activity.info("loadSessions() called")
        // LATER - LOAD FROM DB
    }

    func loadMockSessions() {
        // LATER DELET
        AppLog.activity.info("loadMockSessions() called")
        sessions = MockActivities.sessions
    }
    
    // ACTIONS
    func renameSession(id: UUID, newName: String) {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            AppLog.activity.info("renameSession ignored -> empty")
            return
        }

        guard let idx = sessions.firstIndex(where: { $0.id == id }) else { return }
        sessions[idx].name = cleaned

        AppLog.activity.info("renameSession id=\(id.uuidString) -> \(cleaned)")
    }
    
    func deleteSession(id: UUID) {
        AppLog.activity.info("deleteSession id=\(id.uuidString)")
        sessions.removeAll { $0.id == id }
    }
    
    func exportGpx(id: UUID) -> URL? {
        guard let session = sessions.first(where: { $0.id == id }) else { return nil }
        AppLog.activity.info("exportGpx id=\(id.uuidString) name=\(session.name)")

        // For now reuse your GPXExporter (global enum).
        return GPXExporter.writeTempGpx(for: session)
    }
    
    func syncSession(id: UUID) async{
        guard let idx = sessions.firstIndex(where: { $0.id == id }) else { return }

        if sessions[idx].syncState == .syncing {
            AppLog.activity.info("syncSession ignored -> already syncing id=\(id.uuidString)")
            return
        }

        AppLog.activity.info("syncSession start id=\(id.uuidString)")
        sessions[idx].syncState = .syncing

        // Stub: fake network delay
        try? await Task.sleep(nanoseconds: 800_000_000)

        // Stub result
        sessions[idx].syncState = .synced
        AppLog.activity.info("syncSession success id=\(id.uuidString)")
    }
}
