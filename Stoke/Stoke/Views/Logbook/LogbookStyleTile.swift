import SwiftUI

/// One-page reference of the Logbook look: palette, type, icons, stamps, rows and buttons.
/// Rendered by the snapshot tests into docs/wireframes; not shown in the app.
struct LogbookStyleTile: View {
    private let swatches: [(String, Color, String)] = [
        ("Paper", Logbook.paper, "F3EAD7"),
        ("Ink", Logbook.ink, "1E2A3A"),
        ("Sea", Logbook.sea, "2D6A88"),
        ("Rope", Logbook.rope, "B48A57"),
        ("Signal", Logbook.signal, "BF3B2B"),
        ("Seafoam", Logbook.seafoam, "2A7A66"),
    ]

    private let icons: [(InkIcon, String)] = [
        (.chest, "Chest"), (.hammer, "Hammer"), (.fish, "Fish"), (.shark, "Shark"),
        (.heart, "Heart"), (.fisher, "Fisher"), (.builder, "Builder"), (.ranger, "Ranger"),
        (.lighthouse, "Light"), (.boat, "Boat"), (.anchor, "Anchor"), (.lantern, "Lantern"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 6) {
                LogLabel("Stoke · style tile · harbor logbook", color: Logbook.ropeDeep)
                Text("The harbor log")
                    .font(Logbook.display(44))
                    .foregroundStyle(Logbook.ink)
                Text("Paper, ink, a compass and a stamp. One red thing per screen.")
                    .font(Logbook.note(16))
                    .foregroundStyle(Logbook.inkSoft)
            }

            LedgerSection("Palette") {
                HStack(spacing: 0) {
                    ForEach(swatches, id: \.0) { name, color, hex in
                        VStack(alignment: .leading, spacing: 6) {
                            Rectangle().fill(color)
                                .frame(height: 54)
                                .overlay(Rectangle().stroke(Logbook.inkFaint, lineWidth: 1))
                            Text(name).font(Logbook.text(12, .semibold)).foregroundStyle(Logbook.ink)
                            Text(hex).font(Logbook.figures(10, .regular)).foregroundStyle(Logbook.inkSoft)
                        }
                        .padding(.trailing, 8)
                    }
                }
            }

            LedgerSection("Type") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 14) {
                        TabularNumerals(text: "142", size: 64, color: Logbook.ink)
                        VStack(alignment: .leading) {
                            Text("Fraunces").font(Logbook.heading(22)).foregroundStyle(Logbook.ink)
                            Text("Display, headings, big figures").font(Logbook.text(13)).foregroundStyle(Logbook.inkSoft)
                        }
                    }
                    Text("IBM Plex Sans for reading. 34 planks to go. The crew's waiting.")
                        .font(Logbook.text(15))
                        .foregroundStyle(Logbook.ink)
                    Text("Fraunces text for asides: behind pace, 12 to the smokehouse.")
                        .font(Logbook.note(15))
                        .foregroundStyle(Logbook.inkSoft)
                }
            }

            LedgerSection("Ink icons") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 6), spacing: 14) {
                    ForEach(icons, id: \.1) { icon, name in
                        VStack(spacing: 4) {
                            InkIconView(icon, size: 30, color: Logbook.ink)
                            Text(name).font(Logbook.text(10, .medium)).foregroundStyle(Logbook.inkSoft)
                        }
                    }
                }
            }

            HStack(alignment: .top, spacing: 18) {
                LedgerSection("Stamps") {
                    HStack(spacing: 6) {
                        Stamp(top: "Landmark", main: "No. 3", color: Logbook.signal, size: 84, tilt: -8)
                        Stamp(top: "Goal", main: "Met", color: Logbook.seafoam, size: 84, tilt: 6)
                    }
                }
                LedgerSection("Gauge") {
                    VStack(alignment: .leading, spacing: 10) {
                        InkGauge(fraction: 0.62, pace: 0.5, tint: Logbook.ink)
                        TallyMarks(count: 3, goal: 5, color: Logbook.ink)
                        Text("Ahead of pace.").font(Logbook.note(13)).foregroundStyle(Logbook.inkSoft)
                    }
                }
            }

            LedgerSection("Ledger rows") {
                VStack(spacing: 0) {
                    row(.intervals, "3 interval sessions", "Builds the training ground", done: true)
                    InkRule()
                    row(.longEasy, "One 45-minute easy session", "Builds the market", done: false)
                }
            }

            LedgerSection("Buttons") {
                VStack(spacing: 10) {
                    Button {} label: { Text("Start on Watch").frame(maxWidth: .infinity, minHeight: 50) }
                        .buttonStyle(LogbookButtonStyle(kind: .signal))
                    HStack(spacing: 10) {
                        Button {} label: { Text("Open").frame(maxWidth: .infinity, minHeight: 46) }
                            .buttonStyle(LogbookButtonStyle(kind: .ink))
                        Button {} label: { Text("Band").frame(maxWidth: .infinity, minHeight: 46) }
                            .buttonStyle(LogbookButtonStyle(kind: .outline))
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                LogLabel("Log · 07:42")
                Text("Torn slips carry the one thing that matters on a screen.")
                    .font(Logbook.heading(18))
                    .foregroundStyle(Logbook.ink)
            }
            .padding(18)
            .paperSlip(top: true, bottom: true, seed: "tile")
            .rotationEffect(.degrees(-0.8))
        }
        .padding(24)
        .background(PaperBackground(chart: true))
    }

    private func row(_ icon: InkIcon, _ title: String, _ detail: String, done: Bool) -> some View {
        HStack(spacing: 12) {
            InkIconView(icon, size: 22, color: Logbook.ink)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Logbook.text(15, .medium)).foregroundStyle(Logbook.ink).strikethrough(done)
                Text(detail).font(Logbook.note(13)).foregroundStyle(Logbook.inkSoft)
            }
            Spacer()
            if done { InkIconView(.check, size: 18, color: Logbook.seafoam, weight: 2) }
        }
        .padding(.vertical, 10)
    }
}
