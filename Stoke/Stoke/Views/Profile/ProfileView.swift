import SwiftData
import SwiftUI
import UIKit
import UserNotifications

struct ProfileView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \WeekHistoryRecord.endDate, order: .reverse) private var history: [WeekHistoryRecord]
    @Query(sort: \WeekRecapRecord.endDate, order: .reverse) private var recaps: [WeekRecapRecord]

    @State private var showSettings = false
    /// Months of weeks would bury everything under them.
    @State private var showAllWeeks = false
    private let recentWeeks = 2
    @State private var selectedWeekDetail: WeekHistoryDetailItem?

    private var attemptNumbers: [Date: Int] {
        WeekHistoryFormatting.attemptNumbers(for: history)
    }

    private var lifetimePoints: Double {
        history.reduce(0) { $0 + $1.pointsEarned } + programStore.weekPoints
    }

    private var weeksCompleted: Int {
        history.filter(\.metTarget).count
    }

    private var milestones: [MilestoneBadge] {
        GamificationEngine.milestones(
            badgesEarned: programStore.badgesEarned,
            consecutiveWeeksMet: programStore.consecutiveWeeksMet,
            bestWeekStreak: programStore.bestWeekStreak,
            lifetimePoints: lifetimePoints,
            weeksCompleted: weeksCompleted
        )
    }

    var body: some View {
        NavigationStack {
            List {
              Group {
                currentWeekSection

                Section {
                    Button("Settings") { showSettings = true }
                    ShareProgressLink {
                        Label("Share my week", systemImage: "square.and.arrow.up")
                    }
                }

                achievementsSection

                pastWeeksSection

                Section {
                    ForEach(LegalDocument.allCases) { document in
                        NavigationLink(document.title) { LegalDocumentView(document: document) }
                    }
                } header: {
                    ListHeading("About")
                } footer: {
                    Text(MedicalDisclaimer.short)
                        .font(Logbook.text(13))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
              }
              .islandRows()
            }
            .islandList("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(item: $selectedWeekDetail) { item in
                WeekHistoryDetailSheet(item: item)
                    .presentationBackground(StokeTheme.cream)
            }
        }
    }

    @ViewBuilder
    private var currentWeekSection: some View {
        Section {
            Button {
                selectedWeekDetail = .current(programStore: programStore)
            } label: {
                currentWeekHistoryRow
            }
            .buttonStyle(.plain)
        } header: {
            ListHeading("This week")
        }
    }

    @ViewBuilder
    private var pastWeeksSection: some View {
        if !history.isEmpty {
            Section {
                ForEach(showAllWeeks ? history : Array(history.prefix(recentWeeks))) { record in
                    Button {
                        let endDay = Calendar.current.startOfDay(for: record.endDate)
                        let attempt = attemptNumbers[endDay] ?? 1
                        selectedWeekDetail = .archived(
                            record: record,
                            recaps: recaps,
                            attempt: attempt,
                            showAttempt: WeekHistoryFormatting.showsAttemptLabel(
                                for: record.weekNumber,
                                records: history
                            )
                        )
                    } label: {
                        archivedWeekHistoryRow(record: record)
                    }
                    .buttonStyle(.plain)
                }
                if !showAllWeeks, history.count > recentWeeks {
                    Button("Show all \(history.count) weeks") { withAnimation { showAllWeeks = true } }
                }
            } header: {
                ListHeading("Past weeks")
            }
        }
    }

    @ViewBuilder
    private var achievementsSection: some View {
        Section {
            StreakSummaryView(
                consecutiveWeeks: programStore.consecutiveWeeksMet,
                bestStreak: programStore.bestWeekStreak
            )

            BadgeCabinetView(
                badgesEarned: programStore.badgesEarned,
                currentBadgeIndex: programStore.badgesEarned + 1,
                tilesCompleted: programStore.badgeTilesCompleted,
                tilesRequired: programStore.badgeTilesRequired
            )

            MilestoneBadgesRow(milestones: milestones)
        } header: {
            ListHeading("Achievements")
        }
    }

    private var currentWeekHistoryRow: some View {
        let period = programStore.currentPeriod
        return WeekHistoryRowView(
            dateRange: WeekHistoryFormatting.dateRange(start: period.start, end: period.end),
            weekTitle: WeekHistoryFormatting.weekTitle(
                weekNumber: programStore.weekNumber,
                attempt: 1,
                showAttempt: false
            ),
            isShortWeek: period.dayCount < 7,
            target: programStore.periodTarget,
            earned: programStore.weekPoints,
            inProgress: true,
            met: nil
        )
    }

    private func archivedWeekHistoryRow(record: WeekHistoryRecord) -> some View {
        let endDay = Calendar.current.startOfDay(for: record.endDate)
        let attempt = attemptNumbers[endDay] ?? 1

        return WeekHistoryRowView(
            dateRange: WeekHistoryFormatting.dateRange(start: record.startDate, end: record.endDate),
            weekTitle: WeekHistoryFormatting.weekTitle(
                weekNumber: record.weekNumber,
                attempt: attempt,
                showAttempt: WeekHistoryFormatting.showsAttemptLabel(for: record.weekNumber, records: history)
            ),
            isShortWeek: record.dayCount < 7,
            target: record.periodTarget,
            earned: record.pointsEarned,
            inProgress: false,
            met: record.metTarget
        )
    }
}

enum MedicalDisclaimer {
    static let short = "Stoke is not medical advice. Check with a doctor before starting a new exercise program."

    static let text =
        "Stoke is not medical advice. Check with a doctor before starting a new exercise program. Heart-rate zones are estimates. Stop and seek care if you feel unwell."
}

