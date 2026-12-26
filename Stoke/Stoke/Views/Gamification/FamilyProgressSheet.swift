import SwiftUI

/// The family board. Everyone is measured against *their own* goal, so a beginner and a marathoner can share it
/// fairly. Nothing is uploaded: each person sends a link from their own phone, and opening it adds them here.
struct FamilyProgressSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                FamilyBoardContent()
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
            }
            .background(StokeTheme.cream)
            .navigationTitle("Family")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// The board itself, separate from the sheet chrome so it can be previewed and rendered on its own.
struct FamilyBoardContent: View {
    @Environment(ProgramStore.self) private var programStore

    @State private var pasteFailed = false
    @State private var visiting: FamilySnapshot?

    private var mine: FamilySnapshot { programStore.familySnapshot() }

    private var currentWeekEnd: Date { programStore.currentPeriod.end }

    /// You plus everyone on the board, this week's numbers first.
    private var people: [FamilySnapshot] {
        FamilyBoard.ordered([mine] + programStore.family.members, currentWeekEnd: currentWeekEnd)
    }

    var body: some View {
        VStack(spacing: 18) {
            fireCard

            VStack(spacing: 12) {
                ForEach(people) { person in
                    Button {
                        visiting = person
                    } label: {
                        personCard(person)
                    }
                    .buttonStyle(.plain)
                }
            }

            invitePanel
        }
        .alert("That doesn't look like a Stoke link", isPresented: $pasteFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Ask them to send their family link from Stoke again.")
        }
        .sheet(item: $visiting) { person in
            CampVisitView(person: person)
                .presentationBackground(StokeTheme.cream)
                .environment(programStore)
        }
    }

    // MARK: - The family fire

    private var fireCard: some View {
        let status = FamilyBoard.atGoal(people, currentWeekEnd: currentWeekEnd)
        let current = people.filter { FamilyBoard.isCurrent($0, currentWeekEnd: currentWeekEnd) }

        return VStack(spacing: 14) {
            Text("THE FAMILY FIRE")
                .font(.caption.weight(.bold))
                .tracking(1.6)
                .foregroundStyle(StokeTheme.terracottaDeep)

            HStack(spacing: 14) {
                ForEach(current) { person in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(
                                    person.percent >= 100
                                        ? AnyShapeStyle(LinearGradient(
                                            colors: [StokeTheme.emberTop, StokeTheme.emberBottom],
                                            startPoint: .top, endPoint: .bottom))
                                        : AnyShapeStyle(StokeTheme.paceTrack.opacity(0.5))
                                )
                                .frame(width: 46, height: 46)
                                .shadow(
                                    color: StokeTheme.emberBottom.opacity(person.percent >= 100 ? 0.4 : 0),
                                    radius: 8, y: 2
                                )
                            InkIconView(.villager, size: 24, color: person.percent >= 100 ? .white : StokeTheme.inkMuted.opacity(0.5), weight: 1.6)
                        }
                        Text(firstName(person))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(StokeTheme.inkMuted)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: 64)
                }
            }

            VStack(spacing: 3) {
                Text(status.total <= 1 ? "Just you so far" : "\(status.met) of \(status.total) at goal")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(StokeTheme.ink)
                Text(fireMessage(met: status.met, total: status.total))
                    .font(.footnote)
                    .foregroundStyle(StokeTheme.inkMuted)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .stokeSurface(cornerRadius: 24)
        .accessibilityElement(children: .combine)
    }

    private func fireMessage(met: Int, total: Int) -> String {
        if total <= 1 { return "Add family below. Everyone's goal is their own, so anyone can win the week." }
        if met == total { return "Everyone's at goal. The fire is roaring." }
        if met == 0 { return "Nobody's there yet. Any movement today counts." }
        return "\(total - met) to go. Every day lit helps."
    }

    // MARK: - People

