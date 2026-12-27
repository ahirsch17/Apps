import SwiftUI

// MARK: - Brand & surfaces
//
// Looks like a flyer on a campus board: marigold paper, navy ink, plain white behind it.
// Marigold is only ever a fill. It is too light to read as text on white, so text and
// icons use `accent`, which is navy in light mode and marigold in dark mode.

enum SparqTheme {
    /// Marigold fill for the main button, the selected chip and the logo.
    static let fill = Color(red: 1.0, green: 0.760, blue: 0.180)
    /// Text and icons that sit on `fill`.
    static let ink = Color(red: 0.075, green: 0.125, blue: 0.235)

    /// Links, icons and selected labels.
    static let accent = adaptive(light: UIColor(red: 0.075, green: 0.125, blue: 0.235, alpha: 1),
                                 dark: UIColor(red: 1.0, green: 0.760, blue: 0.180, alpha: 1))
    static let accentSoft = adaptive(light: UIColor(red: 1.0, green: 0.945, blue: 0.800, alpha: 1),
                                     dark: UIColor(red: 0.250, green: 0.205, blue: 0.090, alpha: 1))

    static let accentAction = accent
    static let accentActionSoft = accentSoft
    static let accentSecondary = adaptive(light: UIColor(red: 0.850, green: 0.560, blue: 0.0, alpha: 1),
                                          dark: UIColor(red: 1.0, green: 0.760, blue: 0.180, alpha: 1))
    /// Places, captions and other supporting text. Darker than the system grey so it reads in sunlight.
    static let muted = adaptive(light: UIColor(red: 0.330, green: 0.360, blue: 0.420, alpha: 1),
                                dark: UIColor(red: 0.720, green: 0.740, blue: 0.780, alpha: 1))
    /// Unread dot.
    static let alert = Color(red: 0.850, green: 0.190, blue: 0.160)

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }

    // VT official tones: SSO screen & pilot co-brand only
    static let vtMaroon = Color(red: 0.525, green: 0.122, blue: 0.255)
    static let vtOrange = Color(red: 0.812, green: 0.267, blue: 0.125)

    static let free = Color(red: 0.090, green: 0.530, blue: 0.310)
    static let freeSoft = Color(red: 0.820, green: 0.980, blue: 0.898)
    static let busy = Color(red: 0.55, green: 0.55, blue: 0.58)
    static let studying = Color(red: 0.180, green: 0.420, blue: 0.780)
    static let onTheWay = Color(red: 0.231, green: 0.510, blue: 0.965)

    static let classBlock = accent
    static let classBlockSoft = accentSoft
    static let scheduleOrange = Color(red: 0.976, green: 0.451, blue: 0.086)
    static let scheduleOrangeSoft = Color(red: 1.0, green: 0.96, blue: 0.92)

    static let cornerRadius: CGFloat = 12
    static let cardRadius: CGFloat = 12
    static let cardPadding: CGFloat = 16
    static let chipRadius: CGFloat = 10
    static let buttonRadius: CGFloat = 12

    static func scheduleClassColors(for courseCode: String) -> (fill: Color, accent: Color) {
        let bucket = abs(courseCode.hashValue) % 3
        switch bucket {
        case 0: return (classBlockSoft, classBlock)
        case 1: return (scheduleOrangeSoft, scheduleOrange)
        default: return (Color(red: 0.91, green: 0.93, blue: 1.0), studying)
        }
    }

    static func screenBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.06, green: 0.06, blue: 0.08) : .white
    }

    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.11, green: 0.11, blue: 0.13) : .white
    }

    static func surfaceMuted(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.14, green: 0.14, blue: 0.16) : Color(red: 0.945, green: 0.950, blue: 0.955)
    }

    static func divider(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)
    }
}

// MARK: - Typography

enum SparqFont {
    /// Flyer headline: heavy and narrow, like wood type.
    static func poster(_ size: CGFloat) -> Font {
        .system(size: UIFontMetrics(forTextStyle: .title2).scaledValue(for: size), weight: .black).width(.condensed)
    }
    static func screenTitle() -> Font { .title.weight(.bold) }
    static func greeting() -> Font { .title.weight(.bold) }
    static func sectionTitle() -> Font { .headline }
    static func cardTitle() -> Font { .headline }
    static func body() -> Font { .body }
    static func secondary() -> Font { .subheadline }
    static func caption() -> Font { .footnote }
    static func captionMedium() -> Font { .footnote.weight(.medium) }
}

// MARK: - Wordmark

/// The name, with the S on a tear-off flyer like the app icon. Has its own dark mode version.
struct SparqWordmark: View {
    var height: CGFloat = 72

    var body: some View {
        Image("Wordmark")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("Sparq")
    }
}

// MARK: - Cards & buttons

struct SurfaceCard: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(SparqTheme.cardPadding)
            .background(SparqTheme.surface(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SparqTheme.cornerRadius, style: .continuous)
                    .strokeBorder(SparqTheme.divider(colorScheme), lineWidth: 0.5)
            )
    }
}