struct SettingsView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var modelContext
    @State private var confirmDelete = false
    @State private var deleted = false
    @State private var healthReport: String?
    @State private var showSetupCheck = false

    @State private var age: Int = 60
    @State private var gender: UserGender = .woman
    @State private var name: String = ""
    @State private var reminderStatus: UNAuthorizationStatus = .notDetermined

    private static var version: String {
        let info = Bundle.main.infoDictionary
        return "Stoke \(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))"
    }

    var body: some View {
        NavigationStack {
            Form {
              Group {
                Section {
                    TextField("Your name", text: $name)
                        .textContentType(.name)
                    Picker("Age", selection: $age) {
                        ForEach(StokeLegal.ages, id: \.self) { Text("\($0)").tag($0) }
                    }
                    Picker("Sex", selection: $gender) {
                        ForEach(UserGender.allCases) { Text($0.displayName).tag($0) }
                    }
                } header: {
                    ListHeading("About you")
                } footer: {
                    Text("Used for heart-rate zones. \(StokeLegal.ageRequirement)")
                        .font(Logbook.text(13))
                        .foregroundStyle(Logbook.inkSoft)
                }

                Section {
                    LabeledContent("This week's goal", value: "\(programStore.periodTarget) pts")
                    Stepper(value: Binding(get: { programStore.weeklyTarget }, set: { programStore.updateWeeklyTarget($0) }),
                            in: WeekProgression.minimumTarget...WeekProgression.maximumTarget, step: 5) {
                        LabeledContent("Full week", value: "\(programStore.weeklyTarget) pts")
                    }
                } header: {
                    ListHeading("Weekly goal")
                } footer: {
                    Text(programStore.goalMetThisWeek ? "A change starts next week." : "An ordinary week can meet this.")
                        .font(Logbook.text(13))
                        .foregroundStyle(Logbook.inkSoft)
                }

                Section {
                    switch reminderStatus {
                    case .authorized, .provisional, .ephemeral:
                        Label("Reminders on", systemImage: "bell.fill")
                            .foregroundStyle(StokeTheme.sageDeep)
                    case .denied:
                        Button("Turn on in iPhone Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                    default:
                        Button("Turn on reminders") {
                            Task {
                                await PaceNudgeService.shared.requestAuthorizationIfNeeded()
                                reminderStatus = await PaceNudgeService.shared.authorizationStatus()
                            }
                        }
                    }
                } header: {
                    ListHeading("Reminders")
                } footer: {
                    Text("At most one a day, and only when you're behind.")
                        .font(Logbook.text(13))
                        .foregroundStyle(Logbook.inkSoft)
                }

                Section {
                    ForEach(programStore.zones.zoneDescriptions, id: \.name) { zone in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(zone.name).font(Logbook.heading(18))
                                Text("\(zone.range) bpm").font(Logbook.text(15)).foregroundStyle(StokeTheme.inkMuted)
                            }
                            Spacer()
                            Text(zone.points).font(Logbook.text(15)).foregroundStyle(StokeTheme.inkMuted)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    ListHeading("Points by heart rate")
                }

                Section {
                    Button("Check my setup") { showSetupCheck = true }
                    if let refreshed = programStore.lastRefreshed {
                        LabeledContent("Last read", value: refreshed.formatted(date: .omitted, time: .shortened))
                    }
                    #if DEBUG
                    LabeledContent("Heart rate readings", value: "\(programStore.lastRefreshHeartRateSampleCount)")
                    Button("Apple Health report") {
                        Task { healthReport = await HealthKitService.shared.diagnose() }
                    }
                    if let healthReport {
                        Text(healthReport).font(.caption).textSelection(.enabled)
                    }
                    #endif
                } header: {
                    ListHeading("Apple Health")
                }

                Section {
                    ForEach(LegalDocument.allCases) { document in
                        NavigationLink(document.title) { LegalDocumentView(document: document) }
                    }
                    NavigationLink("Credits") { CreditsView() }
                    Link("Support", destination: StokeLegal.supportURL)
                    Link("Privacy Policy online", destination: StokeLegal.privacyURL)
                } header: {
                    ListHeading("About Stoke")
                } footer: {
                    Text(Self.version)
                        .font(Logbook.text(13))
                        .foregroundStyle(Logbook.inkSoft)
                }

                Section {
                    Button("Delete all Stoke data", role: .destructive) {
                        confirmDelete = true
                    }
                } header: {
                    ListHeading("Your data")
                } footer: {
                    Text("Stays on this iPhone. Heart rate stays in Apple Health.")
                        .font(Logbook.text(13))
                        .foregroundStyle(Logbook.inkSoft)
                }
              }
              .islandRows()
            }
            .sheet(isPresented: $showSetupCheck) { SetupCheckView() }
            .confirmationDialog(
                "Delete all Stoke data?",
                isPresented: $confirmDelete,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) {
                    deleted = true
                    WatchLiveLink.shared.eraseProfile()
                    BluetoothHeartRateMonitor.shared.forget()
                    programStore.deleteAllLocalData(modelContext: modelContext)
                    dismiss()
                }
            } message: {
                Text("This can't be undone.")
            }
            .islandList("Settings")
            .toolbar {
                // Everything here saves as it changes.
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .tint(Logbook.sea)
            .onAppear {
                age = programStore.age
                gender = programStore.gender
                name = programStore.displayName
            }
            .onDisappear {
                guard !deleted else { return }
                programStore.updateProfile(age: age, gender: gender, displayName: name)
            }
            .task {
                reminderStatus = await PaceNudgeService.shared.authorizationStatus()
            }
        }
    }
}
