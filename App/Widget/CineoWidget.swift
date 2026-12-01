import WidgetKit
import SwiftUI

// MARK: - Timeline
struct CineoEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

struct CineoProvider: TimelineProvider {
    func placeholder(in context: Context) -> CineoEntry { CineoEntry(date: Date(), data: WidgetData()) }
    func getSnapshot(in context: Context, completion: @escaping (CineoEntry) -> Void) {
        completion(CineoEntry(date: Date(), data: WidgetData.read()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<CineoEntry>) -> Void) {
        let entry = CineoEntry(date: Date(), data: WidgetData.read())
        // Hourly refresh keeps "updated Xm ago" fresh; the app also reloads on every save.
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Shared bits
private func agoString(_ date: Date) -> String {
    let s = Int(Date().timeIntervalSince(date))
    if s < 60 { return "now" }
    if s < 3600 { return "\(s/60)m" }
    if s < 86400 { return "\(s/3600)h" }
    return "\(s/86400)d"
}

private struct WidgetRing: View {
    let pct: Int
    var line: CGFloat = 11
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.12), lineWidth: line)
            Circle().trim(from: 0, to: max(0.001, CGFloat(pct) / 100))
                .stroke(Palette.chargeGrad, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: -2) {
                Text("\(pct)").font(Font2.num(26)).foregroundStyle(Palette.ink)
                Text("%").font(Font2.label(10)).foregroundStyle(Palette.inkSoft)
            }
        }
    }
}

private struct WBackground: View {
    var body: some View {
        LinearGradient(colors: [Palette.bg2, Palette.bg0], startPoint: .top, endPoint: .bottom)
            .overlay(RadialGradient(colors: [Palette.gold.opacity(0.16), .clear],
                                    center: .topTrailing, startRadius: 2, endRadius: 150))
    }
}

// MARK: - Home Screen families
private struct SmallView: View {
    let d: WidgetData
    var body: some View {
        ZStack {
            WBackground()
            VStack(spacing: 7) {
                HStack {
                    Text("XEV 9e").font(Font2.label(10)).tracking(1).foregroundStyle(Palette.inkFaint)
                    Spacer()
                    Image(systemName: d.charging ? "bolt.fill" : (d.plugged ? "powerplug.fill" : "bolt.car.fill"))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(d.charging ? Palette.ev : Palette.inkFaint)
                }
                WidgetRing(pct: d.chargePct)
                Text("\(d.rangeKm) km").font(Font2.num(15)).foregroundStyle(Palette.ev)
            }
            .padding(13)
        }
        .widgetURL(URL(string: "cineo://home"))
    }
}

private struct MediumView: View {
    let d: WidgetData
    var body: some View {
        ZStack {
            WBackground()
            HStack(spacing: 18) {
                WidgetRing(pct: d.chargePct, line: 12).frame(width: 96, height: 96)
                VStack(alignment: .leading, spacing: 7) {
                    Text("CINEO").font(Font2.display(16)).tracking(3).foregroundStyle(Palette.ink)
                    Label("\(d.rangeKm) km range", systemImage: "road.lanes")
                        .font(Font2.numMed(14)).foregroundStyle(Palette.ev)
                    Label(d.charging ? "Charging" : (d.plugged ? "Plugged in" : "Unplugged"),
                          systemImage: d.charging ? "bolt.fill" : "powerplug.fill")
                        .font(Font2.body(12)).foregroundStyle(Palette.inkSoft)
                    Text("Updated \(agoString(d.updatedAt)) ago · \(d.basis)")
                        .font(Font2.body(10)).foregroundStyle(Palette.inkFaint)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
        }
        .widgetURL(URL(string: "cineo://home"))
    }
}

// MARK: - Lock Screen families (iOS 16)
private struct CircularView: View {
    let d: WidgetData
    var body: some View {
        Gauge(value: Double(d.chargePct), in: 0...100) {
            Image(systemName: "bolt.fill")
        } currentValueLabel: {
            Text("\(d.chargePct)")
        }
        .gaugeStyle(.accessoryCircular)
    }
}

private struct RectView: View {
    let d: WidgetData
    var body: some View {
        HStack(spacing: 8) {
            Gauge(value: Double(d.chargePct), in: 0...100) { } currentValueLabel: {
                Image(systemName: "bolt.fill").font(.system(size: 11))
            }
            .gaugeStyle(.accessoryCircular)
            .scaleEffect(0.9)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(d.chargePct)% · \(d.rangeKm) km").font(.system(size: 15, weight: .semibold))
                Text(d.charging ? "Charging" : "XEV 9e").font(.system(size: 11)).opacity(0.8)
            }
        }
    }
}

// MARK: - Entry view
struct CineoWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: CineoEntry
    var body: some View {
        switch family {
        case .systemSmall: SmallView(d: entry.data)
        case .systemMedium: MediumView(d: entry.data)
        case .accessoryCircular: CircularView(d: entry.data)
        case .accessoryRectangular: RectView(d: entry.data)
        case .accessoryInline:
            Label("\(entry.data.chargePct)% · \(entry.data.rangeKm) km", systemImage: "bolt.fill")
        default: SmallView(d: entry.data)
        }
    }
}

// MARK: - Widget
@main
struct CineoWidgets: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CineoCharge", provider: CineoProvider()) { entry in
            CineoWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Cineo")
        .description("Charge and range for your XEV 9e.")
        .supportedFamilies([.systemSmall, .systemMedium,
                            .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}
