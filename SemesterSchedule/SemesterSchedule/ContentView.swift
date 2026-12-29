import EventKit
import SwiftUI
import UIKit

struct ContentView: View {
    @State private var pastedText = ""
    @State private var events: [EditableScheduleEvent] = []
    @State private var semesterEnd = Calendar.current.date(byAdding: .month, value: 4, to: Date()) ?? Date()
    @State private var useCustomSemesterEnd = false
    @State private var parseOutcome: ParseOutcome = .none
    @State private var isImporting = false
    @State private var isReadingInput = false
    @State private var importNote: String?
    @State private var inputNote: String?
    @State private var inputSource: InputSource = .none
    @State private var showTextEditor = false
    @State private var destination: CalendarDestination = .apple
    @State private var calendars: [EKCalendar] = []
    @State private var selectedCalendarID: String?
    @State private var shareURL: URL?
    @State private var showShareSheet = false
    @State private var showFileImporter = false
    @State private var appeared = false
    @State private var parsePulse = false
    @State private var legalPage: ScheduleLegalPage?
    /// The end date each class had before a custom last day of term was chosen.
    @State private var originalEnds: [UUID: Date] = [:]
    @State private var scrollTarget: UUID?

    private let eventStore = EKEventStore()
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols
    private let parseFeedback = UIImpactFeedbackGenerator(style: .medium)
    private let importFeedback = UINotificationFeedbackGenerator()

    private var selectedEvents: [EditableScheduleEvent] {
        events.filter(\.isSelected)
    }

    private var selectedNeedingDays: Int {
        selectedEvents.filter(\.needsWeekdayPick).count
    }

    private var selectedImportable: [EditableScheduleEvent] {
        selectedEvents.filter(\.canAddToCalendar)
    }

    private var selectedCalendar: EKCalendar? {
        guard let id = selectedCalendarID else { return CalendarImportService.defaultCalendar(eventStore: eventStore) }
        return calendars.first { $0.calendarIdentifier == id } ?? CalendarImportService.defaultCalendar(eventStore: eventStore)
    }

    private var hasText: Bool {
        pastedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AtmosphereBackground()
                    .ignoresSafeArea()

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            header
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 8)

