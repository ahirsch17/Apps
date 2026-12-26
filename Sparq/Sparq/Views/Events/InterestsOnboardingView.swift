import SwiftUI

struct InterestsOnboardingView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var selected: Set<String> = []

    private var interests: [Interest] { viewModel.eventsData?.interests ?? [] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("What are you into?")
                        .font(SparqFont.greeting())
                    Text("Pick at least two.")
                        .font(.body)
                        .foregroundStyle(SparqTheme.muted)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                    ForEach(interests) { interestChip($0) }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 48)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Show my events") {
                Task { await viewModel.completeOnboarding(selected: Array(selected)) }
            }
            .buttonStyle(SparqPrimaryButtonStyle())
            .disabled(selected.count < 2)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(SparqTheme.screenBackground(colorScheme))
        }
        .background(SparqTheme.screenBackground(colorScheme).ignoresSafeArea())
        .task { await viewModel.loadEvents() }
    }

    private func interestChip(_ interest: Interest) -> some View {
        let picked = selected.contains(interest.id)
        return Button {
            if picked { selected.remove(interest.id) } else { selected.insert(interest.id) }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: picked ? "checkmark" : interest.icon)
                    .font(.body.weight(.semibold))
                    .frame(width: 26)
                Text(interest.name)
                    .font(.body.weight(.medium))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(picked ? SparqTheme.fill : SparqTheme.surfaceMuted(colorScheme))
            .foregroundStyle(picked ? SparqTheme.ink : .primary)
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous))
        }
        .sensoryFeedback(.selection, trigger: picked)
        .accessibilityAddTraits(picked ? .isSelected : [])
        .buttonStyle(.plain)
    }
}
