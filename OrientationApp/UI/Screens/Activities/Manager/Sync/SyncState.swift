//
//  SyncState.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 03.01.2026.
//

import SwiftUI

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
