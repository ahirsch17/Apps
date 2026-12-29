import SwiftUI

/// Friends tab: friends, requests, and people you may know.
struct MessagesTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var searchText = ""
    @State private var signingOut = false
    @State private var showNotifications = false
    @State private var showLegal = false

    private var filteredFriends: [FriendCard] {
        let friends = viewModel.nearbyFriends.sorted {
            (viewModel.preferences.isStarred($0.id) ? 0 : 1, $0.name) < (viewModel.preferences.isStarred($1.id) ? 0 : 1, $1.name)
        }
        guard !searchText.isEmpty else { return friends }
        return friends.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if viewModel.notificationCount > 0 {
                        requestsBanner
                    }
                    friendsSection
                    if !viewModel.suggested.isEmpty, searchText.isEmpty {
                        suggestionsSection
                    }
                    if searchText.isEmpty {
                        VStack(spacing: 4) {
                            Button("Terms & Privacy") { showLegal = true }
                                .font(.body.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                            Button("Sign out") { signingOut = true }
                                .font(.body.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                            if let me = viewModel.me {
                                Text(me.email).font(.footnote).foregroundStyle(SparqTheme.muted)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(SparqTheme.screenBackground(colorScheme))
            .navigationTitle("Friends")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search friends")
        }
        .confirmationDialog("Sign out of Sparq?", isPresented: $signingOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) { viewModel.signOut() }
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsSheet()
        }
        .sheet(isPresented: $showLegal) { SparqLegalView() }
    }

    private var requestsBanner: some View {
        Button { showNotifications = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "bell.badge.fill")
                    .font(.title3)
                    .foregroundStyle(SparqTheme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(viewModel.notificationCount) friend request\(viewModel.notificationCount == 1 ? "" : "s")")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(SparqTheme.muted)
            }
            .padding(16)
            .background(SparqTheme.accentSoft)
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var friendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if filteredFriends.isEmpty {
                Text(searchText.isEmpty ? "No friends yet." : "No friends match your search.")
                    .font(.subheadline)
                    .foregroundStyle(SparqTheme.muted)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(filteredFriends.enumerated()), id: \.element.id) { index, friend in
                        friendRow(friend)
                        if index < filteredFriends.count - 1 {
                            Divider().padding(.leading, 60)
                        }
                    }
                }
            }
        }
    }

    /// Close friends are starred and come first. Nothing here says where anyone is or what they're doing.
    private func friendRow(_ friend: FriendCard) -> some View {
        let close = viewModel.preferences.isStarred(friend.id)
        return HStack(spacing: 12) {
            FriendAvatarView(name: friend.name, friendId: friend.id, size: 44)
            Text(friend.name)
                .font(.body.weight(.semibold))
            Spacer()
            Button { withAnimation { viewModel.preferences.toggleStar(friend.id) } } label: {
                Image(systemName: close ? "star.fill" : "star")
                    .font(.title3)
                    .foregroundStyle(close ? SparqTheme.accentSecondary : SparqTheme.muted)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.selection, trigger: close)
            .accessibilityLabel("Close friend, \(friend.name)")
            .accessibilityAddTraits(close ? .isSelected : [])
        }
        .padding(.vertical, 12)
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("People you may know")
                .font(.title3.weight(.bold))

            VStack(spacing: 0) {
                ForEach(Array(viewModel.suggested.prefix(6).enumerated()), id: \.element.id) { index, student in
                    suggestionRow(student)
                    if index < min(5, viewModel.suggested.count - 1) {
                        Divider().padding(.leading, 60)
                    }
                }
            }
        }
    }

    private func suggestionRow(_ student: Student) -> some View {
        HStack(spacing: 12) {
            FriendAvatarView(name: student.name, friendId: student.id, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(student.name)
                    .font(.body.weight(.semibold))
                if let via = student.suggestedVia, via == "contacts" {
                    Text("From your contacts")
                        .font(.subheadline)
                        .foregroundStyle(SparqTheme.muted)
                }
            }
            Spacer()
            if viewModel.hasPendingRequest(to: student.id) {
                Text("Requested")
                    .font(.subheadline)
                    .foregroundStyle(SparqTheme.muted)
            } else {
                Button {
                    Task { await viewModel.sendFriendRequest(to: student) }
                } label: {
                    Text("Add")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(SparqTheme.ink)
                        .frame(minWidth: 68, minHeight: 44)
                        .background(SparqTheme.fill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add \(student.name)")
            }
        }
        .padding(.vertical, 12)
            .contentShape(Rectangle())
    }
}
