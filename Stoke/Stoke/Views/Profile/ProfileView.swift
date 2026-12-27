import SwiftData
import SwiftUI
import UIKit
import UserNotifications

struct ProfileView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \WeekHistoryRecord.endDate, order: .reverse) private var history: [WeekHistoryRecord]
    @Query(sort: \WeekRecapRecord.endDate, order: .reverse) private var recaps: [WeekRecapRecord]

    @State private var showSettings = false
    /// Months of weeks would bury everything under them.
    @State private var showAllWeeks = false
    private let recentWeeks = 4
    @State private var selectedWeekDetail: WeekHistoryDetailItem?
    @State private var shareName = ""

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
                weekProgressSections

                Section {
                    TextField("Your name on the picture", text: $shareName)
                        .textContentType(.givenName)
                        .autocorrectionDisabled()
                        .onSubmit { saveShareName() }
                    ShareProgressLink {
                        Label("Share my week", systemImage: "square.and.arrow.up")
                    }
                } footer: {
                    Text("Sends a picture of your week. Nothing else leaves your phone.")
                        .font(.footnote)
                        .foregroundStyle(StokeTheme.inkMuted)
                }
                .onAppear {
                    shareName = programStore.displayName
                }
                .onChange(of: shareName) { _, newValue in
                    let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    if trimmed == programStore.displayName { return }
                    if trimmed.isEmpty && programStore.displayName.isEmpty { return }
                    saveShareName()
                }

                achievementsSection

                Section {
                    Text(MedicalDisclaimer.text)
                        .font(.footnote)
                        .foregroundStyle(StokeTheme.inkMuted)
                }
            }
            .scrollContentBackground(.hidden)
            .tint(Logbook.sea)
            .background(StokeTheme.cream)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings") { showSettings = true }
                }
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

    private func saveShareName() {
        programStore.updateDisplayName(shareName)
    }

    @ViewBuilder
    private var weekProgressSections: some View {
        Section {
            Button {
                selectedWeekDetail = .current(programStore: programStore)
            } label: {
                currentWeekHistoryRow
            }
            .buttonStyle(.plain)
        } header: {
            Text("This week")
        } footer: {
            Text("Only the weekly total counts. Rest days are fine.")
                .font(.footnote)
                .foregroundStyle(StokeTheme.inkMuted)
        }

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
                Text("Past weeks")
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
            Text("Achievements")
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
    static let short = "Not medical advice. Ask your doctor if you have heart concerns."

    static let text =
        "Wellness app only. Heart-rate zones are estimates. Ask your doctor if you take heart medication or have a heart condition."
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

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Your name", text: $name)
                        .textContentType(.name)
                    Picker("Age", selection: $age) {
                        ForEach(18...99, id: \.self) { Text("\($0)").tag($0) }
                    }
                    Picker("Sex", selection: $gender) {
                        ForEach(UserGender.allCases) { Text($0.displayName).tag($0) }
                    }
                } header: {
                    Text("About you")
                } footer: {
                    Text("Age and sex are only used to estimate your max heart rate.")
                }

                Section {
                    LabeledContent("This week's goal", value: "\(programStore.periodTarget) pts")
                    Stepper(value: Binding(get: { programStore.weeklyTarget }, set: { programStore.updateWeeklyTarget($0) }),
                            in: WeekProgression.minimumTarget...WeekProgression.maximumTarget, step: 5) {
                        LabeledContent("Full week", value: "\(programStore.weeklyTarget) pts")
                    }
                } header: {
                    Text("Weekly goal")
                } footer: {
                    Text(programStore.goalMetThisWeek
                         ? "You've hit this week's goal, so a change starts next week."
                         : "Stoke keeps this just under your usual week, so an ordinary week makes it. Past it, there's a stretch goal.")
                }

                Section("Reminders") {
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
                }

                Section {
                    ForEach(programStore.zones.zoneDescriptions, id: \.name) { zone in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(zone.name).font(.body.weight(.medium))
                                Text("\(zone.range) bpm").font(.subheadline).foregroundStyle(StokeTheme.inkMuted)
                            }
                            Spacer()
                            Text(zone.points).font(.subheadline).foregroundStyle(StokeTheme.inkMuted)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    Text("Points by heart rate")
                } footer: {
                    Text(programStore.zones.intensityModelExplanation)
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
                    Text("Apple Health")
                }

                Section {
                    Button("Delete all Stoke data", role: .destructive) {
                        confirmDelete = true
                    }
                } header: {
                    Text("Your data")
                } footer: {
                    Text("Everything stays on this iPhone. Deleting clears Stoke's data; your heart rate stays in Apple Health.")
                }

                Section {
                    Text(MedicalDisclaimer.text)
                        .font(.footnote)
                }
            }
            .sheet(isPresented: $showSetupCheck) { SetupCheckView() }
            .confirmationDialog(
                "Delete all Stoke data?",
                isPresented: $confirmDelete,
                titleVisibility: .visible
            ) {
                Button("Delete everything", role: .destructive) {
                    deleted = true
                    programStore.deleteAllLocalData(modelContext: modelContext)
                    dismiss()
                }
            } message: {
                Text("This can't be undone.")
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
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