                            inputBlock
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 12)

                            if let inputNote {
                                Text(inputNote)
                                    .font(ScheduleTheme.font(14, .medium))
                                    .foregroundStyle(ScheduleTheme.amberText)
                                    .transition(.opacity)
                            }

                            if let importNote, events.isEmpty {
                                Text(importNote)
                                    .font(ScheduleTheme.font(14, .semibold))
                                    .foregroundStyle(ScheduleTheme.teal)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(ScheduleTheme.teal.opacity(0.10))
                                    )
                                    .transition(.opacity)
                            }

                            parseBanner
                                .scaleEffect(parsePulse ? 1.02 : 1)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: parsePulse)

                            if events.isEmpty == false {
                                WeekScheduleView(events: events) { id in
                                    if let i = events.firstIndex(where: { $0.id == id }) {
                                        events[i].isSelected.toggle()
                                    }
                                }
                                semesterRow
                                actionsRow
                                eventCards
                                    .transition(.asymmetric(
                                        insertion: .opacity.combined(with: .move(edge: .bottom)).combined(with: .offset(y: 12)),
                                        removal: .opacity
                                    ))
                            }

                            legalLinks
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: events.count)
                        .animation(.easeOut(duration: 0.2), value: inputNote)
                        .animation(.easeOut(duration: 0.2), value: importNote)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        if events.isEmpty == false {
                            stickyImportBar
                        }
                    }
                    .onChange(of: scrollTarget) { _, id in
                        guard let id else { return }
                        scrollTarget = nil
                        withAnimation { proxy.scrollTo(id, anchor: .center) }
                    }
                }

                // Keeps scrolled content from running under the clock.
                GeometryReader { geo in
                    AtmosphereBackground()
                        .ignoresSafeArea()
                        .mask(alignment: .top) {
                            Rectangle().frame(height: geo.safeAreaInsets.top).offset(y: -geo.safeAreaInsets.top)
                        }
                }
                .allowsHitTesting(false)

                if isReadingInput {
                    readingOverlay
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(ScheduleTheme.teal)
        .onAppear {
            parseFeedback.prepare()
            importFeedback.prepare()
            refreshCalendars()
            #if DEBUG
            if SampleSchedule.isOn, pastedText.isEmpty {
                pastedText = SampleSchedule.text
                inputSource = .paste
                parse()
            }
            #endif
            withAnimation(.easeOut(duration: 0.45)) { appeared = true }
        }
        .onChange(of: pastedText) { _, new in
            if new.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                events = []
                parseOutcome = .none
                inputSource = .none
            } else {
                importNote = nil
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareURL {
                ActivityView(activityItems: [shareURL])
            }
        }
        .sheet(item: $legalPage) { page in
            ScheduleLegalView(page: page)
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: ScheduleFileReader.supportedTypes,
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case let .success(urls):
                guard let url = urls.first else { return }
                Task { await loadFile(url) }
            case let .failure(error):
                inputNote = error.localizedDescription
            }
        }
    }

    private var header: some View {
        Image("Wordmark")
            .resizable()
            .scaledToFit()
            .frame(height: 42)
            .accessibilityLabel("Schedule")
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 14)
    }

    private var legalLinks: some View {
        HStack(spacing: 16) {
            Button("Privacy") { legalPage = .privacy }
            Button("Terms") { legalPage = .terms }
            Button("Support") { legalPage = .support }
        }
        .font(ScheduleTheme.font(13, .semibold))
        .foregroundStyle(ScheduleTheme.inkMuted)
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private var inputBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            if events.isEmpty {
                FillingWeek()
                    .frame(height: 250)
                    .padding(.vertical, 8)
            }

            if events.isEmpty {
                Button(action: pasteAndScan) {
                    Label("Paste my schedule", systemImage: "doc.on.clipboard.fill")
                        .font(ScheduleTheme.font(19, .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isReadingInput)
            } else {
                // Adding to the calendar is the main thing now, so this steps back.
                Button(action: pasteAndScan) { otherWay("Paste again", "doc.on.clipboard.fill") }
                    .buttonStyle(SoftButtonStyle())
                    .disabled(isReadingInput)
            }

            if events.isEmpty {
                Text("Copy it from your school's site first.")
                    .font(ScheduleTheme.font(14, .medium))
                    .foregroundStyle(ScheduleTheme.inkMuted)
                    .frame(maxWidth: .infinity)

                HStack(spacing: 10) {
                    Button { showFileImporter = true } label: { otherWay("From a file", "doc.fill") }
                    Button(action: addBlankClass) { otherWay("Add by hand", "plus") }
                }
                .buttonStyle(SoftButtonStyle())
            }

            DisclosureGroup(isExpanded: $showTextEditor) {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack(alignment: .topLeading) {
                        if hasText == false {
                            Text("BIO 101 MWF 9:00-9:50")
                                .font(ScheduleTheme.monoFont)
                                .foregroundStyle(ScheduleTheme.inkMuted.opacity(0.55))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 18)
                                .allowsHitTesting(false)
                        }

                        TextEditor(text: $pastedText)
                            .frame(minHeight: 140)
                            .font(ScheduleTheme.monoFont)
                            .scrollContentBackground(.hidden)
                            .padding(12)
                            .foregroundStyle(ScheduleTheme.ink)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(ScheduleTheme.surfaceSolid)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(ScheduleTheme.hairline, lineWidth: 1)
                    )

                    HStack(spacing: 10) {
                        if hasText == false {
                            Button("Use a sample") {
                                inputNote = nil
                                inputSource = .paste
                                pastedText = SampleSchedule.text
                                showTextEditor = false
                                parse()
                            }
                            .font(ScheduleTheme.font(14, .semibold))
                            .foregroundStyle(ScheduleTheme.teal)
                            .frame(minHeight: 44)
                        }
                        if hasText {
                            Button("Clear") {
                                withAnimation {
                                    pastedText = ""
                                    events = []
                                    parseOutcome = .none
                                    importNote = nil
                                    inputNote = nil
                                    inputSource = .none
                                }
                            }
                            .font(ScheduleTheme.font(14, .semibold))
                            .foregroundStyle(ScheduleTheme.inkMuted)
                        }

                        Spacer()

                        Button(action: parse) {
                            Text(events.isEmpty ? "Find classes" : "Find again")
                                .font(ScheduleTheme.font(15, .semibold))
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(hasText == false || isReadingInput)
                    }
                }
                .padding(.top, 8)
            } label: {
                Text(showTextEditor ? "Hide text" : (hasText ? "Edit the text" : "Type or paste text"))
                    .font(ScheduleTheme.font(14, .semibold))
                    .foregroundStyle(ScheduleTheme.inkMuted)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .tint(ScheduleTheme.teal)
        }
    }

    private func otherWay(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(ScheduleTheme.font(15, .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
    }

    private var readingOverlay: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)
                    .tint(ScheduleTheme.teal)
                Text(inputSource == .file ? "Reading file…" : "Working…")
                    .font(ScheduleTheme.font(15, .semibold))
                    .foregroundStyle(ScheduleTheme.ink)
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(ScheduleTheme.surfaceSolid)
                    .shadow(color: ScheduleTheme.ink.opacity(0.12), radius: 20, y: 8)
            )
        }
        .transition(.opacity)
    }

    @ViewBuilder
    private var parseBanner: some View {
        switch parseOutcome {
        case .none:
            EmptyView()
        case .empty:
            VStack(alignment: .leading, spacing: 10) {
                statusChip(
                    text: "No classes found in that text.",
                    tone: .warn
                )
                Button(action: addBlankClass) {
                    Label("Add a class by hand", systemImage: "plus")
                        .font(ScheduleTheme.font(15, .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(SoftButtonStyle())
            }
        case .found:
            let needs = events.filter(\.needsWeekdayPick).count
            let tba = events.filter(\.isTBA).count
            VStack(alignment: .leading, spacing: 6) {
                Text(parseSummaryLine(meetings: events.count, courses: ScheduleTextParser.distinctRegisteredCourseCount(in: events)))
                    .font(ScheduleTheme.font(15, .semibold))
                    .foregroundStyle(ScheduleTheme.ink)
                if needs > 0 {
                    Text(needs == 1 ? "1 still needs days" : "\(needs) still need days")
                        .font(ScheduleTheme.font(14, .medium))
                        .foregroundStyle(ScheduleTheme.amberText)
                }
                if tba > 0 {
                    Text("\(tba) with no set time, left out")
                        .font(ScheduleTheme.font(14, .regular))
                        .foregroundStyle(ScheduleTheme.inkMuted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(ScheduleTheme.teal.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(ScheduleTheme.teal.opacity(0.22), lineWidth: 1)
            )
        }
    }

    private var semesterRow: some View {
        HStack(spacing: 12) {
            Toggle(isOn: $useCustomSemesterEnd) {
                Text("Last day of term")
                    .font(ScheduleTheme.font(15, .medium))
                    .foregroundStyle(ScheduleTheme.ink)
            }
            .tint(ScheduleTheme.teal)
            .onChange(of: useCustomSemesterEnd) { _, on in
                if on {
                    if let latest = events.map(\.semesterEnd).max(), latest > Date() {
                        semesterEnd = latest
                    }
                    originalEnds = Dictionary(events.map { ($0.id, $0.semesterEnd) }, uniquingKeysWith: { a, _ in a })
                    applySemesterEnd()
                } else {
                    for i in events.indices {
                        if let end = originalEnds[events[i].id] { events[i].semesterEnd = end }
                    }
                    originalEnds = [:]
                }
            }
            .onChange(of: semesterEnd) { _, _ in
                if useCustomSemesterEnd { applySemesterEnd() }
            }

            if useCustomSemesterEnd {
                DatePicker("Last day of term", selection: $semesterEnd, in: Date()..., displayedComponents: .date)
                    .labelsHidden()
                    .colorMultiply(ScheduleTheme.teal)
            }
        }
        .padding(.vertical, 4)
    }

    /// Moves only the end date, so the term still starts where it did and edits stay.
    private func applySemesterEnd() {
        for i in events.indices {
            if originalEnds[events[i].id] == nil { originalEnds[events[i].id] = events[i].semesterEnd }
            events[i].semesterEnd = semesterEnd
        }
    }

    private var actionsRow: some View {
        HStack(spacing: 10) {
            Text("Classes")
                .font(ScheduleTheme.font(20, .bold))
                .foregroundStyle(ScheduleTheme.ink)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Button { addBlankClass() } label: { Text("Add").tapArea() }
            .font(ScheduleTheme.font(14, .semibold))
            .foregroundStyle(ScheduleTheme.teal)

            Button {
                for i in events.indices where events[i].isTBA == false {
                    events[i].isSelected = true
                }
            } label: { Text("All").tapArea() }
            .font(ScheduleTheme.font(14, .semibold))
            .foregroundStyle(ScheduleTheme.teal)

            Button {
                for i in events.indices { events[i].isSelected = false }
            } label: { Text("None").tapArea() }
            .font(ScheduleTheme.font(14, .semibold))
            .foregroundStyle(ScheduleTheme.inkMuted)
        }
    }

    private var eventCards: some View {
        VStack(spacing: 12) {
            ForEach(events) { ev in
                EventEditorRow(
                    event: binding(for: ev),
                    weekdaySymbols: weekdaySymbols,
                    onDelete: {
                        withAnimation {
                            events.removeAll { $0.id == ev.id }
                            if events.isEmpty { parseOutcome = .none }
                        }
                    }
                )
            }
        }
    }

    /// Looks the class up by id. A card can still be read while it animates away
    /// after the list is cleared, so it falls back to its last known value.
    private func binding(for event: EditableScheduleEvent) -> Binding<EditableScheduleEvent> {
        let id = event.id
        return Binding(
            get: { events.first { $0.id == id } ?? event },
            set: { new in
                guard let i = events.firstIndex(where: { $0.id == id }) else { return }
                events[i] = new
            }
        )
    }

    private var stickyImportBar: some View {
        VStack(spacing: 10) {
            if let importNote {
                Text(importNote)
                    .font(ScheduleTheme.font(14, .semibold))
                    .foregroundStyle(ScheduleTheme.teal)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 0) {
                ForEach(CalendarDestination.allCases) { dest in
                    let on = destination == dest
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                            destination = dest
                            importNote = nil
                        }
                    } label: {
                        Text(dest.title)
                            .font(ScheduleTheme.font(14, .semibold))
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .foregroundStyle(on ? Color.white : ScheduleTheme.ink)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(on ? ScheduleTheme.teal : Color.clear)
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(3)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(ScheduleTheme.mistDeep.opacity(0.55))
            )

            if destination.usesEventKit, calendars.isEmpty == false {
                Picker("Calendar", selection: Binding(
                    get: { selectedCalendarID ?? calendars.first?.calendarIdentifier ?? "" },
                    set: { selectedCalendarID = $0 }
                )) {
                    ForEach(calendars, id: \.calendarIdentifier) { cal in
                        Text(calendarLabel(cal)).tag(cal.calendarIdentifier)
                    }
                }
                .pickerStyle(.menu)
                .tint(ScheduleTheme.teal)
            }

            Button {
                Task { await importToCalendar() }
            } label: {
                Group {
                    if isImporting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(importTitle)
                            .font(ScheduleTheme.font(17, .bold))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(isImporting || selectedImportable.isEmpty || selectedNeedingDays > 0)
            .opacity(isImporting || selectedImportable.isEmpty || selectedNeedingDays > 0 ? 0.45 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            ScheduleTheme.cream
                .shadow(color: ScheduleTheme.ink.opacity(0.12), radius: 16, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private var importTitle: String {
        if selectedNeedingDays > 0 { return "Pick days first" }
        if selectedImportable.isEmpty { return "Pick a class" }
        switch destination {
        case .apple: return "Add to iPhone Calendar"
        case .google: return "Share calendar file"
        case .both: return "Add and share"
        }
    }

    private enum StatusTone { case warn, ok }

    private func statusChip(text: String, tone: StatusTone) -> some View {
        Text(text)
            .font(ScheduleTheme.font(14, .semibold))
            .foregroundStyle(tone == .warn ? ScheduleTheme.amberText : ScheduleTheme.teal)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill((tone == .warn ? ScheduleTheme.amber : ScheduleTheme.teal).opacity(0.12))
            )
    }

    private func calendarLabel(_ cal: EKCalendar) -> String {
        let source = cal.source.title
        if source.isEmpty { return cal.title }
        return "\(cal.title) (\(source))"
    }

    private func parseSummaryLine(meetings: Int, courses: Int?) -> String {
        let m = meetings == 1 ? "1 meeting" : "\(meetings) meetings"
        guard let c = courses, c != meetings else { return m }
        let cStr = c == 1 ? "1 class" : "\(c) classes"
        return "\(m) · \(cStr)"
    }

    private func addBlankClass() {
        importNote = nil
        let start = Date()
        let fallback = Calendar.current.date(byAdding: .month, value: 4, to: start) ?? start
        inputNote = nil
        let event = EditableScheduleEvent.blank(semesterStart: start, semesterEnd: useCustomSemesterEnd ? semesterEnd : fallback)
        if useCustomSemesterEnd { originalEnds[event.id] = fallback }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            events.append(event)
            parseOutcome = .found
        }
        scrollTarget = event.id
    }

    private func pasteAndScan() {
        inputNote = nil
        guard let s = UIPasteboard.general.string?
            .trimmingCharacters(in: .whitespacesAndNewlines),
            s.isEmpty == false
        else {
            inputNote = "Nothing copied yet. Copy your schedule first, or use a sample."
            withAnimation { showTextEditor = true }
            return
        }
        inputSource = .paste
        pastedText = s
        showTextEditor = false
        parse()
    }

    @MainActor
    private func loadFile(_ url: URL) async {
        inputNote = nil
        importNote = nil
        inputSource = .file
        isReadingInput = true
        defer { isReadingInput = false }

        do {
            let text = try await ScheduleFileReader.readText(from: url)
            pastedText = text
            parse()
            if events.isEmpty == false {
                showTextEditor = false
            } else {
                showTextEditor = true
                inputNote = "No classes found in that file. Check the text below."
            }
        } catch {
            inputNote = error.localizedDescription
            showTextEditor = true
        }
    }

    private func parse() {
        importNote = nil
        var parsed = ScheduleTextParser.parse(pastedText, defaultSemesterEnd: nil)
        if useCustomSemesterEnd {
            originalEnds = Dictionary(parsed.map { ($0.id, $0.semesterEnd) }, uniquingKeysWith: { a, _ in a })
            for i in parsed.indices { parsed[i].semesterEnd = semesterEnd }
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            events = parsed
        }

        if parsed.isEmpty {
            parseOutcome = .empty
            importFeedback.notificationOccurred(.warning)
        } else {
            parseOutcome = .found
            inputNote = nil
            parseFeedback.impactOccurred()
            parsePulse = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { parsePulse = false }
        }
    }

    private func refreshCalendars() {
        calendars = CalendarImportService.writableCalendars(eventStore: eventStore)
        if selectedCalendarID == nil {
            selectedCalendarID = CalendarImportService.defaultCalendar(eventStore: eventStore)?.calendarIdentifier
                ?? calendars.first?.calendarIdentifier
        }
    }

    @MainActor
    private func importToCalendar() async {
        importNote = nil
        isImporting = true
        defer { isImporting = false }

        let plans = CalendarEventPlanner.blueprints(from: selectedImportable)
        guard plans.isEmpty == false else {
            importFeedback.notificationOccurred(.warning)
            importNote = "No class meets before the last day of term."
            return
        }

        do {
            var saved = 0
            if destination.usesEventKit {
                let ok = try await CalendarImportService.requestAccess(eventStore: eventStore)
                guard ok else {
                    importFeedback.notificationOccurred(.error)
                    importNote = "Calendar access is off. Turn it on in Settings, or choose Share file."
                    return
                }
                refreshCalendars()
                saved = try CalendarImportService.save(
                    blueprints: plans,
                    eventStore: eventStore,
                    calendar: selectedCalendar
                )
            }

            if destination.usesICSShare {
                let url = try ICSCalendarExport.writeTemporaryFile(from: plans)
                shareURL = url
                showShareSheet = true
            }

            importFeedback.notificationOccurred(saved > 0 || destination.usesICSShare ? .success : .warning)
            if destination.usesEventKit {
                if saved > 0 {
                    let calName = selectedCalendar?.title ?? "Calendar"
                    importNote = destination.usesICSShare
                        ? "Added \(saved) to \(calName). Open the shared file in Google Calendar or Outlook."
                        : "Added \(saved) to \(calName)."
                    withAnimation {
                        events = []
                        parseOutcome = .none
                        pastedText = ""
                        inputSource = .none
                        showTextEditor = false
                    }
                } else if destination == .apple {
                    importNote = "Pick days for a class first"
                }
            } else {
                importNote = "Open the file in Google Calendar or Outlook."
            }
        } catch {
            importFeedback.notificationOccurred(.error)
            importNote = error.localizedDescription
        }
    }
}

private enum InputSource: Equatable {
    case none
    case paste
    case file

    var label: String {
        switch self {
        case .none: return ""
        case .paste: return "From paste"
        case .file: return "From file"
        }
    }
}

private enum ParseOutcome: Equatable {
    case none
    case empty
    case found
}

// MARK: - Atmosphere

private struct AtmosphereBackground: View {
    var body: some View {
        ZStack {
            ScheduleTheme.mist

            RadialGradient(
                colors: [ScheduleTheme.amber.opacity(0.16), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 320
            )

            RadialGradient(
                colors: [ScheduleTheme.teal.opacity(0.10), .clear],
                center: .bottomLeading,
                startRadius: 40,
                endRadius: 380
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(0.35),
                    Color.clear,
                    ScheduleTheme.teal.opacity(0.05),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

/// The app icon come to life: an empty week that fills with classes.
private struct FillingWeek: View {
    @State private var filled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Day, start and length as fractions of the day, and color.
    private let blocks: [(day: Int, top: CGFloat, height: CGFloat, color: Color)] = [
        (0, 0.06, 0.18, ScheduleTheme.cream), (0, 0.30, 0.18, ScheduleTheme.amber),
        (1, 0.36, 0.44, ScheduleTheme.tealBright),
        (2, 0.06, 0.18, ScheduleTheme.cream), (2, 0.30, 0.18, ScheduleTheme.amber), (2, 0.56, 0.22, ScheduleTheme.surfaceSolid),
        (3, 0.10, 0.34, ScheduleTheme.tealBright),
        (4, 0.06, 0.18, ScheduleTheme.cream), (4, 0.68, 0.18, ScheduleTheme.amber),
    ]

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                ForEach(Array("MTWTF".enumerated()), id: \.offset) { _, day in
                    Text(String(day))
                        .font(ScheduleTheme.font(14, .heavy))
                        .foregroundStyle(ScheduleTheme.cream.opacity(0.85))
                        .frame(maxWidth: .infinity)
                }
            }
            GeometryReader { geo in
                let column = geo.size.width / 5
                ForEach(0..<4, id: \.self) { line in
                    Rectangle().fill(.white.opacity(0.14)).frame(width: 1.5, height: geo.size.height)
                        .offset(x: column * CGFloat(line + 1))
                }
                ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(block.color)
                        .frame(width: column - 12, height: geo.size.height * block.height)
                        .offset(x: column * CGFloat(block.day) + 6, y: geo.size.height * block.top + (filled ? 0 : -24))
                        .opacity(filled ? 1 : 0)
                        .animation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.35).delay(0.25 + Double(index) * 0.07), value: filled)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(ScheduleTheme.teal))
        .onAppear { filled = true }
        .accessibilityHidden(true)
    }
}

// MARK: - Buttons

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.white)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(ScheduleTheme.teal)
                    .opacity(configuration.isPressed ? 0.88 : 1)
                    .scaleEffect(configuration.isPressed ? 0.985 : 1)
            )
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

private struct SoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(ScheduleTheme.ink)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(ScheduleTheme.surfaceSolid)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(ScheduleTheme.hairline, lineWidth: 1)
                    )
                    .opacity(configuration.isPressed ? 0.85 : 1)
                    .scaleEffect(configuration.isPressed ? 0.985 : 1)
            )
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Event row

private struct EventEditorRow: View {
    @Binding var event: EditableScheduleEvent
    let weekdaySymbols: [String]
    var onDelete: () -> Void

    private let weekdayOrder = [1, 2, 3, 4, 5, 6, 7]
    @State private var showDetailFields = false

    private var needsDays: Bool { event.needsWeekdayPick }
    private var accent: Color { ScheduleTheme.accent(for: event.title) }
    private var parseHint: String? {
        let lines = event.notes
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
        return lines.first { $0.hasPrefix("Graph:") }
    }

    private var crnLabel: String? {
        guard let range = event.notes.range(of: #"CRN\s*:?\s*(\d+)"#, options: .regularExpression) else { return nil }
        return String(event.notes[range]).replacingOccurrences(of: "CRN:", with: "CRN", options: .caseInsensitive)
    }

    private var instructorLines: [String] {
        event.notes
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { line in
                guard line.isEmpty == false else { return false }
                if line.uppercased().hasPrefix("CRN") { return false }
                if line.hasPrefix("Graph:") { return false }
                if let kind = event.sessionKind, line.caseInsensitiveCompare(kind) == .orderedSame { return false }
                return true
            }
    }

    private var startTimeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    bySettingHour: event.startHour,
                    minute: event.startMinute,
                    second: 0,
                    of: Date()
                ) ?? Date()
            },
            set: { newDate in
                let cal = Calendar.current
                event.startHour = cal.component(.hour, from: newDate)
                event.startMinute = cal.component(.minute, from: newDate)
            }
        )
    }

    private var endTimeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(
                    bySettingHour: event.endHour,
                    minute: event.endMinute,
                    second: 0,
                    of: Date()
                ) ?? Date()
            },
            set: { newDate in
                let cal = Calendar.current
                event.endHour = cal.component(.hour, from: newDate)
                event.endMinute = cal.component(.minute, from: newDate)
            }
        )
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(accent)
                .frame(width: 5)
                .padding(.vertical, 16)
                .padding(.leading, 10)

            VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
            Toggle(isOn: $event.isSelected) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title)
                        .font(ScheduleTheme.font(16, .semibold))
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(ScheduleTheme.ink)
                    if let crnLabel {
                        Text(crnLabel)
                            .font(ScheduleTheme.font(12, .medium))
                            .foregroundStyle(ScheduleTheme.inkMuted)
                    }
                }
            }
            .tint(ScheduleTheme.teal)
            .disabled(event.isTBA)

            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(ScheduleTheme.inkMuted)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(ScheduleTheme.mistDeep.opacity(0.55)))
                    .tapArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove class")
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(event.displayTimeRange())
                    .font(ScheduleTheme.font(14, .medium).monospacedDigit())
                    .foregroundStyle(ScheduleTheme.ink)
                Text(event.displaySemesterRange())
                    .font(ScheduleTheme.font(13, .regular))
                    .foregroundStyle(ScheduleTheme.inkMuted)
                if event.location.isEmpty == false {
                    Text(event.location)
                        .font(ScheduleTheme.font(13, .medium))
                        .foregroundStyle(ScheduleTheme.teal)
                }
                ForEach(instructorLines, id: \.self) { line in
                    Text(line)
                        .font(ScheduleTheme.font(13, .regular))
                        .foregroundStyle(ScheduleTheme.inkMuted)
                }
            }

            if let kind = event.sessionKind {
                Text(kind)
                    .font(ScheduleTheme.font(12, .bold))
                    .foregroundStyle(ScheduleTheme.inkMuted)
            }

            if let parseHint {
                Text(parseHint.replacingOccurrences(of: "Graph: ", with: ""))
                    .font(ScheduleTheme.font(13, .medium))
                    .foregroundStyle(ScheduleTheme.amberText)
            }

            if event.isTBA {
                Text("No set time, so it stays off your calendar.")
                    .font(ScheduleTheme.font(13, .medium))
                    .foregroundStyle(ScheduleTheme.amberText)
            } else {
                if needsDays {
                    Text("Tap the days this class meets")
                        .font(ScheduleTheme.font(13, .semibold))
                        .foregroundStyle(ScheduleTheme.amberText)
                }

                HStack(spacing: 6) {
                    ForEach(weekdayOrder, id: \.self) { wd in
                        let on = event.weekdays.contains(wd)
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                if on { event.weekdays.remove(wd) }
                                else { event.weekdays.insert(wd) }
                            }
                        } label: {
                            Text(shortSymbol(for: wd))
                                .font(ScheduleTheme.font(13, .bold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundStyle(on ? Color.white : ScheduleTheme.ink)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(on ? ScheduleTheme.teal : ScheduleTheme.mistDeep.opacity(0.65))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(
                                            needsDays && !on ? ScheduleTheme.amber.opacity(0.7) : Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Calendar.current.weekdaySymbols[wd - 1])
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }

            DisclosureGroup(isExpanded: $showDetailFields) {
                VStack(spacing: 10) {
                    TextField("Title", text: $event.title)
                    TextField("Location", text: $event.location)

                    if event.isTBA == false {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Starts")
                                    .font(ScheduleTheme.font(12, .semibold))
                                    .foregroundStyle(ScheduleTheme.inkMuted)
                                DatePicker("Starts", selection: startTimeBinding, displayedComponents: .hourAndMinute)
                                    .labelsHidden()
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ends")
                                    .font(ScheduleTheme.font(12, .semibold))
                                    .foregroundStyle(ScheduleTheme.inkMuted)
                                DatePicker("Ends", selection: endTimeBinding, displayedComponents: .hourAndMinute)
                                    .labelsHidden()
                            }
                        }
                    }
                }
                .font(ScheduleTheme.font(15, .regular))
                .padding(.top, 6)
            } label: {
                Text("Edit title, time, location")
                    .font(ScheduleTheme.font(14, .semibold))
                    .foregroundStyle(ScheduleTheme.inkMuted)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .tint(ScheduleTheme.teal)
            }
            .padding(.vertical, 16)
            .padding(.trailing, 16)
            .padding(.leading, 8)
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(ScheduleTheme.surfaceSolid)
                .shadow(color: ScheduleTheme.ink.opacity(0.04), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    needsDays || event.isTBA ? ScheduleTheme.amber.opacity(0.45) : ScheduleTheme.hairline,
                    lineWidth: needsDays || event.isTBA ? 1.5 : 1
                )
        )
        .onAppear {
            if needsDays || parseHint != nil {
                showDetailFields = true
            }
        }
    }

    private func shortSymbol(for weekday: Int) -> String {
        guard weekday >= 1, weekday <= weekdaySymbols.count else { return "?" }
        return String(weekdaySymbols[weekday - 1].prefix(1))
    }
}

private extension View {
    /// Text alone is a small target, so the space around it counts too.
    func tapArea() -> some View { frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
}

private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// Made-up classes anyone can try. In debug builds, -SampleSchedule opens on them for screenshots.
enum SampleSchedule {
    #if DEBUG
    static let isOn = ProcessInfo.processInfo.arguments.contains("-SampleSchedule")
    #endif
    static let text = """
    31021 BIO 2100 Biology 9:00 AM - 10:15 AM MWF HARB 104
    31022 MATH 2200 Calculus 10:30 AM - 11:45 AM MWF CEDR 210
    31023 ART 1500 Painting 9:00 AM - 10:30 AM TR PINE 012
    31024 HIST 1300 History 12:00 PM - 1:15 PM MWF OAKH 305
    31025 CS 2400 Robotics 11:00 AM - 12:30 PM TR LANT 118
    31026 BIO 2101 Ecology 1:00 PM - 2:30 PM TR HARB 220
    """
}

#Preview {
    ContentView()
}
