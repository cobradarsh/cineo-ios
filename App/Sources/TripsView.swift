import SwiftUI

struct TripsView: View {
    @EnvironmentObject var store: VehicleStore
    @State private var showAdd = false

    var body: some View {
        ZStack {
            AppBackground(glow: Palette.info)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    SectionHeader(kicker: "Trips & efficiency", title: "Your driving")
                        .padding(.top, 8)
                    ecoCard
                    summary
                    addButton
                    tripList
                    honest
                }
                .padding(.horizontal, 18).padding(.bottom, 28)
            }
        }
        .sheet(isPresented: $showAdd) { AddTripSheet() }
    }

    private var ecoCard: some View {
        HStack(spacing: 20) {
            EcoGauge(score: store.ecoScore)
            VStack(alignment: .leading, spacing: 8) {
                Text("Eco score").kicker()
                Text(ecoLabel).font(Font2.display(22)).foregroundStyle(Palette.ev)
                Text(store.trips.isEmpty
                     ? "Log a few trips to score your efficiency against the car's rated \(Int(store.spec.nominalWhPerKm)) Wh/km."
                     : "You're averaging \(Int(store.avgWhPerKm)) Wh/km vs a rated \(Int(store.spec.nominalWhPerKm)). Smooth throttle and regen lift this.")
                    .font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
            }
        }
        .glassCard(padding: 20)
    }

    private var summary: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            StatTile(glyph: "road.lanes", label: "Distance logged",
                     value: numberFmt(Int(store.totalTripKm)), unit: "km", tint: Palette.platinum)
            StatTile(glyph: "bolt.fill", label: "Energy used",
                     value: String(format: "%.1f", store.totalTripKWh), unit: "kWh", tint: Palette.ev)
            StatTile(glyph: "leaf.fill", label: "Avg efficiency",
                     value: "\(Int(store.avgWhPerKm))", unit: "Wh/km", tint: Palette.info)
            StatTile(glyph: "indianrupeesign.circle.fill", label: "Saved vs petrol",
                     value: "₹\(numberFmt(Int(store.moneySavedVsPetrol)))", tint: Palette.gold)
        }
    }

    private var addButton: some View {
        PrimaryButton(title: "Log a trip", glyph: "plus") { showAdd = true }
    }

    private var tripList: some View {
        VStack(spacing: 10) {
            if store.trips.isEmpty {
                EmptyHint(glyph: "point.topleft.down.to.point.bottomright.curvepath",
                          text: "No trips yet. Tap Log a trip after a drive — enter the distance and the kWh used (from the car's trip screen).")
            } else {
                ForEach(store.trips.sorted { $0.date > $1.date }) { trip in
                    tripRow(trip)
                }
            }
        }
    }

    private func tripRow(_ t: Trip) -> some View {
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text("\(Int(t.whPerKm))").font(Font2.num(18)).foregroundStyle(effTint(t.whPerKm))
                Text("Wh/km").font(Font2.label(9)).foregroundStyle(Palette.inkFaint)
            }
            .frame(width: 54)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceHi))
            VStack(alignment: .leading, spacing: 3) {
                Text(t.label.isEmpty ? "Trip" : t.label).font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                Text("\(Int(t.distanceKm)) km · \(String(format: "%.1f", t.usedKWh)) kWh · \(dateFmt(t.date))")
                    .font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
            }
            Spacer()
            Button {
                store.trips.removeAll { $0.id == t.id }
            } label: {
                Image(systemName: "trash").font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.inkFaint)
            }
        }
        .glassCard(padding: 12, radius: 18)
    }

    private var honest: some View {
        Text("Enter kWh from your car's trip computer for the truest numbers. Petrol savings compare your logged energy to a \(Int(store.prefs.petrolKmPerL)) km/L petrol car at ₹\(Int(store.prefs.petrolPrice))/L.")
            .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
            .multilineTextAlignment(.center).padding(.horizontal, 10)
    }

    private var ecoLabel: String {
        switch store.ecoScore {
        case 90...: return "Exceptional"
        case 75..<90: return "Efficient"
        case 55..<75: return "Balanced"
        case 1..<55: return "Spirited"
        default: return "—"
        }
    }
    private func effTint(_ w: Double) -> Color {
        w <= store.spec.nominalWhPerKm ? Palette.ev : (w <= store.spec.nominalWhPerKm * 1.25 ? Palette.warn : Palette.danger)
    }
}

struct EcoGauge: View {
    var score: Int
    var body: some View {
        ZStack {
            Circle().stroke(Palette.surfaceHi, lineWidth: 12)
            Circle().trim(from: 0, to: max(0.001, CGFloat(score) / 100))
                .stroke(LinearGradient(colors: [Palette.evDeep, Palette.ev, Palette.goldSoft],
                                       startPoint: .bottomLeading, endPoint: .topTrailing),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Palette.ev.opacity(0.4), radius: 8)
                .animation(.easeOut(duration: 0.7), value: score)
            VStack(spacing: 0) {
                Image(systemName: "leaf.fill").font(.system(size: 14)).foregroundStyle(Palette.ev)
                Text("\(score)").font(Font2.num(30)).foregroundStyle(Palette.ink)
            }
        }
        .frame(width: 104, height: 104)
    }
}

struct EmptyHint: View {
    let glyph: String; let text: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: glyph).font(.system(size: 26)).foregroundStyle(Palette.inkFaint)
            Text(text).font(Font2.body(13)).foregroundStyle(Palette.inkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 26)
        .glassCard()
    }
}

// MARK: - Add trip
struct AddTripSheet: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""
    @State private var distance = ""
    @State private var kWh = ""

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    Capsule().fill(Palette.strokeHi).frame(width: 40, height: 5).padding(.top, 10)
                    SectionHeader(kicker: "New trip", title: "Log a drive")
                    field("Label (optional)", "e.g. Office commute", $label, numeric: false)
                    field("Distance (km)", "0", $distance, numeric: true)
                    field("Energy used (kWh)", "0", $kWh, numeric: true)
                    if let d = Double(distance), let e = Double(kWh), d > 0 {
                        Text("Efficiency: \(Int(e * 1000 / d)) Wh/km")
                            .font(Font2.numMed(14)).foregroundStyle(Palette.ev)
                    }
                    PrimaryButton(title: "Save trip", glyph: "checkmark") { save() }
                    GhostButton(title: "Cancel") { dismiss() }.padding(.bottom, 20)
                }
                .padding(.horizontal, 18)
            }
        }
    }

    private func field(_ label: String, _ ph: String, _ b: Binding<String>, numeric: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Font2.numMed(14)).foregroundStyle(Palette.ink)
            TextField(ph, text: b)
                .keyboardType(numeric ? .decimalPad : .default)
                .font(Font2.body(16)).foregroundStyle(Palette.ink)
                .padding(.vertical, 12).padding(.horizontal, 14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Palette.surfaceHi))
        }
        .glassCard(padding: 14)
    }

    private func save() {
        guard let d = Double(distance), d > 0, let e = Double(kWh), e >= 0 else { dismiss(); return }
        store.trips.append(Trip(label: label, distanceKm: d, usedKWh: e))
        dismiss()
    }
}
