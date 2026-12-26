import SwiftUI

/// A friend's harbor, drawn from their family link. No server: the counts travel inside the snapshot.
struct CampVisitView: View {
    @Environment(\.dismiss) private var dismiss

    let person: FamilySnapshot

    private var harbor: HarborState {
        HarborState.display(
            builds: person.buildings,
            landmarks: person.landmarks ?? 0,
            villagers: person.villagers,
            founder: person.founder.flatMap(HarborFounder.init(rawValue:))
        )
    }

    var body: some View {
        ZStack(alignment: .top) {
            HarborSceneView(state: harbor, style: .full)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .foregroundStyle(.white)
                    .accessibilityLabel("Close")
                    Spacer()
                }
                Spacer()
                GlassCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(firstName)'s harbor")
                            .font(HarborTheme.font(22, .bold))
                            .foregroundStyle(.white)
                        Text("\(person.percent)% of their own goal · \(person.buildings) builds · \(person.landmarks ?? 0) landmarks · week \(person.weekNumber)")
                            .font(HarborTheme.font(14))
                            .foregroundStyle(HarborTheme.textSecondary)
                        if let founder = person.founder.flatMap(HarborFounder.init(rawValue:)) {
                            Label("Settled by \(founder.name.lowercased())", systemImage: founder.symbol)
                                .font(HarborTheme.font(13, .semibold))
                                .foregroundStyle(HarborTheme.emberSoft)
                        }
                        if !person.collectionCounts.isEmpty {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), alignment: .leading)], alignment: .leading, spacing: 6) {
                                ForEach(person.collectionCounts, id: \.set) { entry in
                                    Label("\(entry.set.name) \(entry.owned)/\(entry.total)", systemImage: entry.set.symbol)
                                        .font(HarborTheme.font(13, .semibold))
                                        .foregroundStyle(.white.opacity(0.85))
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                }
                .background(HarborTheme.seaDeep.opacity(0.8), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
            .padding(16)
        }
        .preferredColorScheme(.light)
    }

    private var firstName: String {
        person.name.split(separator: " ").first.map(String.init) ?? person.name
    }
}