    private func personCard(_ person: FamilySnapshot) -> some View {
        let isMe = person.id == mine.id
        let isCurrent = FamilyBoard.isCurrent(person, currentWeekEnd: currentWeekEnd)
        let met = person.percent >= 100

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                avatar(for: person)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(person.name)
                            .font(.headline)
                            .foregroundStyle(StokeTheme.ink)
                            .lineLimit(1)
                        if isMe {
                            Text("You")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(StokeTheme.parchment)
                                .clipShape(Capsule())
                                .foregroundStyle(StokeTheme.inkMuted)
                        }
                    }
                    Text(subtitle(for: person, isCurrent: isCurrent))
                        .font(.caption)
                        .foregroundStyle(StokeTheme.inkMuted)
                    Text("Tap to visit their harbor")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(StokeTheme.terracottaDeep)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(person.percent)%")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(met ? StokeTheme.sageDeep : StokeTheme.terracottaDeep)
                    Text(met ? "goal met" : "of goal")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
            }

            goalBar(fraction: min(Double(person.percent) / 100, 1), met: met)

            HStack(spacing: 14) {
                if person.streak >= 2 {
                    Label("\(person.streak) in a row", systemImage: "flame.fill")
                        .foregroundStyle(StokeTheme.terracottaDeep)
                }
                Label("\(person.litDays) of \(person.days) days", systemImage: "circle.fill")
                    .foregroundStyle(StokeTheme.inkMuted)
                Label("\(person.buildings)", systemImage: "hammer.fill")
                    .foregroundStyle(StokeTheme.sageDeep)
                    .accessibilityLabel("\(person.buildings) harbor builds")
            }
            .font(.caption.weight(.semibold))
            .labelStyle(.titleAndIcon)
        }
        .padding(16)
        .stokeSurface(cornerRadius: 20)
        .opacity(isCurrent ? 1 : 0.6)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isMe ? StokeTheme.emberTop.opacity(0.8) : .clear, lineWidth: 1.5)
        )
        .contextMenu {
            if !isMe {
                Button(role: .destructive) {
                    programStore.family.remove(id: person.id)
                } label: {
                    Label("Remove from family", systemImage: "person.badge.minus")
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func goalBar(fraction: Double, met: Bool) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(StokeTheme.paceTrack.opacity(0.5))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: met
                                ? [StokeTheme.sage, StokeTheme.sageDeep]
                                : [StokeTheme.emberTop, StokeTheme.terracotta],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: max(geo.size.width * fraction, fraction > 0 ? 8 : 0))
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }

    private func subtitle(for person: FamilySnapshot, isCurrent: Bool) -> String {
        if person.id == mine.id { return "Week \(person.weekNumber) · live" }
        if isCurrent {
            let sent = Date(timeIntervalSince1970: person.sentAt)
            return "Week \(person.weekNumber) · updated \(sent.formatted(.relative(presentation: .named)))"
        }
        let end = Date(timeIntervalSince1970: person.weekEnd)
        return "Last numbers · \(end.formatted(.dateTime.month(.abbreviated).day()))"
    }

    private func avatar(for person: FamilySnapshot) -> some View {
        ZStack {
            Circle().fill(avatarColor(for: person.id))
            Text(String(person.name.prefix(1)).uppercased())
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(.white)
        }
        .frame(width: 42, height: 42)
        .accessibilityHidden(true)
    }

    /// A steady colour per person, from their id. Deep enough that white initials stay readable.
    private func avatarColor(for id: String) -> Color {
        let palette: [Color] = [
            Color(red: 0.62, green: 0.30, blue: 0.20),
            Color(red: 0.28, green: 0.40, blue: 0.30),
            Color(red: 0.30, green: 0.36, blue: 0.55),
            Color(red: 0.52, green: 0.32, blue: 0.48),
            Color(red: 0.55, green: 0.40, blue: 0.16),
        ]
        let sum = id.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[sum % palette.count]
    }

    private func firstName(_ person: FamilySnapshot) -> String {
        person.id == mine.id ? "You" : String(person.name.split(separator: " ").first ?? Substring(person.name))
    }

    // MARK: - Inviting

    private var invitePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add family")
                .font(.headline)
                .foregroundStyle(StokeTheme.ink)
            HStack(spacing: 10) {
                if let url = FamilyLink.url(for: mine) {
                    ShareLink(
                        item: url,
                        subject: Text("My Stoke week"),
                        message: Text("I'm at \(mine.percent)% of my Stoke goal this week. Open this to add me to your family board:")
                    ) {
                        Label("Send my link", systemImage: "link")
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundStyle(.white)
                            .background(Capsule().fill(StokeTheme.buttonFill))
                    }
                }
                ShareProgressLink {
                    Label("Picture", systemImage: "photo")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundStyle(StokeTheme.terracottaDeep)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(StokeTheme.terracottaDeep.opacity(0.35), lineWidth: 1))
                }
            }

            HStack {
                Text("Link didn't open Stoke?")
                    .font(.footnote)
                    .foregroundStyle(StokeTheme.inkMuted)
                Spacer()
                PasteButton(payloadType: String.self) { strings in
                    guard let text = strings.first else { return }
                    Task { @MainActor in
                        if !programStore.family.receive(text: text) { pasteFailed = true }
                    }
                }
                .labelStyle(.titleOnly)
                .buttonBorderShape(.capsule)
                .tint(StokeTheme.buttonFill)
            }

        }
        .padding(18)
        .stokeSurface(cornerRadius: 20)
    }
}
