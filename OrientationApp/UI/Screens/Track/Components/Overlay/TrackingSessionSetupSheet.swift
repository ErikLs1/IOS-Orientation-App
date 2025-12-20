//
//  TrackingSessionSetupSheet.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 20.12.2025.
//

import SwiftUI
import SwiftData

// TODO: REFACTOR LATE, CACHE ANSWER TO DECRREASE REQUEST NUMEBR
enum ActivityType: String, CaseIterable, Identifiable {
    case orienteering
    case running
    case walking
    case cycling
    case hiking
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .orienteering: return "Orienteering"
        case .running:      return "Running"
        case .walking:      return "Walking"
        case .cycling:      return "Cycling"
        case .hiking:       return "Hiking"
        }
    }
    
    var icon: String {
        switch self {
        case .orienteering: return "map"
        case .running:      return "figure.run"
        case .walking:      return "figure.walk"
        case .cycling:      return "bicycle"
        case .hiking:       return "figure.hiking"
        }
    }
}


struct SessionSetupSheet: View {
    
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm = TrackingSessionSetupManager()
    
    let onCancel: () -> Void
    let onStart: (_ name: String, _ sessionTypeId: UUID) -> Void
    
    @FocusState private var nameFocused: Bool
    
    var body: some View {
        VStack(spacing: 14) {
            Capsule()
                .fill(.secondary.opacity(0.35))
                .frame(width: 44, height: 5)
                .padding(.top, 8)
            
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("New Session")
                        .font(.title3.weight(.semibold))
                    Text("Name it and choose an activity.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            
            // Session name
            HStack(spacing: 12) {
                Image(systemName: "pencil.line")
                    .foregroundStyle(.secondary)
                    .frame(width: 22)
                
                TextField("Session name", text: $vm.sessionName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($nameFocused)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(inputCard)
            
            // Activity dropdown
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: vm.selectedIcon)
                        .foregroundStyle(.secondary)
                        .frame(width: 22)
                    
                    Menu {
                        if vm.isLoading {
                            Button("Loading…") { }.disabled(true)
                        } else if vm.sessionTypes.isEmpty {
                            Button("No session types found") { }.disabled(true)
                        } else {
                            ForEach(vm.sessionTypes) { type in
                                Button {
                                    withAnimation(.snappy) { vm.selectSessionType(type) }
                                } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack {
                                            Text(type.name)
                                            Spacer()
                                            if type.id == vm.selectedSessionTypeId {
                                                Image(systemName: "checkmark")
                                            }
                                        }
                                        Text(type.details!)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(vm.selectedType?.name ?? "Select activity")
                                .foregroundStyle(vm.selectedType == nil ? .secondary : .primary)
                            Spacer()
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(inputCard)
                
                if let err = vm.errorMessage {
                    Text(err)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 14)
                } else if !vm.selectedDetails.isEmpty {
                    Text(vm.selectedDetails)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 14)
                }
            }
            
            
            // Actions
            HStack(spacing: 12) {
                Button("Cancel", action: onCancel)
                    .buttonStyle(.bordered)
                
                Button {
                    guard let id = vm.selectedSessionTypeId else { return }
                    onStart(vm.cleanedSessionName, id)
                } label: {
                    Label("Start", systemImage: "play.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(!vm.canStart)
            }
            .padding(.top, 4)
            
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { nameFocused = true }
            vm.loadSessionTypes(using: modelContext)
        }
        .presentationDetents([.height(380)])
        .presentationDragIndicator(.visible)
    }
    
    private var inputCard: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(.thinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            )
    }
}

