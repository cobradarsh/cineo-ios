import Foundation

// Shared between the app and the widget extension (compiled into both).
enum CineoShared {
    static let appGroup = "group.com.cobradarsh.cineo"
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
    }
    static var fileURL: URL? { containerURL?.appendingPathComponent("widget.json") }
}

/// Small payload the app writes and the widget reads.
struct WidgetData: Codable {
    var chargePct: Int = 72
    var rangeKm: Int = 360
    var plugged: Bool = false
    var charging: Bool = false
    var updatedAt: Date = Date()
    var basis: String = "Real-world"

    static func read() -> WidgetData {
        guard let url = CineoShared.fileURL,
              let d = try? Data(contentsOf: url),
              let w = try? JSONDecoder.cineoISO.decode(WidgetData.self, from: d) else {
            return WidgetData()
        }
        return w
    }

    func write() {
        guard let url = CineoShared.fileURL,
              let d = try? JSONEncoder.cineoISO.encode(self) else { return }
        try? d.write(to: url, options: .atomic)
    }
}

extension JSONDecoder {
    static var cineoISO: JSONDecoder { let x = JSONDecoder(); x.dateDecodingStrategy = .iso8601; return x }
}
extension JSONEncoder {
    static var cineoISO: JSONEncoder { let x = JSONEncoder(); x.dateEncodingStrategy = .iso8601; return x }
}
