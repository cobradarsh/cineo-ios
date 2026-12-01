import SwiftUI

enum HealthSheet: Identifiable {
    case tyres, service(ServiceItem?), doc(VehicleDoc?)
    var id: String {
        switch self {
        case .tyres: return "tyres"
        case .service(let s): return "svc-" + (s?.id.uuidString ?? "new")
        case .doc(let d): return "doc-" + (d?.id.uuidString ?? "new")
        }
    }
}

struct HealthView: View {
    @EnvironmentObject var store: VehicleStore
    @State private var sheet: HealthSheet?

    var body: some View {
        ZStack {
            AppBackground(glow: Palette.danger)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SectionHeader(kicker: "Vehicle health", title: "Care & papers")
                        .padding(.top, 8)
                    tyreCard
                    serviceSection
                    docSection
                }
                .padding(.horizontal, 18).padding(.bottom, 28)
            }
        }
        .sheet(item: $sheet) { s in
            switch s {
            case .tyres: UpdateStateSheet()
            case .service(let item): EditServiceSheet(item: item)
            case .doc(let d): EditDocSheet(doc: d)
            }
        }
    }

    // MARK: Tyres
    private var tyreCard: some View {
        VStack(spacing: 16) {
            HStack {
                SectionHeader(kicker: "Tyres · \(store.spec.tyreSize)", title: "Pressure")
                Spacer()
                Chip(text: tyreOverall.0, glyph: "circle.fill", tint: tyreOverall.1)
            }
            HStack(spacing: 14) {
                VStack(spacing: 14) {
                    tyrePad("FL", store.live.tyreFL, store.prefs.placardFront)
                    tyrePad("RL", store.live.tyreRL, store.prefs.placardRear)
                }
                Image(systemName: "car.side.fill")
                    .font(.system(size: 54)).foregroundStyle(Palette.surfaceHi)
                    .rotationEffect(.degrees(-90))
                    .frame(width: 60)
                VStack(spacing: 14) {
                    tyrePad("FR", store.live.tyreFR, store.prefs.placardFront)
                    tyrePad("RR", store.live.tyreRR, store.prefs.placardRear)
                }
            }
            Text("Placard: \(store.prefs.placardFront) front · \(store.prefs.placardRear) rear psi")
                .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
            GhostButton(title: "Update pressures", glyph: "gauge.open.with.lines.needle.33percent") {
                sheet = .tyres
            }
        }
        .glassCard(padding: 20)
    }

    private func tyrePad(_ label: String, _ psi: Double, _ placard: Int) -> some View {
        let t = tyreTint(psi, placard)
        return VStack(spacing: 3) {
            Text(label).font(Font2.label(10)).foregroundStyle(Palette.inkFaint)
            Text("\(Int(psi))").font(Font2.num(24)).foregroundStyle(t)
            Text("psi").font(Font2.label(9)).foregroundStyle(Palette.inkFaint)
        }
        .frame(width: 78, height: 78)
        .background(RoundedRectangle(cornerRadius: 16).fill(Palette.surfaceHi))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(t.opacity(0.5), lineWidth: 1.5))
    }

    // MARK: Service
    private var serviceSection: some View {
        VStack(spacing: 12) {
            HStack {
                SectionHeader(kicker: "Service", title: "Schedule")
                Spacer()
                addMini { sheet = .service(nil) }
            }
            ForEach(store.services) { s in serviceRow(s) }
            if store.services.isEmpty {
                EmptyHint(glyph: "wrench.and.screwdriver", text: "No service items. Add your first check-up.")
            }
        }
    }

    private func serviceRow(_ s: ServiceItem) -> some View {
        Button { sheet = .service(s) } label: {
            HStack(spacing: 14) {
                Button {
                    if let i = store.services.firstIndex(where: { $0.id == s.id }) {
                        store.services[i].done.toggle()
                    }
                } label: {
                    Image(systemName: s.done ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20)).foregroundStyle(s.done ? Palette.ev : Palette.inkFaint)
                }
                .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 3) {
                    Text(s.title).font(Font2.numMed(15))
                        .foregroundStyle(s.done ? Palette.inkFaint : Palette.ink)
                        .strikethrough(s.done, color: Palette.inkFaint)
                    Text(serviceDetail(s)).font(Font2.body(12)).foregroundStyle(dueTint(s))
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .glassCard(padding: 14, radius: 18)
        }
        .buttonStyle(.plain)
    }

    // MARK: Documents
    private var docSection: some View {
        VStack(spacing: 12) {
            HStack {
                SectionHeader(kicker: "Documents", title: "Vault")
                Spacer()
                addMini { sheet = .doc(nil) }
            }
            ForEach(store.docs) { d in docRow(d) }
            if store.docs.isEmpty {
                EmptyHint(glyph: "folder", text: "Add your RC, insurance and warranty to get expiry reminders.")
            }
            Text("Stored only on your phone. Add expiry dates to see alerts here and on Home.")
                .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
                .multilineTextAlignment(.center).padding(.top, 2)
        }
    }

    private func docRow(_ d: VehicleDoc) -> some View {
        Button { sheet = .doc(d) } label: {
            HStack(spacing: 14) {
                Image(systemName: d.kind.glyph).font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(docTint(d)).frame(width: 34, height: 34)
                    .background(Circle().fill(docTint(d).opacity(0.14)))
                VStack(alignment: .leading, spacing: 3) {
                    Text(d.kind.rawValue).font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                    Text(docDetail(d)).font(Font2.body(12)).foregroundStyle(docTint(d))
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .glassCard(padding: 14, radius: 18)
        }
        .buttonStyle(.plain)
    }

    private func addMini(_ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Image(systemName: "plus").font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.black.opacity(0.85))
                .frame(width: 34, height: 34)
                .background(Circle().fill(Palette.goldGrad))
        }
        .buttonStyle(.plain)
    }

    // MARK: Status helpers
    private func tyreTint(_ psi: Double, _ placard: Int) -> Color {
        let d = psi - Double(placard)
        if d < -5 { return Palette.danger }
        if abs(d) <= 2 { return Palette.ev }
        return Palette.warn
    }
    private var tyreOverall: (String, Color) {
        let ps: [(Double, Int)] = [(store.live.tyreFL, store.prefs.placardFront),
                                   (store.live.tyreFR, store.prefs.placardFront),
                                   (store.live.tyreRL, store.prefs.placardRear),
                                   (store.live.tyreRR, store.prefs.placardRear)]
        if ps.contains(where: { $0.0 - Double($0.1) < -5 }) { return ("CHECK", Palette.danger) }
        if ps.contains(where: { abs($0.0 - Double($0.1)) > 2 }) { return ("FAIR", Palette.warn) }
        return ("GOOD", Palette.ev)
    }
    private func serviceDetail(_ s: ServiceItem) -> String {
        var parts: [String] = []
        if let d = s.dueDate { parts.append((d < Date() && !s.done ? "Overdue · " : "Due ") + dateFmt(d)) }
        if let o = s.dueOdoKm { parts.append("at \(numberFmt(o)) km") }
        return s.done ? "Completed" : (parts.isEmpty ? "Scheduled" : parts.joined(separator: " · "))
    }
    private func dueTint(_ s: ServiceItem) -> Color {
        guard !s.done, let d = s.dueDate else { return s.done ? Palette.inkFaint : Palette.inkSoft }
        if d < Date() { return Palette.danger }
        if d < Calendar.current.date(byAdding: .day, value: 21, to: Date())! { return Palette.warn }
        return Palette.inkSoft
    }
    private func docDetail(_ d: VehicleDoc) -> String {
        guard let e = d.expiry else { return d.number.isEmpty ? "Tap to add details" : d.number }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: e).day ?? 0
        if days < 0 { return "Expired " + dateFmt(e) }
        if days < 30 { return "Expires in \(days) d · " + dateFmt(e) }
        return "Valid to " + dateFmt(e)
    }
    private func docTint(_ d: VehicleDoc) -> Color {
        guard let e = d.expiry else { return Palette.gold }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: e).day ?? 0
        if days < 0 { return Palette.danger }
        if days < 30 { return Palette.warn }
        return Palette.ev
    }
}
