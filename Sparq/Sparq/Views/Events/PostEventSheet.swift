import SwiftUI

/// Post a pickup game, hangout or club event.
struct PostEventSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var draft = EventDraft(startTime: PostEventSheet.nextEvening())
    @State private var problem: String?
    @State private var isPosting = false

    private var interests: [Interest] { viewModel.eventsData?.interests ?? [] }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What's happening?", text: $draft.title)
                    TextField("Where?", text: $draft.location)
                    DatePicker("When", selection: $draft.startTime, in: Date()...)
                }

                Section {
                    Picker("Interest", selection: $draft.interestId) {
                        Text("Choose").tag("")
                        ForEach(interests) { Text($0.name).tag($0.id) }
                    }
                    Picker("Posted by", selection: $draft.category) {
                        Text("Me").tag(EventBrowseCategory.popups.rawValue)
                        Text("My club").tag(EventBrowseCategory.clubs.rawValue)
                    }
                    TextField("Anything else? Open spots, rides, what to bring", text: $draft.details, axis: .vertical)
                        .lineLimit(3...6)
                }

                if let problem {
                    Section {
                        Text(problem).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") { submit() }
                        .fontWeight(.semibold)
                        .disabled(!draft.isComplete || isPosting)
                }
            }
        }
    }

    private func submit() {
        isPosting = true
        Task {
            problem = await viewModel.post(draft)
            isPosting = false
            if problem == nil { dismiss() }
        }
    }

    /// Most things people post happen after class.
    private static func nextEvening() -> Date {
        Calendar.current.nextDate(after: Date(), matching: DateComponents(hour: 18, minute: 0), matchingPolicy: .nextTime) ?? Date()
    }
}
