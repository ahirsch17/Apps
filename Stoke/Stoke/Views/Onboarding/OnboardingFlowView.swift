import SwiftData
import SwiftUI
import UIKit

struct OnboardingFlowView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL

    @State private var step = 0
    @State private var introBeat = 0
    @State private var firstName = ""
    @State private var age = 35
    @State private var gender: UserGender = .woman
    @State private var pickedGender = false
    @State private var activity: ActivityLevel = .sedentary
    @State private var isCalibrating = false
    @State private var fullWeeklyGoal = 52
    @State private var thisWeekGoal = 52
    @State private var usedHealthData = false
    @State private var healthNotice: String?
    @State private var errorMessage: String?
    @State private var healthProblem: HealthProblem?
    @State private var showSetupCheck = false
    @State private var isFinishingOnboarding = false

    private var prospectivePeriod: WeekPeriod {
        WeekPeriod.current(onboardingDate: Date())
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressBar

                // Not a swipeable pager: swiping could skip a question that has to be answered.
                Group {
                    switch step {
                    case 0: welcomeStep
                    case 1: ageStep
                    case 2: genderStep
                    case 3: activityStep
                    case 4: healthStep
                    default: readyStep
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.25), value: step)
            }
            .background(PaperBackground())
            .preferredColorScheme(.light)
            .navigationBarHidden(true)
            .sheet(isPresented: $showSetupCheck) { SetupCheckView() }
        }
    }

    /// The three opening pages count too, so the bar moves on every tap.
    private var page: Int { step == 0 ? introBeat : step + StokeIntroView.beatCount - 1 }
    private var pageCount: Int { StokeIntroView.beatCount + 5 }

    private var progressBar: some View {
        HStack(spacing: 12) {
            Button { goBack() } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Logbook.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Back")
            .opacity(page == 0 ? 0 : 1)
            .disabled(page == 0 || isCalibrating || isFinishingOnboarding)

            HStack(spacing: 4) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Capsule()
                        .fill(index <= page ? Logbook.seafoam : Logbook.inkFaint)
                        .frame(height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Page \(page + 1) of \(pageCount)")

            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .animation(.easeInOut, value: page)
    }

    private func goBack() {
        if step == 0 { introBeat -= 1 } else { step -= 1 }
    }

    private var welcomeStep: some View {
        StokeIntroView(beat: $introBeat) { step = 1 }
    }

    private var ageStep: some View {
        onboardingPage(
            title: "Your age",
            subtitle: nil
        ) {
            Picker("Age", selection: $age) {
                ForEach(18...99, id: \.self) { value in
                    Text("\(value)")
                        .foregroundStyle(StokeTheme.ink)
                        .tag(value)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 168)
            .readableWheelPickerChrome()
        } footer: {
            primaryButton("Continue") { step = 2 }
        }
    }

    private var genderStep: some View {
        onboardingPage(
            title: "Sex",
            subtitle: "Used only to estimate your max heart rate."
        ) {
            VStack(spacing: 0) {
                ForEach(UserGender.allCases) { option in
                    selectionRow(option.displayName, selected: pickedGender && gender == option) {
                        gender = option
                        pickedGender = true
                    }
                }
            }
        } footer: {
            primaryButton("Continue") { step = 3 }
                .disabled(!pickedGender)
                .opacity(pickedGender ? 1 : 0.45)
        }
    }

    private var activityStep: some View {
        onboardingPage(
            title: "What fits you lately?",
            subtitle: "Pick the closest. Stoke adjusts as you go."
        ) {
            VStack(spacing: 0) {
                ForEach(ActivityLevel.allCases) { level in
                    selectionRow(level.displayName, detail: level.detail, selected: activity == level) {
                        activity = level
                    }
                }
            }
        } footer: {
            primaryButton("Continue") { step = 4 }
        }
    }

    private var healthStep: some View {
        onboardingPage(
            title: "Apple Health",
            subtitle: "Tap Turn On All when asked. Garmin, Whoop and other bands work too if they save to Health."
        ) {
            VStack(alignment: .leading, spacing: 6) {
                Label { Text("Heart rate") } icon: { InkIconView(.heart, size: 18, color: Logbook.signal) }
                Label { Text("Workouts") } icon: { InkIconView(.intervals, size: 18, color: Logbook.ink) }
                Label { Text("Steps and stairs") } icon: { InkIconView(.longEasy, size: 18, color: Logbook.ink) }
            }
            .font(Logbook.text(15, .medium))
            .foregroundStyle(StokeTheme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
            .overlay(alignment: .top) { InkRule() }
            .overlay(alignment: .bottom) { InkRule() }

            Text(MedicalDisclaimer.short)
                .font(Logbook.text(14))
                .foregroundStyle(StokeTheme.inkMuted)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let healthProblem {
                HealthAccessHelpCard(problem: healthProblem, onCheckAgain: {
                    Task { await connectHealth() }
                })
                Button("Continue without heart rate") {
                    self.healthProblem = nil
                    step = 5
                }
                .font(.subheadline)
                .foregroundStyle(StokeTheme.inkMuted)
            } else if let errorMessage {
                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                .font(.subheadline)
                .padding(.top, 4)
            }
        } footer: {
            if healthProblem == nil {
                primaryButton(isCalibrating ? "Connecting…" : "Allow Apple Health") {
                    Task { await connectHealth() }
                }
                .disabled(isCalibrating)
            }
        }
    }

    private var readyStep: some View {
        onboardingPage(
            title: "Week 1",
            subtitle: readySubtitle
        ) {
            VStack(spacing: 8) {
                Text("\(thisWeekGoal)")
                    .font(Logbook.display(64))
                    .foregroundStyle(Logbook.ink)
                Text(prospectivePeriod.dayCount < 7 ? "points by Saturday" : "points this week")
                    .font(Logbook.text(20))
                    .foregroundStyle(StokeTheme.inkMuted)
                if prospectivePeriod.dayCount < 7 {
                    Text("Your first full week starts Sunday.")
                        .font(Logbook.text(16))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
            }
            .padding(.vertical, 8)

            VStack(alignment: .leading, spacing: 6) {
                Text("Your first name")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(StokeTheme.ink)
                TextField("First name", text: $firstName)
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .font(Logbook.heading(20))
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) { InkRule(color: Logbook.ink.opacity(0.6)) }
                Text("Optional. Shows on pictures you share.")
                    .font(Logbook.text(14))
                    .foregroundStyle(StokeTheme.inkMuted)
            }

            Text("Next, Stoke asks to send reminders. At most one a day, only when you're behind.")
                .font(Logbook.text(14))
                .foregroundStyle(StokeTheme.inkMuted)
                .multilineTextAlignment(.center)

        } footer: {
            primaryButton(isFinishingOnboarding ? "Opening…" : "Start") {
                Task { await finishOnboarding() }
            }
            .disabled(isFinishingOnboarding)

            Button("Test that my Watch is recording") { showSetupCheck = true }
                .buttonStyle(LogbookButtonStyle(kind: .text))
        }
    }

    private var readySubtitle: String? {
        if let healthNotice {
            return healthNotice
        }
        if usedHealthData {
            return "From Apple Health."
        }
        return nil
    }

    private func onboardingPage<Content: View, Footer: View>(
        title: String,
        subtitle: String?,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) -> some View {
        ScrollView {
        VStack(spacing: 22) {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(Logbook.display(36))
                    .foregroundStyle(Logbook.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle {
                    Text(subtitle)
                        .font(Logbook.text(16))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 26)
            .padding(.top, 24)

            content()
                .padding(.horizontal, 24)
        }
        .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Same place on every page, so the thumb never has to look for it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) { footer() }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .background(Logbook.paper)
        }
    }

    private func selectionRow(
        _ title: String,
        detail: String? = nil,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(Logbook.heading(19))
                        .foregroundStyle(StokeTheme.ink)
                        .multilineTextAlignment(.leading)
                    if let detail {
                        Text(detail)
                            .font(Logbook.text(14))
                            .foregroundStyle(StokeTheme.inkMuted)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                ZStack {
                    Circle().stroke(Logbook.ink.opacity(selected ? 1 : 0.35), lineWidth: 1.2)
                    if selected {
                        InkIconView(.check, size: 16, color: Logbook.ink, weight: 1.8)
                    }
                }
                .frame(width: 26, height: 26)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .background(selected ? Logbook.paperDeep : Color.clear)
            .overlay(alignment: .bottom) { InkRule() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(LogbookButtonStyle(kind: .signal))
        .padding(.top, 8)
    }

    private func finishOnboarding() async {
        isFinishingOnboarding = true
        defer { isFinishingOnboarding = false }

        let trimmedName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        programStore.completeOnboarding(
            age: age,
            gender: gender,
            activity: activity,
            weeklyTarget: fullWeeklyGoal,
            displayName: trimmedName.isEmpty ? nil : trimmedName
        )
        await PaceNudgeService.shared.requestAuthorizationIfNeeded()
        await programStore.refresh(modelContext: modelContext)
    }

    private func applyCalibration(history: [Date: Double], assessment: HealthDataAssessment) {
        healthNotice = assessment.onboardingNotice
        usedHealthData = assessment.isReliable
        fullWeeklyGoal = OnboardingCalibrator.suggestedWeeklyTarget(
            age: age,
            activityLevel: activity,
            healthDailyAverages: Array(history.values),
            healthDataReliable: assessment.isReliable
        )
        thisWeekGoal = ProgramStore.periodTarget(for: prospectivePeriod, weeklyTarget: fullWeeklyGoal, week: 1)
    }

    private func connectHealth() async {
        isCalibrating = true
        errorMessage = nil
        defer { isCalibrating = false }

        do {
            try await HealthKitService.shared.requestAuthorization()
            let resting = try? await HealthKitService.shared.medianRestingHeartRateBpm()
            let zones = HeartRateZones.compute(age: age, gender: gender, restingHeartRate: resting)
            let history = try await HealthKitService.shared.dailyPointsHistory(days: 14, zones: zones)
            let assessment = HealthDataAssessment.analyze(dailyPoints: history, daysQueried: 14)
            applyCalibration(history: history, assessment: assessment)
            healthProblem = await HealthKitService.shared.heartRateProblem()
            if healthProblem == nil { step = 5 }
        } catch {
            let desc = error.localizedDescription.isEmpty ? "Could not reach Apple Health." : error.localizedDescription
            errorMessage =
                "\(desc) If you tapped Don't Allow, open Settings, Health, Apps, Stoke, and turn on Heart Rate."
        }
    }
}
