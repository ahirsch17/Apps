import SwiftUI

/// Browseable campus catalog by category / interest.
struct DiscoverTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedCategory: EventBrowseCategory = .all
    @State private var selectedInterestId: String?
    @State private var selectedEvent: CampusEventCard?
    @State private var searchText = ""

    private var events: [CampusEventCard] { viewModel.eventsData?.events ?? [] }
    private var interests: [Interest] { viewModel.eventsData?.interests ?? [] }

    private var filteredEvents: [CampusEventCard] {
        var list = events
        if let selectedInterestId {
            list = list.filter { $0.interestId == selectedInterestId }
        } else if selectedCategory != .all {
            list = list.filter { $0.category == selectedCategory.rawValue }
        }
        if !searchText.isEmpty {
            list = list.filter {
                $0.title.localizedCaseInsensitiveContains(searchText)
                    || $0.location.localizedCaseInsensitiveContains(searchText)
                    || $0.interestName.localizedCaseInsensitiveContains(searchText)
            }
        }
        return list
    }

    /// Only the filters that would show something.
    private var categories: [EventBrowseCategory] {
        EventBrowseCategory.allCases.filter { category in
            category == .all || events.contains { $0.category == category.rawValue }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    categoryChips
                    results
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 24)
            }
            .background(SparqTheme.screenBackground(colorScheme))
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Event, place or sport")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { interestMenu }
            }
            .task { await viewModel.loadEvents() }
            .refreshable { await viewModel.loadEvents() }
            .sheet(item: $selectedEvent) { EventDetailSheet(event: $0) }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories) { category in
                    let selected = selectedCategory == category && selectedInterestId == nil
                    Button {
                        selectedCategory = category
                        selectedInterestId = nil
                    } label: {
                        Text(category.label).sparqChip(selected: selected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var interestMenu: some View {
        Menu {
            Picker("Interest", selection: $selectedInterestId) {
                Text("Any interest").tag(String?.none)
                ForEach(interests) { interest in
                    Label(interest.name, systemImage: interest.icon).tag(String?.some(interest.id))
                }
            }
        } label: {
            Text(interests.first { $0.id == selectedInterestId }?.name ?? "Interests")
        }
    }

    @ViewBuilder
    private var results: some View {
        if filteredEvents.isEmpty {
            ContentUnavailableView {
                Label("Nothing found", systemImage: "magnifyingglass")
            } actions: {
                Button("Show all events") {
                    searchText = ""
                    selectedCategory = .all
                    selectedInterestId = nil
                }
            }
        } else {
            EventDayList(events: filteredEvents) { selectedEvent = $0 }
        }
    }
}

enum EventBrowseCategory: String, CaseIterable, Identifiable {
    case all
    case official
    case im
    case pickup
    case clubs
    case campus
    case popups
    case local

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "All"
        case .official: return "Official"
        case .im: return "IM leagues"
        case .pickup: return "Pickup"
        case .clubs: return "Clubs"
        case .campus: return "Campus"
        case .popups: return "Pop-ups"
        case .local: return "Local"
        }
    }
}
