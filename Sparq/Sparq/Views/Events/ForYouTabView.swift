import SwiftUI

/// What's coming up that matches the student's interests.
struct ForYouTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    var onSeeAll: () -> Void = {}

    @State private var selectedEvent: CampusEventCard?

    private var forYouEvents: [CampusEventCard] {
        let events = viewModel.eventsData?.events ?? []
        let matched = events.filter { viewModel.isEventForMyInterests($0) }
        return matched.isEmpty ? events : matched
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if forYouEvents.isEmpty {
                    ContentUnavailableView("No events yet", systemImage: "calendar")
                        .padding(.top, 80)
                } else {
                    VStack(alignment: .leading, spacing: 28) {
                        EventDayList(events: forYouEvents) { selectedEvent = $0 }
                        Button("See all campus events", action: onSeeAll)
                            .buttonStyle(SparqSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .background(SparqTheme.screenBackground(colorScheme))
            .navigationTitle("For you")
            .navigationBarTitleDisplayMode(.large)
            .task { await viewModel.loadEvents() }
            .refreshable { await viewModel.loadEvents() }
            .sheet(item: $selectedEvent) { EventDetailSheet(event: $0) }
        }
    }
}
