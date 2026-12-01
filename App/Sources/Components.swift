import SwiftUI

// MARK: - Bundle image helper (loose resources, no asset catalog needed)
extension UIImage {
    static func bundle(_ name: String, _ ext: String = "png") -> UIImage? {
        if let p = Bundle.main.path(forResource: name, ofType: ext) { return UIImage(contentsOfFile: p) }
        return UIImage(named: name)
    }
}

// MARK: - Section header
struct SectionHeader: View {
    let kicker: String
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(kicker).kicker()
                Text(title).font(Font2.display(22)).foregroundStyle(Palette.ink)
            }
            Spacer()
            if let t = trailing {
                Text(t).font(Font2.numMed(13)).foregroundStyle(Palette.gold)
            }
        }
    }
}

// MARK: - Stat tile
struct StatTile: View {
    let glyph: String
    let label: String
    let value: String
    var unit: String = ""
    var tint: Color = Palette.platinum
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: glyph)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tint)
                Spacer()
            }
            Spacer(minLength: 2)
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(value).font(Font2.num(26)).foregroundStyle(Palette.ink)
                if !unit.isEmpty {
                    Text(unit).font(Font2.numMed(12)).foregroundStyle(Palette.inkFaint)
                }
            }
            Text(label).font(Font2.label(11)).tracking(0.6)
                .foregroundStyle(Palette.inkSoft).textCase(.uppercase)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 104)
        .glassCard(padding: 14, radius: 20)
    }
}

// MARK: - Charge ring
struct ChargeRing: View {
    var pct: Int
    var size: CGFloat = 188
    var lineWidth: CGFloat = 16
    var caption: String = "STATE OF CHARGE"
    var subtitle: String? = nil
    var body: some View {
        ZStack {
            Circle().stroke(Palette.surfaceHi, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, CGFloat(pct) / 100))
                .stroke(Palette.chargeGrad,
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Palette.ev.opacity(0.5), radius: 10)
                .animation(.easeOut(duration: 0.8), value: pct)
            VStack(spacing: 2) {
                HStack(alignment: .top, spacing: 2) {
                    Text("\(pct)").font(Font2.num(58)).foregroundStyle(Palette.ink)
                    Text("%").font(Font2.numMed(20)).foregroundStyle(Palette.inkSoft)
                        .padding(.top, 10)
                }
                Text(caption).kicker()
                if let s = subtitle {
                    Text(s).font(Font2.numMed(13)).foregroundStyle(Palette.ev).padding(.top, 2)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Linear meter (e.g. tyre, battery bar)
struct Meter: View {
    var value: Double        // 0...1
    var tint: Color = Palette.ev
    var height: CGFloat = 8
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.surfaceHi)
                Capsule().fill(tint)
                    .frame(width: max(height, geo.size.width * min(max(value, 0), 1)))
                    .shadow(color: tint.opacity(0.5), radius: 6)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Buttons
struct PrimaryButton: View {
    let title: String
    var glyph: String? = nil
    var fill: LinearGradient = Palette.goldGrad
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let g = glyph { Image(systemName: g).font(.system(size: 15, weight: .bold)) }
                Text(title).font(Font2.numMed(15))
            }
            .foregroundStyle(Color.black.opacity(0.88))
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Capsule().fill(fill))
            .shadow(color: .black.opacity(0.4), radius: 10, y: 6)
        }
        .buttonStyle(.plain)
    }
}

struct GhostButton: View {
    let title: String
    var glyph: String? = nil
    var tint: Color = Palette.ink
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let g = glyph { Image(systemName: g).font(.system(size: 15, weight: .semibold)) }
                Text(title).font(Font2.numMed(15))
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Capsule().fill(Palette.surfaceHi))
            .overlay(Capsule().strokeBorder(Palette.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Chip
struct Chip: View {
    let text: String
    var glyph: String? = nil
    var tint: Color = Palette.inkSoft
    var body: some View {
        HStack(spacing: 5) {
            if let g = glyph { Image(systemName: g).font(.system(size: 10, weight: .bold)) }
            Text(text).font(Font2.label(11)).tracking(0.4)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Capsule().fill(tint.opacity(0.12)))
        .overlay(Capsule().strokeBorder(tint.opacity(0.22), lineWidth: 1))
    }
}

// MARK: - Car hero (Satin White render with glow + number plate)
struct CarHero: View {
    var plate: String = CarSpec.cineluxe.registration
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Ellipse()
                    .fill(RadialGradient(colors: [Palette.gold.opacity(0.22), .clear],
                                         center: .center, startRadius: 2, endRadius: 190))
                    .frame(height: 150).blur(radius: 8).offset(y: 18)
                if let img = UIImage.bundle("xev9e_white") {
                    Image(uiImage: img).resizable().scaledToFit()
                        .frame(maxWidth: .infinity).frame(height: 176)
                        .shadow(color: .black.opacity(0.5), radius: 20, y: 18)
                } else {
                    Image(systemName: "car.fill").font(.system(size: 80))
                        .foregroundStyle(Palette.platinum).frame(height: 176)
                }
            }
            PlateView(text: plate)
        }
    }
}

struct PlateView: View {
    let text: String
    var body: some View {
        Text(text)
            .font(Font2.num(15)).tracking(2)
            .foregroundStyle(Color.black.opacity(0.9))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 7).fill(Palette.platinumGrad))
            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(.black.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Labeled row
struct SpecRow: View {
    let label: String
    let value: String
    var glyph: String? = nil
    var body: some View {
        HStack(spacing: 12) {
            if let g = glyph {
                Image(systemName: g).font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.gold).frame(width: 20)
            }
            Text(label).font(Font2.body(14)).foregroundStyle(Palette.inkSoft)
            Spacer()
            Text(value).font(Font2.numMed(14)).foregroundStyle(Palette.ink)
        }
        .padding(.vertical, 9)
    }
}
