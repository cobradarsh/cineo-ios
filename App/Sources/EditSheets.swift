import SwiftUI

// MARK: - Service editor
struct EditServiceSheet: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    let item: ServiceItem?

    @State private var title = ""
    @State private var hasDate = false
    @State private var date = Date()
    @State private var hasOdo = false
    @State private var odo = ""
    @State private var note = ""

    private var isEditing: Bool { item != nil }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    Capsule().fill(Palette.strokeHi).frame(width: 40, height: 5).padding(.top, 10)
                    SectionHeader(kicker: isEditing ? "Edit service" : "New service",
                                  title: isEditing ? "Update item" : "Add item")

                    textCard("Title", "e.g. 20,000 km service", $title)

                    VStack(spacing: 0) {
                        toggleRow("Due date", "calendar", $hasDate)
                        if hasDate {
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.graphical).tint(Palette.gold)
                                .padding(.top, 4)
                        }
                    }.glassCard(padding: 16)

                    VStack(spacing: 12) {
                        toggleRow("Due at odometer", "gauge.with.dots.needle.67percent", $hasOdo)
                        if hasOdo {
                            HStack {
                                TextField("km", text: $odo).keyboardType(.numberPad)
                                    .font(Font2.num(18)).foregroundStyle(Palette.ink)
                                Text("km").font(Font2.numMed(13)).foregroundStyle(Palette.inkFaint)
                            }
                            .padding(.vertical, 10).padding(.horizontal, 14)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceHi))
                        }
                    }.glassCard(padding: 16)

                    textCard("Note (optional)", "Dealer, cost, reminder…", $note)

                    PrimaryButton(title: "Save", glyph: "checkmark") { save() }
                    if isEditing {
                        GhostButton(title: "Delete", glyph: "trash", tint: Palette.danger) { delete() }
                    }
                    GhostButton(title: "Cancel") { dismiss() }.padding(.bottom, 20)
                }
                .padding(.horizontal, 18)
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard let s = item else { return }
        title = s.title; note = s.note
        if let d = s.dueDate { hasDate = true; date = d }
        if let o = s.dueOdoKm { hasOdo = true; odo = "\(o)" }
    }
    private func save() {
        var s = item ?? ServiceItem(title: "")
        s.title = title.isEmpty ? "Service" : title
        s.dueDate = hasDate ? date : nil
        s.dueOdoKm = hasOdo ? Int(odo.filter(\.isNumber)) : nil
        s.note = note
        if let i = store.services.firstIndex(where: { $0.id == s.id }) { store.services[i] = s }
        else { store.services.append(s) }
        dismiss()
    }
    private func delete() {
        if let s = item { store.services.removeAll { $0.id == s.id } }
        dismiss()
    }

    private func textCard(_ label: String, _ ph: String, _ b: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Font2.numMed(14)).foregroundStyle(Palette.ink)
            TextField(ph, text: b).font(Font2.body(15)).foregroundStyle(Palette.ink)
                .padding(.vertical, 12).padding(.horizontal, 14)
                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceHi))
        }.glassCard(padding: 14)
    }
    private func toggleRow(_ t: String, _ g: String, _ b: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: g).font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.gold).frame(width: 26)
            Text(t).font(Font2.body(15)).foregroundStyle(Palette.ink)
            Spacer()
            Toggle("", isOn: b).labelsHidden().tint(Palette.ev)
        }
    }
}

// MARK: - Document editor
struct EditDocSheet: View {
    @EnvironmentObject var store: VehicleStore
    @Environment(\.dismiss) private var dismiss
    let doc: VehicleDoc?

    @State private var kind: VehicleDoc.Kind = .insurance
    @State private var number = ""
    @State private var hasExpiry = false
    @State private var expiry = Date()
    @State private var note = ""

    private var isEditing: Bool { doc != nil }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    Capsule().fill(Palette.strokeHi).frame(width: 40, height: 5).padding(.top, 10)
                    SectionHeader(kicker: isEditing ? "Edit document" : "New document",
                                  title: isEditing ? "Update" : "Add to vault")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Type").font(Font2.numMed(14)).foregroundStyle(Palette.ink)
                        let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
                        LazyVGrid(columns: cols, spacing: 10) {
                            ForEach(VehicleDoc.Kind.allCases, id: \.self) { k in
                                Button { kind = k } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: k.glyph).font(.system(size: 16, weight: .semibold))
                                        Text(k.rawValue).font(Font2.label(10))
                                    }
                                    .foregroundStyle(kind == k ? Color.black.opacity(0.85) : Palette.inkSoft)
                                    .frame(maxWidth: .infinity).frame(height: 62)
                                    .background(RoundedRectangle(cornerRadius: 14)
                                        .fill(kind == k ? AnyShapeStyle(Palette.goldGrad) : AnyShapeStyle(Palette.surfaceHi)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }.glassCard(padding: 14)

                    textCard("Number / policy", "e.g. KA05 NR 1440", $number)

                    VStack(spacing: 0) {
                        toggleRow("Expiry date", "calendar.badge.exclamationmark", $hasExpiry)
                        if hasExpiry {
                            DatePicker("", selection: $expiry, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.graphical).tint(Palette.gold).padding(.top, 4)
                        }
                    }.glassCard(padding: 16)

                    textCard("Note (optional)", "Insurer, agent, amount…", $note)

                    PrimaryButton(title: "Save", glyph: "checkmark") { save() }
                    if isEditing {
                        GhostButton(title: "Delete", glyph: "trash", tint: Palette.danger) { delete() }
                    }
                    GhostButton(title: "Cancel") { dismiss() }.padding(.bottom, 20)
                }
                .padding(.horizontal, 18)
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard let d = doc else { return }
        kind = d.kind; number = d.number; note = d.note
        if let e = d.expiry { hasExpiry = true; expiry = e }
    }
    private func save() {
        var d = doc ?? VehicleDoc(kind: kind)
        d.kind = kind; d.number = number; d.note = note; d.expiry = hasExpiry ? expiry : nil
        if let i = store.docs.firstIndex(where: { $0.id == d.id }) { store.docs[i] = d }
        else { store.docs.append(d) }
        dismiss()
    }
    private func delete() {
        if let d = doc { store.docs.removeAll { $0.id == d.id } }
        dismiss()
    }

    private func textCard(_ label: String, _ ph: String, _ b: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Font2.numMed(14)).foregroundStyle(Palette.ink)
            TextField(ph, text: b).font(Font2.body(15)).foregroundStyle(Palette.ink)
                .padding(.vertical, 12).padding(.horizontal, 14)
                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.surfaceHi))
        }.glassCard(padding: 14)
    }
    private func toggleRow(_ t: String, _ g: String, _ b: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: g).font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.gold).frame(width: 26)
            Text(t).font(Font2.body(15)).foregroundStyle(Palette.ink)
            Spacer()
            Toggle("", isOn: b).labelsHidden().tint(Palette.ev)
        }
    }
}
