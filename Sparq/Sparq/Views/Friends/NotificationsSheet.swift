import SwiftUI

struct NotificationsSheet: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if viewModel.pendingIncoming.isEmpty {
                        ContentUnavailableView(
                            "All caught up",
                            systemImage: "bell.slash",
                            description: Text("No friend requests")
                        )
                    } else {
                        ForEach(viewModel.pendingIncoming) { request in
                            HStack(spacing: 12) {
                                FriendAvatarView(name: request.from.name, friendId: request.from.id, size: 44)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(request.from.name)
                                        .font(SparqFont.secondary().weight(.medium))
                                }
                                Spacer()
                                Button { withAnimation { viewModel.preferences.ignore(request.from.id) } } label: {
                                    Text("Ignore")
                                        .foregroundStyle(SparqTheme.muted)
                                        .frame(minWidth: 60, minHeight: 44)
                                        .contentShape(Rectangle())
                                }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Ignore \(request.from.name)")
                                Button {
                                    Task { await viewModel.acceptRequest(request) }
                                } label: {
                                    Text("Accept")
                                        .fontWeight(.semibold)
                                        .foregroundStyle(SparqTheme.ink)
                                        .frame(minWidth: 80, minHeight: 44)
                                        .background(SparqTheme.fill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Accept \(request.from.name)")
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                if !viewModel.pendingOutgoing.isEmpty {
                    Section("Waiting on them") {
                        ForEach(viewModel.pendingOutgoing, id: \.id) { student in
                            HStack(spacing: 12) {
                                FriendAvatarView(name: student.name, friendId: student.id, size: 36)
                                Text(student.name)
                                    .font(SparqFont.secondary())
                                Spacer()
                                Text("Pending")
                                    .font(SparqFont.caption())
                                    .foregroundStyle(SparqTheme.muted)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Friend requests")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .task { await viewModel.refresh() }
        }
    }
}
