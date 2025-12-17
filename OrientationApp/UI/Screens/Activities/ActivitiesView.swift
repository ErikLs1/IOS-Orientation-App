//
//  ActivitiesView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 07.12.2025.
//

import SwiftUI
import MapKit

// MARK: - Model + Mock data (UI-only)
// TODO: REFACTOR LATER
struct ActivitySession: Identifiable, Hashable {
    let id: UUID
    var name: String
    let recordedAt: Date
    let distanceMeters: Double
    let duration: TimeInterval

    let track: [CLLocationCoordinate2D]          // LOC points
    let checkpoints: [CLLocationCoordinate2D]    // CP markers
    let waypoint: CLLocationCoordinate2D?        // WP marker (optional)

    // Hash/navigation by id only (keeps it simple)
    static func == (lhs: ActivitySession, rhs: ActivitySession) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum MockActivities {
    static let sessions: [ActivitySession] = {
        let now = Date()
        // Tallinn-ish coordinates (just mock UI data)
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

    // Edit
    @State private var editingSession: ActivitySession?
    @State private var editedName: String = ""

    // Delete
    @State private var deleteCandidate: ActivitySession?

    // Share GPX
    struct SharePayload: Identifiable { let id = UUID(); let url: URL }
    @State private var sharePayload: SharePayload?

    var body: some View {
        List {
            ForEach(sessions) { session in
                NavigationLink {
                    ActivityHistoryMapView(session: session)
                } label: {
                    ActivityRow(
                        session: session,
                        onEdit: { beginEdit(session) },
                        onDelete: { deleteCandidate = session },
                        onExport: { exportGpx(session) }
                    )
                }
            }
        }
        .navigationTitle("Activities")
        .sheet(item: $editingSession) { _ in
            EditNameSheet(
                name: $editedName,
                onCancel: { editingSession = nil },
                onSave: applyEdit
            )
            .presentationDetents([.medium])
        }
        .alert("Delete activity?", isPresented: Binding(
            get: { deleteCandidate != nil },
            set: { if !$0 { deleteCandidate = nil } }
        )) {
            Button("Delete", role: .destructive) { confirmDelete() }
            Button("Cancel", role: .cancel) { deleteCandidate = nil }
        } message: {
            Text(deleteCandidate?.name ?? "")
        }
        .sheet(item: $sharePayload) { payload in
            ShareSheet(items: [payload.url])
        }
    }

    // MARK: - Actions (UI-only)

    private func beginEdit(_ session: ActivitySession) {
        editedName = session.name
        editingSession = session
    }

    private func applyEdit() {
        guard let session = editingSession else { return }
        if let idx = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[idx].name = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        editingSession = nil
    }

    private func confirmDelete() {
        guard let s = deleteCandidate else { return }
        sessions.removeAll { $0.id == s.id }
        deleteCandidate = nil
    }

    private func exportGpx(_ session: ActivitySession) {
        let url = GPXExporter.writeTempGpx(for: session)
        sharePayload = .init(url: url)
    }
}

// MARK: - Row UI

private struct ActivityRow: View {
    let session: ActivitySession
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onExport: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.name)
                    .font(.headline)

                Text(session.recordedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("\(formatMeters(session.distanceMeters)) • \(formatDuration(session.duration))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Menu {
                Button("Edit", systemImage: "pencil", action: onEdit)
                Button("Export GPX", systemImage: "square.and.arrow.up", action: onExport)
                Divider()
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
    }

    private func formatMeters(_ m: Double) -> String {
        if m >= 1000 { return String(format: "%.2f km", m / 1000.0) }
        return "\(Int(m)) m"
    }

    private func formatDuration(_ t: TimeInterval) -> String {
        let s = Int(t)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }
}

// MARK: - Edit sheet

private struct EditNameSheet: View {
    @Binding var name: String
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Activity name") {
                    TextField("Name", text: $name)
                }
            }
            .navigationTitle("Edit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: onSave)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Share sheet

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Minimal GPX exporter (still UI-focused)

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
            """
            <trkpt lat="\(c.latitude)" lon="\(c.longitude)"><time>\(iso.string(from: t))</time></trkpt>
            """
        }

        func wpt(_ c: CLLocationCoordinate2D, name: String, _ t: Date) -> String {
            """
            <wpt lat="\(c.latitude)" lon="\(c.longitude)"><name>\(name)</name><time>\(iso.string(from: t))</time></wpt>
            """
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

struct ActivityHistoryMapView: View {
    let session: ActivitySession
    @State private var position: MapCameraPosition

    init(session: ActivitySession) {
        self.session = session
        _position = State(initialValue: .region(Self.region(for: session.track)))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position) {
                // Trail
                if session.track.count > 1 {
                    MapPolyline(coordinates: session.track)
                        .stroke(Theme.orange, lineWidth: 4)
                }

                // Start / Finish
                if let start = session.track.first {
                    Marker("Start", systemImage: "play.fill", coordinate: start)
                }
                if let end = session.track.last {
                    Marker("Finish", systemImage: "stop.fill", coordinate: end)
                }

                // CPs
                ForEach(Array(session.checkpoints.enumerated()), id: \.offset) { idx, cp in
                    Marker("CP \(idx + 1)", systemImage: "flag.fill", coordinate: cp)
                }

                // WP
                if let wp = session.waypoint {
                    Marker("WP", systemImage: "mappin.circle.fill", coordinate: wp)
                }
            }
            .mapControls {
                MapCompass()
                MapScaleView()
                MapPitchToggle()
            }
            .mapStyle(.standard)

            // Small stats pill (UI-only)
            HStack(spacing: 12) {
                Text(session.name).font(.subheadline).bold()
                Text("•")
                Text("\(Int(session.distanceMeters)) m")
                Text("•")
                Text(formatDuration(session.duration))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(.bottom, 18)
        }
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
    }

    private static func region(for coords: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        guard let first = coords.first else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 59.4370, longitude: 24.7536),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }
        var minLat = first.latitude, maxLat = first.latitude
        var minLon = first.longitude, maxLon = first.longitude

        for c in coords {
            minLat = min(minLat, c.latitude); maxLat = max(maxLat, c.latitude)
            minLon = min(minLon, c.longitude); maxLon = max(maxLon, c.longitude)
        }

        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let span = MKCoordinateSpan(
            latitudeDelta: max(0.003, (maxLat - minLat) * 1.6),
            longitudeDelta: max(0.003, (maxLon - minLon) * 1.6)
        )
        return MKCoordinateRegion(center: center, span: span)
    }

    private func formatDuration(_ t: TimeInterval) -> String {
        let s = Int(t)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec) : String(format: "%d:%02d", m, sec)
    }
}

#Preview {
    ActivitiesView()
}
