import Foundation
import Combine
import WidgetKit

// MARK: - Fixed specification for the XEV 9e Cineluxe (your car)
struct CarSpec {
    let model: String
    let edition: String
    let registration: String
    let colorName: String

    let batteryKWh: Double        // nominal pack energy
    let realRangeKm: Double       // Mahindra "500+ km" real-world
    let midcRangeKm: Double       // MIDC certified figure
    let acChargerKW: Double       // on-board AC charger
    let dcPeakKW: Double          // DC fast-charge peak
    let dc2080Min: Int            // claimed 20-80% DC minutes

    let powerPS: Int
    let torqueNm: Int
    let zeroToHundredS: Double
    let driveType: String
    let wheel: String
    let tyreSize: String
    let seats: Int
    let airbags: Int
    let wheelbaseMm: Int
    let bootL: Int
    let frunkL: Int
    let turningCircleM: Double

    let exShowroom: Int           // ₹
    let baasPrice: Int            // ₹ (battery-as-a-service)
    let baasPerKm: Double         // ₹/km

    // Nominal efficiency implied by real-world range (Wh/km)
    var nominalWhPerKm: Double { batteryKWh * 1000 / realRangeKm }

    static let cineluxe = CarSpec(
        model: "XEV 9e",
        edition: "Cineluxe",
        registration: "KA05 NR 1440",
        colorName: "Satin White",
        batteryKWh: 79,
        realRangeKm: 500,
        midcRangeKm: 656,
        acChargerKW: 11.2,
        dcPeakKW: 175,
        dc2080Min: 20,
        powerPS: 282,
        torqueNm: 380,
        zeroToHundredS: 6.8,
        driveType: "RWD",
        wheel: "R19",
        tyreSize: "245/50 R19",
        seats: 5,
        airbags: 7,
        wheelbaseMm: 2775,
        bootL: 663,
        frunkL: 150,
        turningCircleM: 10.0,
        exShowroom: 2_935_000,
        baasPrice: 1_935_000,
        baasPerKm: 3.75
    )

    enum RangeBasis: String, Codable, CaseIterable { case real, midc
        var label: String { self == .real ? "Real-world" : "MIDC" }
    }
    func rangeKm(basis: RangeBasis) -> Double { basis == .real ? realRangeKm : midcRangeKm }
}

// MARK: - Editable preferences
struct Prefs: Codable {
    var homeTariff: Double = 8.0        // ₹/kWh
    var dcTariff: Double = 20.0         // ₹/kWh at a fast charger
    var petrolPrice: Double = 102.0     // ₹/L
    var petrolKmPerL: Double = 12.0     // comparison car
    var rangeBasis: CarSpec.RangeBasis = .real
    var placardFront: Int = 36          // psi
    var placardRear: Int = 38           // psi
    var chargeLimit: Int = 80           // daily charge ceiling
}

// MARK: - Live (last-known / tap-to-update) state
struct LiveState: Codable {
    var chargePct: Int = 72
    var odometerKm: Int = 4860
    var updatedAt: Date = Date()
    var plugged: Bool = false
    var charging: Bool = false
    var climateOn: Bool = false
    var targetTempC: Double = 22
    var locked: Bool = true
    var tyreFL: Double = 36
    var tyreFR: Double = 36
    var tyreRL: Double = 38
    var tyreRR: Double = 38
}

// MARK: - Records
struct Trip: Codable, Identifiable {
    var id = UUID()
    var date: Date = Date()
    var label: String = ""
    var distanceKm: Double
    var usedKWh: Double
    var note: String = ""
    var whPerKm: Double { distanceKm > 0 ? usedKWh * 1000 / distanceKm : 0 }
}

struct ServiceItem: Codable, Identifiable {
    var id = UUID()
    var title: String
    var dueDate: Date?
    var dueOdoKm: Int?
    var done: Bool = false
    var note: String = ""
}

struct VehicleDoc: Codable, Identifiable {
    enum Kind: String, Codable, CaseIterable {
        case rc = "RC", insurance = "Insurance", warranty = "Warranty",
             pollution = "PUC", licence = "Driving Licence", other = "Other"
        var glyph: String {
            switch self {
            case .rc: return "doc.text.fill"
            case .insurance: return "checkmark.shield.fill"
            case .warranty: return "seal.fill"
            case .pollution: return "leaf.fill"
            case .licence: return "person.text.rectangle.fill"
            case .other: return "folder.fill"
            }
        }
    }
    var id = UUID()
    var kind: Kind
    var number: String = ""
    var expiry: Date?
    var note: String = ""
}

// MARK: - Store (persisted to Documents)
final class VehicleStore: ObservableObject {
    @Published var prefs = Prefs() { didSet { save() } }
    @Published var live = LiveState() { didSet { save() } }
    @Published var trips: [Trip] = [] { didSet { save() } }
    @Published var services: [ServiceItem] = [] { didSet { save() } }
    @Published var docs: [VehicleDoc] = [] { didSet { save() } }

