//
//  GPXExportManager.swift
//  OrientationApp
//
//  Created by Erik Lihhats on 24.12.2025.
//

import Foundation
import CoreLocation

final class GPXExportManager {

    private let fileManager: FileManager
    private let dateFormatter: ISO8601DateFormatter

    init(
        fileManager: FileManager = .default,
        dateFormatter: ISO8601DateFormatter = ISO8601DateFormatter()
    ) {
        self.fileManager = fileManager
        self.dateFormatter = dateFormatter
    }

    func writeTempGpx(for session: ActivitySession) throws -> URL {
        let xml = makeGpx(for: session)

        guard let data = xml.data(using: .utf8) else {
            throw NSError(
                domain: "GPXExportManager",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to encode"]
            )
        }

        let fileName = "OrientationApp-\(session.id.uuidString.prefix(8)).gpx"
        let url = fileManager.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            print("Export Failed")
            throw error
        }
    }

    private func makeGpx(for session: ActivitySession) -> String {
        let start = session.recordedAt

        func trkpt(_ c: CLLocationCoordinate2D, _ t: Date) -> String {
            #"<trkpt lat="\#(c.latitude)" lon="\#(c.longitude)"><time>\#(dateFormatter.string(from: t))</time></trkpt>"#
        }

        func wpt(_ c: CLLocationCoordinate2D, name: String, _ t: Date) -> String {
            #"<wpt lat="\#(c.latitude)" lon="\#(c.longitude)"><name>\#(name)</name><time>\#(dateFormatter.string(from: t))</time></wpt>"#
        }

        // NOTE: We don't currently store timestamps per point in `ActivitySession`.
        // For now we approximate point times to keep GPX valid.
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
