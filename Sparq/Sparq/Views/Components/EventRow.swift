import SwiftUI

/// Events under day headings, time first, the way a printed calendar reads.
struct EventDayList: View {
    let events: [CampusEventCard]
    let onOpen: (CampusEventCard) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 28) {
            ForEach(EventDay.group(events)) { day in
                VStack(alignment: .leading, spacing: 0) {
                    Text(day.title)
                        .font(SparqFont.poster(24))
                        .padding(.bottom, 6)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(day.events) { event in
                        EventRow(event: event) { onOpen(event) }
                    }
                }
            }
        }
    }
}

struct EventRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let event: CampusEventCard
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            Button(action: onOpen) {
                HStack(spacing: 14) {
                    EventFlyer(event: event, symbolScale: 0.5)
                        .frame(width: 62, height: 62)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(textSize.isAccessibilitySize ? nil : 2)
                        Text("\(event.startLabel) · \(event.location)")
                            .font(.subheadline)
                            .foregroundStyle(SparqTheme.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)

            SaveButton(event: event)
        }
    }
}

struct SaveButton: View {
    @EnvironmentObject private var viewModel: AppViewModel
    let event: CampusEventCard
    /// On a flyer the bookmark takes the flyer's ink.
    var onFlyer: Color?

    var body: some View {
        Button {
            Task { await viewModel.toggleSaved(event) }
        } label: {
            Image(systemName: event.isInterested ? "bookmark.fill" : "bookmark")
                .font(.title3)
                .foregroundStyle(onFlyer ?? (event.isInterested ? SparqTheme.accentSecondary : SparqTheme.accent))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: event.isInterested)
        .accessibilityLabel(event.isInterested ? "Remove \(event.title)" : "Save \(event.title)")
    }
}

struct EventDay: Identifiable {
    let id: Date
    let title: String
    let events: [CampusEventCard]

    static func group(_ events: [CampusEventCard], now: Date = Date(), calendar: Calendar = .campus) -> [EventDay] {
        let dated = Dictionary(grouping: events) { event in
            event.startTime.map { calendar.startOfDay(for: $0) } ?? .distantFuture
        }
        return dated.keys.sorted().map { day in
            EventDay(
                id: day,
                title: title(for: day, now: now, calendar: calendar),
                events: dated[day, default: []].sorted {
                    ($0.startTime ?? .distantFuture, $0.title) < ($1.startTime ?? .distantFuture, $1.title)
                }
            )
        }
    }

    static func title(for day: Date, now: Date = Date(), calendar: Calendar = .campus) -> String {
        if day == .distantFuture { return "Date to come" }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: day)).day ?? 0
        if days == 0 { return "Today" }
        if days == 1 { return "Tomorrow" }
        var style = Date.FormatStyle.dateTime.weekday(.wide).month(.abbreviated).day()
        style.timeZone = calendar.timeZone
        return day.formatted(style)
    }
}

extension CampusEventCard {
    /// "7 PM" or "7:30 PM", from the range the server already formatted.
    var startLabel: String {
        timeLabel.components(separatedBy: " to ").first ?? timeLabel
    }

    var dayLabel: String? {
        startTime.map { EventDay.title(for: $0) }
    }
}
