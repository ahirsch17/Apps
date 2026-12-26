import SwiftUI

/// Loads event cover art from Assets using the name stored on `CampusEvent.coverImageName`.
struct EventCoverImage: View {
    let imageName: String?
    var height: CGFloat = 148
    var cornerRadius: CGFloat = SparqTheme.cornerRadius

    var body: some View {
        Group {
            if let imageName, !imageName.isEmpty {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    SparqTheme.accentSoft
                    Image(systemName: "photo")
                        .font(.title3)
                        .foregroundStyle(SparqTheme.accent.opacity(0.5))
                }
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

/// Shared card chrome - flat white, hairline border, sharp corners.
struct SparqCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(SparqTheme.surface(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous)
                    .strokeBorder(SparqTheme.divider(colorScheme), lineWidth: 0.5)
            )
    }
}

struct SparqSectionLabel: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.caption.weight(.semibold))
            .tracking(0.6)
            .foregroundStyle(SparqTheme.muted)
    }
}