    let spec = CarSpec.cineluxe

    private struct Snapshot: Codable {
        var prefs: Prefs; var live: LiveState; var trips: [Trip]
        var services: [ServiceItem]; var docs: [VehicleDoc]
    }
    private var loading = false
    private static var url: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("cineo_state.json")
    }

    init() { load(); pushWidget() }

    /// Publish the small payload the widget reads, and ask WidgetKit to refresh.
    func pushWidget() {
        WidgetData(chargePct: live.chargePct,
                   rangeKm: Int(estRangeNowKm),
                   plugged: live.plugged,
                   charging: live.charging,
                   updatedAt: live.updatedAt,
                   basis: prefs.rangeBasis.label).write()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func load() {
        guard let data = try? Data(contentsOf: Self.url),
              let s = try? JSONDecoder.iso.decode(Snapshot.self, from: data) else {
            seedIfEmpty(); return
        }
        loading = true
        prefs = s.prefs; live = s.live; trips = s.trips; services = s.services; docs = s.docs
        loading = false
    }

    func save() {
        guard !loading else { return }
        let snap = Snapshot(prefs: prefs, live: live, trips: trips, services: services, docs: docs)
        if let data = try? JSONEncoder.iso.encode(snap) {
            try? data.write(to: Self.url, options: .atomic)
        }
        pushWidget()
    }

    private func seedIfEmpty() {
        if services.isEmpty {
            let cal = Calendar.current
            services = [
                ServiceItem(title: "First check-up",
                            dueDate: cal.date(byAdding: .month, value: 2, to: Date()),
                            dueOdoKm: 10_000),
                ServiceItem(title: "Tyre rotation",
                            dueDate: cal.date(byAdding: .month, value: 4, to: Date()),
                            dueOdoKm: 10_000),
                ServiceItem(title: "Cabin / HEPA filter",
                            dueDate: cal.date(byAdding: .month, value: 6, to: Date()),
                            dueOdoKm: 20_000)
            ]
        }
        if docs.isEmpty {
            docs = [
                VehicleDoc(kind: .insurance, number: "", expiry: nil),
                VehicleDoc(kind: .rc, number: spec.registration),
                VehicleDoc(kind: .warranty, number: "")
            ]
        }
        save()
    }

    // MARK: Derived
    var basisRange: Double { spec.rangeKm(basis: prefs.rangeBasis) }
    var estRangeNowKm: Double { basisRange * Double(live.chargePct) / 100 }
    var energyNowKWh: Double { spec.batteryKWh * Double(live.chargePct) / 100 }

    func rangeKm(forCharge pct: Int) -> Double { basisRange * Double(pct) / 100 }

    /// AC hours to go from one % to another at the on-board charger.
    func acHours(from: Int, to: Int) -> Double {
        let kWh = spec.batteryKWh * Double(max(0, to - from)) / 100
        return kWh / spec.acChargerKW
    }
    /// Rough DC minutes with a simple taper above 60%.
    func dcMinutes(from: Int, to: Int) -> Double {
        guard to > from else { return 0 }
        var minutes = 0.0
        for p in from..<to {
            let kWhPer1 = spec.batteryKWh / 100
            let rate = p < 60 ? spec.dcPeakKW : spec.dcPeakKW * (1 - Double(p - 60) / 100)
            minutes += kWhPer1 / max(rate, 25) * 60
        }
        return minutes
    }

    // Costs
    func acCost(from: Int, to: Int) -> Double {
        spec.batteryKWh * Double(max(0, to - from)) / 100 * prefs.homeTariff
    }
    var costPerKmEV: Double { spec.nominalWhPerKm / 1000 * prefs.homeTariff }
    var costPerKmPetrol: Double { prefs.petrolPrice / max(prefs.petrolKmPerL, 1) }

    // Trips roll-ups
    var totalTripKm: Double { trips.reduce(0) { $0 + $1.distanceKm } }
    var totalTripKWh: Double { trips.reduce(0) { $0 + $1.usedKWh } }
    var avgWhPerKm: Double { totalTripKm > 0 ? totalTripKWh * 1000 / totalTripKm : spec.nominalWhPerKm }
    var moneySavedVsPetrol: Double {
        let ev = totalTripKWh * prefs.homeTariff
        let petrol = totalTripKm * costPerKmPetrol
        return max(petrol - ev, 0)
    }
    /// 0-100 eco score from efficiency vs the nominal figure.
    var ecoScore: Int {
        guard totalTripKm > 0 else { return 0 }
        let ratio = spec.nominalWhPerKm / max(avgWhPerKm, 1)   // >1 means better than rated
        return min(100, max(5, Int((ratio * 82).rounded())))
    }
}

// MARK: - JSON helpers
extension JSONDecoder {
    static var iso: JSONDecoder { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }
}
extension JSONEncoder {
    static var iso: JSONEncoder { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e }
}
