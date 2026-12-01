import SwiftUI

struct ChargingView: View {
    @EnvironmentObject var store: VehicleStore
    @State private var fromPct = 30
    @State private var toPct = 80
    @State private var didInit = false

    var body: some View {
        ZStack {
            AppBackground(glow: Palette.ev)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    SectionHeader(kicker: "Charging & range", title: "Plan a charge")
                        .padding(.top, 8)

                    planner
                    results
                    rangeLadder
                    careTips
                    honest
                }
                .padding(.horizontal, 18).padding(.bottom, 28)
            }
        }
        .onAppear {
            if !didInit { fromPct = store.live.chargePct; toPct = max(store.prefs.chargeLimit, fromPct + 1); didInit = true }
        }
    }

    private var planner: some View {
        VStack(spacing: 18) {
            rangeSlider("From", value: $fromPct, tint: Palette.inkSoft, max: 99)
            rangeSlider("To", value: $toPct, tint: Palette.ev, min: fromPct + 1)
            HStack {
                Chip(text: "+\(toPct - fromPct)%", glyph: "plus", tint: Palette.ev)
                Chip(text: "\(String(format: "%.1f", addedKWh)) kWh", glyph: "bolt.fill", tint: Palette.gold)
                Chip(text: "+\(Int(store.rangeKm(forCharge: toPct) - store.rangeKm(forCharge: fromPct))) km",
                     glyph: "road.lanes", tint: Palette.info)
            }
        }
        .glassCard(padding: 20)
    }

    private var results: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            StatTile(glyph: "house.fill", label: "AC time · 11.2 kW",
                     value: hoursMins(store.acHours(from: fromPct, to: toPct)), tint: Palette.platinum)
            StatTile(glyph: "bolt.car.fill", label: "DC fast · ~175 kW",
                     value: "\(Int(store.dcMinutes(from: fromPct, to: toPct)))", unit: "min", tint: Palette.ev)
            StatTile(glyph: "indianrupeesign.circle.fill", label: "Home cost",
                     value: "₹\(Int(store.acCost(from: fromPct, to: toPct)))", tint: Palette.gold)
            StatTile(glyph: "bolt.badge.clock.fill", label: "Fast-charger cost",
                     value: "₹\(Int(addedKWh * store.prefs.dcTariff))", tint: Palette.warn)
        }
    }

    private var rangeLadder: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(kicker: "Range by charge", title: "How far on …",
                          trailing: store.prefs.rangeBasis.label)
            ForEach([20, 40, 60, 80, 100], id: \.self) { p in
                HStack(spacing: 12) {
                    Text("\(p)%").font(Font2.num(15)).foregroundStyle(Palette.ink).frame(width: 46, alignment: .leading)
                    Meter(value: Double(p) / 100, tint: ladderTint(p))
                    Text("\(Int(store.rangeKm(forCharge: p))) km")
                        .font(Font2.numMed(14)).foregroundStyle(Palette.inkSoft)
                        .frame(width: 70, alignment: .trailing)
                }
                .padding(.vertical, 5)
            }
            Button {
                store.prefs.rangeBasis = store.prefs.rangeBasis == .real ? .midc : .real
            } label: {
                Text("Showing \(store.prefs.rangeBasis.label) · tap for \(store.prefs.rangeBasis == .real ? "MIDC" : "real-world")")
                    .font(Font2.body(12)).foregroundStyle(Palette.gold)
            }
            .buttonStyle(.plain).padding(.top, 2)
        }
        .glassCard()
    }

    private var careTips: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(kicker: "Battery care", title: "Keep it healthy")
            tip("gauge.with.dots.needle.33percent", "Daily driving", "Charge to 80% for everyday use. Save 100% for trip days — you set an 80% limit.")
            tip("thermometer.snowflake", "Avoid deep heat", "Fast-charging back-to-back in peak summer warms the pack. Let it rest between DC sessions.")
            tip("battery.25percent", "Don't sit empty", "Try not to leave the car below ~15% for long. Plug in overnight on AC when you can.")
        }
        .glassCard()
    }

    private var honest: some View {
        Text("Times and costs are estimates from your 79 kWh pack, the 11.2 kW on-board charger and your tariffs (edit in About). Real charging curves vary with temperature and charger.")
            .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
            .multilineTextAlignment(.center).padding(.horizontal, 10)
    }

    // helpers
    private var addedKWh: Double { store.spec.batteryKWh * Double(max(0, toPct - fromPct)) / 100 }
    private func ladderTint(_ p: Int) -> Color { p <= 20 ? Palette.warn : (p >= 100 ? Palette.gold : Palette.ev) }

    private func rangeSlider(_ label: String, value: Binding<Int>, tint: Color, min: Int = 0, max: Int = 100) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label).font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                Spacer()
                Text("\(value.wrappedValue)%").font(Font2.num(20)).foregroundStyle(tint)
            }
            Slider(value: Binding(get: { Double(value.wrappedValue) },
                                  set: { value.wrappedValue = Int($0) }),
                   in: Double(min)...Double(max), step: 1).tint(tint)
        }
    }

    private func tip(_ g: String, _ t: String, _ d: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: g).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.gold).frame(width: 26)
            VStack(alignment: .leading, spacing: 3) {
                Text(t).font(Font2.numMed(14)).foregroundStyle(Palette.ink)
                Text(d).font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
            }
        }
        .padding(.vertical, 4)
    }

    private func hoursMins(_ h: Double) -> String {
        let m = Int((h * 60).rounded())
        return "\(m/60)h \(String(format: "%02d", m%60))m"
    }
}
