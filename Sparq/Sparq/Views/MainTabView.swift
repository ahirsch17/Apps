import SwiftUI

enum SparqTab: Hashable {
    case forYou, discover, myWeek, friends
}

struct MainTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var tab: SparqTab = .forYou
    @State private var showPost = false

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .forYou: ForYouTabView(onSeeAll: { tab = .discover })
                case .discover: DiscoverTabView()
                case .myWeek: MyWeekTabView(onBrowse: { tab = .forYou })
                case .friends: MessagesTabView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomBar
        }
        .background(SparqTheme.screenBackground(colorScheme).ignoresSafeArea())
        .sheet(isPresented: $showPost) {
            PostEventSheet()
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tabButton(.forYou, icon: "calendar", label: "For you")
            tabButton(.discover, icon: "magnifyingglass", label: "Discover")
            centerAction
            tabButton(.myWeek, icon: "bookmark", label: "Saved")
            tabButton(.friends, icon: "person.2", label: "Friends", badge: viewModel.notificationCount)
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .padding(.bottom, 2)
        // Like the system tab bar: labels stay put, and holding one shows it large.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .background(SparqTheme.surface(colorScheme).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Divider() }
    }

    private func tabButton(_ value: SparqTab, icon: String, label: String, badge: Int = 0) -> some View {
        Button {
            tab = value
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .symbolVariant(tab == value ? .fill : .none)
                    .font(.system(size: 21))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Circle()
                                .fill(SparqTheme.alert)
                                .frame(width: 9, height: 9)
                                .offset(x: 5, y: -2)
                        }
                    }
                Text(label)
                    .font(.caption.weight(tab == value ? .semibold : .regular))
            }
            .foregroundStyle(tab == value ? SparqTheme.accent : SparqTheme.muted)
            .frame(minHeight: 48)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(tab == value ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Label(label, systemImage: icon) }
        .accessibilityValue(badge > 0 ? "\(badge) new" : "")
    }

    private var centerAction: some View {
        Button { showPost = true } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(SparqTheme.ink)
                .frame(width: 52, height: 44)
                .background(SparqTheme.fill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityLabel("Post an event")
    }
}