struct SparqPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(isEnabled ? SparqTheme.fill : SparqTheme.fill.opacity(0.35))
            .foregroundStyle(isEnabled ? AnyShapeStyle(SparqTheme.ink) : AnyShapeStyle(.secondary))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.buttonRadius, style: .continuous))
    }
}

struct SparqSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(SparqTheme.surfaceMuted(colorScheme))
            .foregroundStyle(.primary)
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.buttonRadius, style: .continuous))
    }
}

struct SparqChipModifier: ViewModifier {
    let selected: Bool
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .font(.subheadline.weight(selected ? .semibold : .regular))
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(selected ? SparqTheme.fill : SparqTheme.surfaceMuted(colorScheme))
            .foregroundStyle(selected ? SparqTheme.ink : .primary)
            .clipShape(RoundedRectangle(cornerRadius: SparqTheme.chipRadius, style: .continuous))
    }
}

extension View {
    func sparqChip(selected: Bool) -> some View {
        modifier(SparqChipModifier(selected: selected))
    }
}

extension View {
    func surfaceCard() -> some View {
        modifier(SurfaceCard())
    }

    func glassCard() -> some View {
        surfaceCard()
    }
}

// MARK: - Shared components

struct SectionHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(SparqFont.sectionTitle())
                .foregroundStyle(.primary)
            if let subtitle {
                Text(subtitle)
                    .font(SparqFont.caption())
                    .foregroundStyle(SparqTheme.muted)
            }
        }
    }
}

struct StatusPill: View {
    let status: PresenceStatus
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(status.themeColor)
                .frame(width: 7, height: 7)
            Text(compact ? status.shortLabel : status.label)
                .font(SparqFont.captionMedium())
                .foregroundStyle(status.themeColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(status.themeColor.opacity(0.12))
        .clipShape(Capsule())
    }
}

struct ToolbarIconButton: View {
    let systemName: String
    var badge: Int = 0
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: systemName)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(SparqTheme.accentSoft)
                    .clipShape(Circle())

                if badge > 0 {
                    Text("\(badge)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(SparqTheme.alert)
                        .clipShape(Capsule())
                        .offset(x: 6, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Presence & connections

extension PresenceStatus {
    var themeColor: Color {
        switch self {
        case .freeNow: return SparqTheme.free
        case .onTheWay: return SparqTheme.onTheWay
        case .studying: return SparqTheme.studying
        case .busy: return SparqTheme.busy
        }
    }

    var color: Color { themeColor }

    var shortLabel: String {
        switch self {
        case .freeNow: return "Free"
        case .onTheWay: return "En route"
        case .studying: return "Studying"
        case .busy: return "Busy"
        }
    }

    var studentFacingDetail: String {
        switch self {
        case .freeNow: return "Free now"
        case .onTheWay: return "On the way"
        case .studying: return "Studying"
        case .busy: return "In class"
        }
    }
}

extension ClassConnection.Kind {
    var color: Color {
        switch self {
        case .sameSection: return SparqTheme.accent
        case .differentSection: return SparqTheme.studying
        }
    }

    var shortLabel: String {
        switch self {
        case .sameSection: return "Same section"
        case .differentSection: return "Other section"
        }
    }
}

// MARK: - Avatars

enum FriendColorPalette {
    private static let palette: [Color] = [
        Color(red: 0.53, green: 0.12, blue: 0.26),
        Color(red: 0.12, green: 0.40, blue: 0.76),
        Color(red: 0.08, green: 0.47, blue: 0.29),
        Color(red: 0.72, green: 0.23, blue: 0.10),
        Color(red: 0.30, green: 0.34, blue: 0.42),
        Color(red: 0.05, green: 0.42, blue: 0.50),
    ]

    static func color(for friendId: String) -> Color {
        palette[friendId.unicodeScalars.reduce(0) { ($0 * 31 + Int($1.value)) % 9973 } % palette.count]
    }

    static func initials(for name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first.map(String.init) }
        return letters.joined().uppercased()
    }

    static func firstName(_ name: String) -> String {
        name.components(separatedBy: " ").first ?? name
    }
}

struct FriendAvatarView: View {
    let name: String
    let friendId: String
    var size: CGFloat = 40
    var showsFreeRing: Bool = false

    var body: some View {
        Text(FriendColorPalette.initials(for: name))
            .font(.system(size: size * 0.32, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(FriendColorPalette.color(for: friendId))
            .clipShape(Circle())
            .overlay {
                if showsFreeRing {
                    Circle()
                        .strokeBorder(SparqTheme.free, lineWidth: 2.5)
                        .padding(-2)
                }
            }
    }
}

// MARK: - Time formatting for course lookup

enum SparqFormat {
    static func displayTime(_ hhmm: String) -> String {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return hhmm }
        return ScheduleEngine.formatTime12Hour(h * 60 + m)
    }

    static func displayDays(_ days: [String]) -> String {
        if days == ["Mon", "Wed", "Fri"] { return "MWF" }
        if days == ["Tue", "Thu"] { return "TTh" }
        if days == ["Mon", "Wed"] { return "MW" }
        return days.joined(separator: " · ")
    }
}
