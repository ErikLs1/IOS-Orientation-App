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
    
    private func beginEdit(_ session: ActivitySession) {
        editModel = .init(sessionId: session.id, initialName: session.name)
    }
    
    private func exportGpx(_ session: ActivitySession) {
        guard let url = activityManager.exportGpx(id: session.id) else {
            return
        }
        shareModel = .init(url: url)
    }
}

#Preview {
    NavigationStack { ActivitiesView() }
}
