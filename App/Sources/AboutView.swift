import SwiftUI

struct AboutView: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    specCard
                    prefsCard
                    creditCard
                    GhostButton(title: "Done") { dismiss() }.padding(.bottom, 24)
                }
                .padding(.horizontal, 18).padding(.top, 8)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Capsule().fill(Palette.strokeHi).frame(width: 40, height: 5)
            CarHero()
            Text(AppInfo.name.uppercased()).font(Font2.display(26)).tracking(4).foregroundStyle(Palette.ink)
            Text("\(store.spec.model) \(store.spec.edition) · \(store.spec.colorName)")
                .font(Font2.label(12)).foregroundStyle(Palette.gold)
        }
    }

    private var specCard: some View {
        VStack(spacing: 2) {
            SectionHeader(kicker: "Specification", title: "Your Cineluxe")
                .padding(.bottom, 6)
            group {
                SpecRow(label: "Registration", value: store.spec.registration, glyph: "number")
                SpecRow(label: "Battery", value: "\(Int(store.spec.batteryKWh)) kWh", glyph: "battery.100percent.bolt")
                SpecRow(label: "Range (real-world)", value: "\(Int(store.spec.realRangeKm))+ km", glyph: "road.lanes")
                SpecRow(label: "Range (MIDC)", value: "\(Int(store.spec.midcRangeKm)) km", glyph: "ruler")
                SpecRow(label: "AC charger", value: "\(String(format: "%.1f", store.spec.acChargerKW)) kW", glyph: "house.fill")
                SpecRow(label: "DC fast (peak)", value: "~\(Int(store.spec.dcPeakKW)) kW · 20–80% \(store.spec.dc2080Min)m", glyph: "bolt.car.fill")
            }
            group {
                SpecRow(label: "Power", value: "\(store.spec.powerPS) PS", glyph: "gauge.high")
                SpecRow(label: "Torque", value: "\(store.spec.torqueNm) Nm", glyph: "arrow.triangle.2.circlepath")
                SpecRow(label: "0–100 km/h", value: "\(String(format: "%.1f", store.spec.zeroToHundredS)) s", glyph: "timer")
                SpecRow(label: "Drive", value: store.spec.driveType, glyph: "car.rear.and.tire.marks")
                SpecRow(label: "Wheels / tyres", value: "\(store.spec.wheel) · \(store.spec.tyreSize)", glyph: "circle.circle")
                SpecRow(label: "Turning circle", value: "\(String(format: "%.0f", store.spec.turningCircleM)) m", glyph: "arrow.uturn.left")
            }
            group {
                SpecRow(label: "Seats / airbags", value: "\(store.spec.seats) · \(store.spec.airbags) airbags", glyph: "person.3.fill")
                SpecRow(label: "Boot / frunk", value: "\(store.spec.bootL) L · \(store.spec.frunkL) L", glyph: "shippingbox.fill")
                SpecRow(label: "Wheelbase", value: "\(store.spec.wheelbaseMm) mm", glyph: "arrow.left.and.right")
                SpecRow(label: "Ex-showroom", value: "₹\(lakh(store.spec.exShowroom))", glyph: "indianrupeesign")
                SpecRow(label: "BaaS", value: "₹\(lakh(store.spec.baasPrice)) + ₹\(String(format: "%.2f", store.spec.baasPerKm))/km", glyph: "battery.50percent")
            }
        }
        .glassCard()
    }

    private var prefsCard: some View {
        VStack(spacing: 14) {
            SectionHeader(kicker: "Preferences", title: "Tariffs & placard")
            stepRow("Home electricity", "₹\(Int(store.prefs.homeTariff))/kWh",
                    { store.prefs.homeTariff = max(1, store.prefs.homeTariff - 1) },
                    { store.prefs.homeTariff += 1 })
            stepRow("Fast-charger", "₹\(Int(store.prefs.dcTariff))/kWh",
                    { store.prefs.dcTariff = max(1, store.prefs.dcTariff - 1) },
                    { store.prefs.dcTariff += 1 })
            stepRow("Petrol price", "₹\(Int(store.prefs.petrolPrice))/L",
                    { store.prefs.petrolPrice = max(1, store.prefs.petrolPrice - 1) },
                    { store.prefs.petrolPrice += 1 })
            stepRow("Petrol car", "\(Int(store.prefs.petrolKmPerL)) km/L",
                    { store.prefs.petrolKmPerL = max(1, store.prefs.petrolKmPerL - 1) },
                    { store.prefs.petrolKmPerL += 1 })
            Divider().overlay(Palette.stroke)
            stepRow("Placard front", "\(store.prefs.placardFront) psi",
                    { store.prefs.placardFront = max(26, store.prefs.placardFront - 1) },
                    { store.prefs.placardFront = min(44, store.prefs.placardFront + 1) })
            stepRow("Placard rear", "\(store.prefs.placardRear) psi",
                    { store.prefs.placardRear = max(26, store.prefs.placardRear - 1) },
                    { store.prefs.placardRear = min(44, store.prefs.placardRear + 1) })
            stepRow("Daily charge limit", "\(store.prefs.chargeLimit)%",
                    { store.prefs.chargeLimit = max(50, store.prefs.chargeLimit - 5) },
                    { store.prefs.chargeLimit = min(100, store.prefs.chargeLimit + 5) })
        }
        .glassCard()
    }

    private var creditCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "sparkles").font(.system(size: 20)).foregroundStyle(Palette.gold)
            Text(AppInfo.creator).font(Font2.display(18)).foregroundStyle(Palette.ink)
            Text(AppInfo.tagline).font(Font2.body(13)).foregroundStyle(Palette.inkSoft)
            Text("\(AppInfo.name) v\(AppInfo.version)").font(Font2.label(11)).foregroundStyle(Palette.inkFaint)
            Divider().overlay(Palette.stroke).padding(.vertical, 4)
            Text("A personal companion for one car. It stores everything on your phone and never talks to Mahindra's servers — for live commands it hands off to the official Me4U app.")
                .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
                .multilineTextAlignment(.center)
            Button {
                if let url = URL(string: AppInfo.me4uAppStoreURL) { openURL(url) }
            } label: {
                Text("Official Me4U app ↗").font(Font2.numMed(12)).foregroundStyle(Palette.gold)
            }.buttonStyle(.plain).padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .glassCard(padding: 20)
    }

    // helpers
    private func group<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        VStack(spacing: 0) { c() }.padding(.vertical, 2)
    }
    private func stepRow(_ label: String, _ value: String,
                         _ minus: @escaping () -> Void, _ plus: @escaping () -> Void) -> some View {
        HStack {
            Text(label).font(Font2.body(14)).foregroundStyle(Palette.inkSoft)
            Spacer()
            Button(action: minus) {
                Image(systemName: "minus.circle.fill").font(.system(size: 22)).foregroundStyle(Palette.surfaceHi)
                    .overlay(Image(systemName: "minus").font(.system(size: 10, weight: .bold)).foregroundStyle(Palette.ink))
            }.buttonStyle(.plain)
            Text(value).font(Font2.num(15)).foregroundStyle(Palette.ink)
                .frame(minWidth: 86)
            Button(action: plus) {
                Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundStyle(Palette.surfaceHi)
                    .overlay(Image(systemName: "plus").font(.system(size: 10, weight: .bold)).foregroundStyle(Palette.ink))
            }.buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
    private func lakh(_ n: Int) -> String { String(format: "%.2fL", Double(n) / 100000) }
}
