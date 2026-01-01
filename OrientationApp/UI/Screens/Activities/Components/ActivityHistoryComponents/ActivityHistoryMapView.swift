//
//  ActivityHistoryMapView.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 18.12.2025.
//

import SwiftUI
import MapKit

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
                if session.track.count > 1 {
                    MapPolyline(coordinates: session.track)
                        .stroke(.orange, lineWidth: 4)
                }

                if let start = session.track.first {
                    Marker(
                        L10n.Activities.History.start,
                        systemImage: Icons.Activities.Map.start,
                        coordinate: start
                    )
                }
                if let end = session.track.last {
                    Marker(
                        L10n.Activities.History.finish,
                        systemImage: Icons.Activities.Map.finish,
                        coordinate: end
                    )
                }

                ForEach(Array(session.checkpoints.enumerated()), id: \.offset) { idx, cp in
                    Marker(
                        L10n.Activities.History.checkpoint(idx + 1),
                        systemImage: Icons.Activities.Map.checkpoint,
                        coordinate: cp
                    )
                }

                if let wp = session.waypoint {
                    Marker(
                        L10n.Activities.History.waypoint,
                        systemImage: Icons.Activities.Map.waypoint,
                        coordinate: wp
                    )
                }
            }
            .mapStyle(.standard)

            ActivityStatsPill(
                title: session.name,
                distanceMeters: session.distanceMeters,
                duration: session.duration
            )
            .padding(.bottom, 18)
        }
        .navigationTitle(L10n.Activities.History.title)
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

        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max(0.003, (maxLat - minLat) * 1.6),
            longitudeDelta: max(0.003, (maxLon - minLon) * 1.6)
        )

        return MKCoordinateRegion(center: center, span: span)
    }
}
