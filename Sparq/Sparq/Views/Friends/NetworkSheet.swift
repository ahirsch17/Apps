import SwiftUI

struct NetworkSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var settingsFriend: FriendCard?
    @State private var searchText = ""
    @State private var showCourseLookup = false
    @State private var showNotifications = false
    @State private var showSignOutConfirm = false

    private var filteredFriends: [FriendCard] {
        guard !searchText.isEmpty else { return viewModel.nearbyFriends }
        return viewModel.nearbyFriends.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if viewModel.notificationCount > 0 {
                    Section {
                        Button {
                            showNotifications = true
                        } label: {
                            HStack {
                                Label("\(viewModel.notificationCount) friend request\(viewModel.notificationCount == 1 ? "" : "s")", systemImage: "bell.badge.fill")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("Review")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(SparqTheme.accent)
                            }
                        }
                    }
                }

                if !viewModel.nearbyFriends.isEmpty {
                    Section {
                        ForEach(filteredFriends) { friend in
                            friendRow(friend)
                        }
                    } header: {
                        Text("\(viewModel.nearbyFriends.count) friends")
                    }
                }

                if !viewModel.suggested.isEmpty {
                    Section("People you may know") {
                        ForEach(viewModel.suggested.prefix(8), id: \.id) { student in
                            suggestionRow(student)
                        }
                    }
                }

                Section {
                    Button {
                        showCourseLookup = true
                    } label: {
                        Label("Classes & friend matches", systemImage: "books.vertical")
                    }
                } footer: {
                    Text("See your schedule and which friends share each class.")
                        .font(.caption)
                }

                Section {
                    Button(role: .destructive) {
                        showSignOutConfirm = true
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $searchText, prompt: "Search friends")
            .navigationTitle("Friends")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showCourseLookup = true
                    } label: {
                        Image(systemName: "books.vertical")
                    }
                    .accessibilityLabel("Classes and matches")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showNotifications = true
                    } label: {
                        Image(systemName: "bell.fill")
                    }
                    .badge(viewModel.notificationCount)
                    .accessibilityLabel("Notifications")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .task { await viewModel.refresh() }
        }
        .confirmationDialog("Sign out of Sparq?", isPresented: $showSignOutConfirm, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) {
                viewModel.signOut()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showCourseLookup) {
            CourseLookupSheet()
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsSheet()
        }
        .sheet(item: $settingsFriend) { friend in
            FriendSettingsSheet(friend: friend, preferences: viewModel.preferences)
        }
    }

    private func friendRow(_ friend: FriendCard) -> some View {
        HStack(spacing: 12) {
            FriendAvatarView(
                name: friend.name,
                friendId: friend.id,
                size: 44,
                showsFreeRing: friend.status == .freeNow
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(friend.name)
                        .font(SparqFont.secondary().weight(.medium))
                    if !viewModel.preferences.sharesFreeTime(with: friend.id) {
                        Image(systemName: "eye.slash.fill")
                            .font(.caption2)
                            .foregroundStyle(SparqTheme.muted)
                    }
                }
                Text(friendSubtitle(friend))
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)
                    .lineLimit(1)
            }

            Spacer()

            StatusPill(status: friend.status, compact: true)

            Button {
                viewModel.toggleStar(friend)
            } label: {
                Image(systemName: viewModel.preferences.isStarred(friend.id) ? "star.fill" : "star")
                    .foregroundStyle(viewModel.preferences.isStarred(friend.id) ? SparqTheme.accentSecondary : .secondary)
            }
            .buttonStyle(.plain)

            Button {
                settingsFriend = friend
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(SparqTheme.muted)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }

    private func suggestionRow(_ student: Student) -> some View {
        let pending = viewModel.hasPendingRequest(to: student.id)
        return HStack(spacing: 12) {
            FriendAvatarView(name: student.name, friendId: student.id, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(student.name)
                    .font(SparqFont.secondary())
                Text(student.major)
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)
                if student.suggestedVia == "contacts" {
                    Text("From your contacts")
                        .font(.caption2)
                        .foregroundStyle(SparqTheme.accent)
                }
            }
            Spacer()
            if pending {
                Text("Pending")
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)
            } else {
                Button("Add") {
                    Task { await viewModel.sendFriendRequest(to: student) }
                }
                .font(SparqFont.captionMedium())
                .buttonStyle(.borderedProminent)
                .tint(SparqTheme.fill)
                .foregroundStyle(SparqTheme.ink)
            }
        }
    }

    private func friendSubtitle(_ friend: FriendCard) -> String {
        switch friend.status {
        case .freeNow:
            return friend.location.isEmpty ? "Free on campus" : friend.location
        case .onTheWay:
            return friend.activity.isEmpty ? "Heading somewhere" : friend.activity
        case .studying:
            return friend.location.isEmpty ? "Studying" : "At \(friend.location)"
        case .busy:
            return friend.activity.isEmpty ? "In class" : friend.activity
        }
    }
}
