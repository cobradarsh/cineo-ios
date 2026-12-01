import SwiftUI

enum HomeSheet: Identifiable { case update, about; var id: Int { self == .update ? 0 : 1 } }

struct HomeView: View {
    @EnvironmentObject var store: VehicleStore
    @EnvironmentObject var router: AppRouter
    @State private var sheet: HomeSheet?

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    topBar
                    hero
                    chargeBlock
                    quickStats
                    quickActions
                    glanceCards
                    honestFooter
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
        }
        .sheet(item: $sheet) { s in
            switch s {
            case .update: UpdateStateSheet()
            case .about: AboutView()
            }
        }
        .onAppear {
            // CINEO_SHEET lets CI capture the sheets.
            if sheet == nil {
                switch ProcessInfo.processInfo.environment["CINEO_SHEET"] {
                case "about": sheet = .about
                case "update": sheet = .update
                default: break
                }
            }
        }
    }

    // MARK: Top bar
    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppInfo.name.uppercased()).font(Font2.display(20)).tracking(3)
                    .foregroundStyle(Palette.ink)
                Text("\(store.spec.model) \(store.spec.edition) · \(store.spec.colorName)")
                    .font(Font2.label(11)).foregroundStyle(Palette.inkFaint)
            }
            Spacer()
            Button { sheet = .about } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Palette.surfaceHi))
                    .overlay(Circle().strokeBorder(Palette.stroke, lineWidth: 1))
            }
        }
        .padding(.top, 8)
    }

    private var hero: some View { CarHero() }

    // MARK: Charge
    private var chargeBlock: some View {
        VStack(spacing: 16) {
            ChargeRing(pct: store.live.chargePct,
                       subtitle: "\(Int(store.estRangeNowKm)) km range")
            HStack(spacing: 10) {
                Chip(text: store.live.charging ? "CHARGING" : (store.live.plugged ? "PLUGGED IN" : "UNPLUGGED"),
                     glyph: store.live.charging ? "bolt.fill" : "powerplug.fill",
                     tint: store.live.charging ? Palette.ev : Palette.inkSoft)
                Chip(text: store.live.locked ? "LOCKED" : "UNLOCKED",
                     glyph: store.live.locked ? "lock.fill" : "lock.open.fill",
                     tint: store.live.locked ? Palette.ev : Palette.warn)
                Chip(text: updatedAgo, glyph: "clock.fill", tint: Palette.inkFaint)
            }
            PrimaryButton(title: "Update status", glyph: "arrow.triangle.2.circlepath") {
                sheet = .update
            }
        }
        .glassCard(padding: 20, radius: 30)
    }

    // MARK: Quick stats
    private var quickStats: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            StatTile(glyph: "road.lanes", label: "Range now",
                     value: "\(Int(store.estRangeNowKm))", unit: "km", tint: Palette.ev)
            StatTile(glyph: "gauge.with.dots.needle.67percent", label: "Odometer",
                     value: numberFmt(store.live.odometerKm), unit: "km", tint: Palette.platinum)
            StatTile(glyph: "indianrupeesign.circle", label: "Full charge 0–100",
                     value: "₹\(Int(store.acCost(from: 0, to: 100)))", tint: Palette.gold)
            StatTile(glyph: "leaf.fill", label: "Avg efficiency",
                     value: "\(Int(store.avgWhPerKm))", unit: "Wh/km", tint: Palette.info)
        }
    }

    // MARK: Quick actions
    private var quickActions: some View {
        HStack(spacing: 12) {
            actionButton("Precondition", "fan.fill") { router.tab = .remote }
            actionButton("Charge plan", "bolt.badge.clock.fill") { router.tab = .charge }
            actionButton("Add trip", "plus.circle.fill") { router.tab = .trips }
        }
    }

    private func actionButton(_ t: String, _ g: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            VStack(spacing: 8) {
                Image(systemName: g).font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Palette.gold)
                Text(t).font(Font2.label(11)).foregroundStyle(Palette.inkSoft)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity).frame(height: 84)
            .glassCard(padding: 10, radius: 20)
        }
        .buttonStyle(.plain)
    }

    // MARK: Glance
    private var glanceCards: some View {
        VStack(spacing: 12) {
            SectionHeader(kicker: "At a glance", title: "Your car, today")
            if let s = nextService {
                glanceRow(glyph: "wrench.and.screwdriver.fill", tint: Palette.gold,
                          title: s.title,
                          detail: s.dueDate.map { "Due " + dateFmt($0) } ?? "Scheduled") {
                    router.tab = .health
                }
            }
            if let d = insuranceDoc, let e = d.expiry {
                glanceRow(glyph: "checkmark.shield.fill",
                          tint: e < Date() ? Palette.danger : Palette.ev,
                          title: "Insurance",
                          detail: (e < Date() ? "Expired " : "Valid to ") + dateFmt(e)) {
                    router.tab = .health
                }
            }
            glanceRow(glyph: "gauge.open.with.lines.needle.33percent", tint: tyreTint,
                      title: "Tyre pressure",
                      detail: tyreSummary) { router.tab = .health }
        }
    }

    private func glanceRow(glyph: String, tint: Color, title: String, detail: String,
                           _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            HStack(spacing: 14) {
                Image(systemName: glyph).font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint).frame(width: 34, height: 34)
                    .background(Circle().fill(tint.opacity(0.14)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                    Text(detail).font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .glassCard(padding: 14, radius: 20)
        }
        .buttonStyle(.plain)
    }

    private var honestFooter: some View {
        Text("Figures show your last saved values — this app can't pull live data from Mahindra. Tap Update after you check the car or the official Me4U app.")
            .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12).padding(.top, 4)
    }

    // MARK: Helpers
    private var nextService: ServiceItem? {
        store.services.filter { !$0.done }.sorted {
            ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture)
        }.first
    }
    private var insuranceDoc: VehicleDoc? { store.docs.first { $0.kind == .insurance } }
    private var tyreTint: Color {
        let ps = [store.live.tyreFL, store.live.tyreFR, store.live.tyreRL, store.live.tyreRR]
        return ps.contains { $0 < 30 } ? Palette.danger : (ps.contains { $0 < 33 } ? Palette.warn : Palette.ev)
    }
    private var tyreSummary: String {
        "FL \(Int(store.live.tyreFL)) · FR \(Int(store.live.tyreFR)) · RL \(Int(store.live.tyreRL)) · RR \(Int(store.live.tyreRR)) psi"
    }
    private var updatedAgo: String {
        let s = Int(Date().timeIntervalSince(store.live.updatedAt))
        if s < 60 { return "just now" }
        if s < 3600 { return "\(s/60)m ago" }
        if s < 86400 { return "\(s/3600)h ago" }
        return "\(s/86400)d ago"
    }
}

// MARK: - Formatters
func numberFmt(_ n: Int) -> String {
    let f = NumberFormatter(); f.numberStyle = .decimal; f.groupingSeparator = ","
    return f.string(from: NSNumber(value: n)) ?? "\(n)"
}
func dateFmt(_ d: Date) -> String {
    let f = DateFormatter(); f.dateFormat = "d MMM yyyy"; return f.string(from: d)
}
