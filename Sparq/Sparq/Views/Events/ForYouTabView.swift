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

    private var nextEvent: CampusEventCard? {
        forYouEvents.filter { $0.startTime != nil }.min { ($0.startTime!, $0.title) < ($1.startTime!, $1.title) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if forYouEvents.isEmpty {
                    ContentUnavailableView("No events yet", systemImage: "calendar")
                        .padding(.top, 80)
                } else {
                    VStack(alignment: .leading, spacing: 28) {
                        if let next = nextEvent {
                            FeaturedFlyer(event: next) { selectedEvent = next }
                                .overlay(alignment: .topLeading) {
                                    SaveButton(event: next, onFlyer: next.flyerColor.ink).padding(8)
                                }
                        }
                        EventDayList(events: forYouEvents.filter { $0.id != nextEvent?.id }) { selectedEvent = $0 }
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
