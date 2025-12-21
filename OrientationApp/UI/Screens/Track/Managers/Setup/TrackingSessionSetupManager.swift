//
//  TrackingSessionSetupManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

import SwiftData
import Foundation
import Combine

final class TrackingSessionSetupManager: ObservableObject {
    // UI STATE
    @Published var sessionName: String = ""
    @Published private(set) var sessionTypes: [GpsSessionType] = []
    @Published var selectedSessionTypeId: UUID? = nil
    
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String? = nil
    
    var selectedType: GpsSessionType? {
        guard let id = selectedSessionTypeId else { return nil }
        return sessionTypes.first(where: { $0.id == id })
    }
    
    
    var selectedIcon: String {
        let name = (selectedType?.name ?? "").lowercased()
        if name.contains("orienteer") { return "map" }
        if name.contains("bicycle") || name.contains("bike") { return "bicycle" }
        if name.contains("walk") { return "figure.walk" }
        if name.contains("hike") { return "figure.hiking" }
        return "figure.run"
    }
    
    var selectedDetails: String {
        selectedType?.details ?? ""
    }

    var cleanedSessionName: String {
        sessionName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canStart: Bool {
        !cleanedSessionName.isEmpty && selectedSessionTypeId != nil
    }
    
    func loadSessionTypes(using context: ModelContext) {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        
        do {
            let sessionTypeRepository = GpsSessionTypeRepository(context: context)
            sessionTypes = try sessionTypeRepository.getAllSessionTypes()
        } catch {
            errorMessage = "Failed to load session types."
        }
        
        isLoading = false
    }
    
    func selectSessionType(_ sessionType: GpsSessionType) {
        selectedSessionTypeId = sessionType.id
    }
}
