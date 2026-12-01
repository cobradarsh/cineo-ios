import SwiftUI

struct UpdateStateSheet: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    @State private var draft = LiveState()
    @State private var odoText = ""

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    grabber
                    SectionHeader(kicker: "Update", title: "Current status")

                    // Charge
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("State of charge").font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                            Spacer()
                            Text("\(draft.chargePct)%").font(Font2.num(20)).foregroundStyle(Palette.ev)
                        }
                        Slider(value: Binding(get: { Double(draft.chargePct) },
                                              set: { draft.chargePct = Int($0) }), in: 0...100, step: 1)
                            .tint(Palette.ev)
                        Text("≈ \(Int(store.rangeKm(forCharge: draft.chargePct))) km on \(store.prefs.rangeBasis.label.lowercased()) range")
                            .font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
                    }
                    .glassCard()

                    // Odometer
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Odometer").font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                        HStack {
                            TextField("", text: $odoText)
                                .keyboardType(.numberPad)
                                .font(Font2.num(22)).foregroundStyle(Palette.ink)
                            Text("km").font(Font2.numMed(14)).foregroundStyle(Palette.inkFaint)
                        }
                        .padding(.vertical, 10).padding(.horizontal, 14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Palette.surfaceHi))
                    }
                    .glassCard()

                    // Toggles
                    VStack(spacing: 2) {
                        toggle("Plugged in", "powerplug.fill", $draft.plugged)
                        Divider().overlay(Palette.stroke)
                        toggle("Charging", "bolt.fill", $draft.charging)
                        Divider().overlay(Palette.stroke)
                        toggle("Locked", "lock.fill", $draft.locked)
                        Divider().overlay(Palette.stroke)
                        toggle("Climate on", "fan.fill", $draft.climateOn)
                    }
                    .glassCard(padding: 14)

                    // Tyres
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tyre pressure (psi)").font(Font2.numMed(15)).foregroundStyle(Palette.ink)
                        let cols = [GridItem(.flexible()), GridItem(.flexible())]
                        LazyVGrid(columns: cols, spacing: 12) {
                            psiStepper("FL", $draft.tyreFL)
                            psiStepper("FR", $draft.tyreFR)
                            psiStepper("RL", $draft.tyreRL)
                            psiStepper("RR", $draft.tyreRR)
                        }
                    }
                    .glassCard()

                    PrimaryButton(title: "Save status", glyph: "checkmark") { saveAndClose() }
                    GhostButton(title: "Cancel") { dismiss() }
                        .padding(.bottom, 20)
                }
                .padding(.horizontal, 18)
            }
        }
        .onAppear {
            draft = store.live
            odoText = "\(store.live.odometerKm)"
        }
    }

    private var grabber: some View {
        Capsule().fill(Palette.strokeHi).frame(width: 40, height: 5).padding(.top, 10)
    }

    private func toggle(_ t: String, _ g: String, _ b: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: g).font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.gold).frame(width: 26)
            Text(t).font(Font2.body(15)).foregroundStyle(Palette.ink)
            Spacer()
            Toggle("", isOn: b).labelsHidden().tint(Palette.ev)
        }
        .padding(.vertical, 8)
    }

    private func psiStepper(_ label: String, _ b: Binding<Double>) -> some View {
        HStack {
            Text(label).font(Font2.label(12)).foregroundStyle(Palette.inkFaint).frame(width: 26, alignment: .leading)
            Spacer()
            Button { b.wrappedValue = max(20, b.wrappedValue - 1) } label: {
                Image(systemName: "minus").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.ink)
            }
            Text("\(Int(b.wrappedValue))").font(Font2.num(18)).foregroundStyle(Palette.ink)
                .frame(width: 34)
            Button { b.wrappedValue = min(50, b.wrappedValue + 1) } label: {
                Image(systemName: "plus").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.ink)
            }
        }
        .padding(.vertical, 10).padding(.horizontal, 12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Palette.surfaceHi))
    }

    private func saveAndClose() {
        draft.odometerKm = Int(odoText.filter(\.isNumber)) ?? store.live.odometerKm
        draft.updatedAt = Date()
        store.live = draft
        dismiss()
    }
}
