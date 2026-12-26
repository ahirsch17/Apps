import SwiftUI

/// Everything the student saved.
struct MyWeekTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    var onBrowse: () -> Void = {}

    @State private var selectedEvent: CampusEventCard?

    private var saved: [CampusEventCard] {
        (viewModel.eventsData?.events ?? []).filter(\.isInterested)
    }

    var body: some View {
        NavigationStack {
            Group {
                if saved.isEmpty {
                    ContentUnavailableView {
                        Label("Nothing saved yet", systemImage: "bookmark")
                    } description: {
                        Text("Events you save show up here.")
                    } actions: {
                        Button("Find events", action: onBrowse)
                            .buttonStyle(SparqPrimaryButtonStyle())
                            .frame(maxWidth: 220)
                    }
                } else {
                    ScrollView {
                        EventDayList(events: saved) { selectedEvent = $0 }
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 24)
                    }
                }
            }
            .background(SparqTheme.screenBackground(colorScheme))
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.large)
            .task { await viewModel.loadEvents() }
            .refreshable { await viewModel.loadEvents() }
            .sheet(item: $selectedEvent) { EventDetailSheet(event: $0) }
        }
    }
}
