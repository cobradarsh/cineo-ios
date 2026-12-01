import SwiftUI

struct RemoteView: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.openURL) private var openURL
    @State private var flash: String? = nil

    var body: some View {
        ZStack {
            AppBackground(glow: Palette.gold)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    SectionHeader(kicker: "Remote & climate", title: "Control panel")
                        .padding(.top, 8)

                    carStatus
                    climateCard
                    controlsGrid
                    handoffCard
                    honest
                }
                .padding(.horizontal, 18).padding(.bottom, 28)
            }
            if let f = flash { toast(f) }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: flash)
    }

    private var carStatus: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(store.live.locked ? Palette.ev.opacity(0.14) : Palette.warn.opacity(0.16))
                    .frame(width: 56, height: 56)
                Image(systemName: store.live.locked ? "lock.fill" : "lock.open.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(store.live.locked ? Palette.ev : Palette.warn)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(store.live.locked ? "Car is locked" : "Car is unlocked")
                    .font(Font2.numMed(16)).foregroundStyle(Palette.ink)
                Text(store.live.climateOn ? "Climate on · \(Int(store.live.targetTempC))°C"
                                          : "Climate off")
                    .font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
            }
            Spacer()
        }
        .glassCard(padding: 18)
    }

    private var climateCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                SectionHeader(kicker: "Climate", title: "Precondition")
                Spacer()
                Text("\(Int(store.live.targetTempC))°")
                    .font(Font2.num(28)).foregroundStyle(Palette.gold)
            }
            Slider(value: $store.live.targetTempC, in: 16...30, step: 0.5).tint(Palette.gold)
            HStack {
                Text("16°").font(Font2.label(11)).foregroundStyle(Palette.inkFaint)
                Spacer()
                Text("30°").font(Font2.label(11)).foregroundStyle(Palette.inkFaint)
            }
            PrimaryButton(title: store.live.climateOn ? "Climate is ON — turn off" : "Precondition cabin",
                          glyph: "fan.fill",
                          fill: store.live.climateOn ? Palette.chargeGrad : Palette.goldGrad) {
                store.live.climateOn.toggle()
                store.live.updatedAt = Date()
                show(store.live.climateOn ? "Cabin set to \(Int(store.live.targetTempC))° in your scene"
                                          : "Climate off in your scene")
            }
        }
        .glassCard(padding: 20)
    }

    private var controlsGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            control("Lock", "lock.fill", store.live.locked ? Palette.ev : Palette.inkSoft) {
                store.live.locked = true; store.live.updatedAt = Date(); show("Locked in your scene")
            }
            control("Unlock", "lock.open.fill", store.live.locked ? Palette.inkSoft : Palette.warn) {
                store.live.locked = false; store.live.updatedAt = Date(); show("Unlocked in your scene")
            }
            control(store.live.charging ? "Stop" : "Charge", "bolt.fill",
                    store.live.charging ? Palette.ev : Palette.inkSoft) {
                store.live.charging.toggle(); store.live.updatedAt = Date()
                show(store.live.charging ? "Charging in your scene" : "Charge stopped in your scene")
            }
            control("Flash", "headlight.high.beam.fill", Palette.inkSoft) { show("Flash — send via Me4U") }
            control("Honk", "speaker.wave.2.fill", Palette.inkSoft) { show("Honk — send via Me4U") }
            control("Boot", "car.rear.and.tire.marks", Palette.inkSoft) { show("Boot — send via Me4U") }
        }
    }

    private func control(_ t: String, _ g: String, _ tint: Color, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            VStack(spacing: 9) {
                Image(systemName: g).font(.system(size: 20, weight: .semibold)).foregroundStyle(tint)
                Text(t).font(Font2.label(11)).foregroundStyle(Palette.inkSoft)
            }
            .frame(maxWidth: .infinity).frame(height: 90)
            .glassCard(padding: 8, radius: 18)
        }
        .buttonStyle(.plain)
    }

    private var handoffCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(Palette.ev)
                Text("Send a real command").font(Font2.numMed(16)).foregroundStyle(Palette.ink)
            }
            Text("Only Mahindra's own app is authorised to command your car. Cineo keeps your cockpit; tap below to fire the actual remote action in Me4U.")
                .font(Font2.body(13)).foregroundStyle(Palette.inkSoft)
            PrimaryButton(title: "Open Me4U", glyph: "arrow.up.forward.app.fill") {
                if let url = URL(string: AppInfo.me4uAppStoreURL) { openURL(url) }
            }
        }
        .glassCard(padding: 18)
    }

    private var honest: some View {
        Text("These controls update your last-known state and preconditioning scene on this phone — they do not radio the car. That's by design: Cineo can't hold Mahindra's keys.")
            .font(Font2.body(11)).foregroundStyle(Palette.inkFaint)
            .multilineTextAlignment(.center).padding(.horizontal, 10)
    }

    private func show(_ s: String) {
        flash = s
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { if flash == s { flash = nil } }
    }
    private func toast(_ s: String) -> some View {
        VStack {
            Spacer()
            Text(s).font(Font2.numMed(13)).foregroundStyle(Palette.ink)
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(Capsule().fill(Palette.surfaceHi))
                .overlay(Capsule().strokeBorder(Palette.stroke, lineWidth: 1))
                .shadow(color: .black.opacity(0.4), radius: 12, y: 6)
                .padding(.bottom, 24)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
