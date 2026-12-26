import SwiftUI

/// Stoke-native chrome over Unity — same tokens as Home. Settlement first, fitness resources as HUD.
struct CampUnityHUD: View {
    @Environment(ProgramStore.self) private var programStore
    @Bindable private var session = CampSession.shared
    var onPrimaryAction: () -> Void
    var onDismissSheet: () -> Void

    private var camp: SettlementStore { programStore.settlement }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Spacer(minLength: 0).allowsHitTesting(false)

            if let toast = session.toast {
                Text(toast)
                    .font(StokeTheme.uiBold(15))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(StokeTheme.hudFill))
                    .overlay(Capsule().stroke(StokeTheme.hudStroke, lineWidth: 1))
                    .padding(.bottom, 8)
                    .allowsHitTesting(false)
            }

            if session.focusOpen {
                focusCard
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .safeAreaPadding(.top, 4)
        .safeAreaPadding(.bottom, 6)
        .animation(.easeOut(duration: 0.18), value: session.focusOpen)
        .animation(.easeOut(duration: 0.18), value: session.toast)
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            // UIKit Home button sits in this gutter (reliable hit target).
            Color.clear
                .frame(width: 92, height: 36)
                .allowsHitTesting(false)

            Spacer(minLength: 4).allowsHitTesting(false)

            HStack(spacing: 6) {
                StokeHUDChip(glyph: .flame, value: "Week \(programStore.weekNumber) · \(Int(programStore.weekPoints.rounded()))/\(programStore.periodTarget)", tint: StokeTheme.emberTop)
                StokeHUDChip(glyph: .wood, value: short(camp.woodOnHand), tint: StokeTheme.wood)
                StokeHUDChip(glyph: .stone, value: short(camp.stoneOnHand), tint: StokeTheme.stone)
                if camp.permits > 0 {
                    StokeHUDChip(glyph: .permit, value: "\(camp.permits)", tint: StokeTheme.permit)
                }
            }
            .allowsHitTesting(false)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var focusCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(session.sheetTitle)
                    .font(StokeTheme.uiBold(22))
                    .foregroundStyle(StokeTheme.ink)
                Spacer(minLength: 8)
                Button(action: onDismissSheet) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(StokeTheme.inkMuted)
                        .padding(8)
                        .background(Circle().fill(StokeTheme.parchment))
                }
                .buttonStyle(.plain)
                .frame(minWidth: StokeTheme.tapMin, minHeight: StokeTheme.tapMin)
            }

            if !session.sheetMeta.isEmpty {
                Text(session.sheetMeta)
                    .font(StokeTheme.ui(15))
                    .foregroundStyle(StokeTheme.inkMuted)
            }

            HStack(spacing: 14) {
                Label(short(session.sheetWood), systemImage: "tree.fill")
                Label(short(session.sheetStone), systemImage: "mountain.2.fill")
            }
            .font(StokeTheme.uiBold(15))
            .foregroundStyle(StokeTheme.ink)

            if !session.sheetBlock.isEmpty, !session.sheetCanAct {
                Text(session.sheetBlock)
                    .font(StokeTheme.uiBold(13))
                    .foregroundStyle(StokeTheme.terracotta)
            }

            StokePrimaryButton(
                title: session.sheetIsBuild ? "Build" : "Upgrade",
                enabled: session.sheetCanAct,
                fill: session.sheetIsBuild ? StokeTheme.buttonFill : StokeTheme.sageDeep,
                action: onPrimaryAction
            )
        }
        .padding(16)
        .stokeSurface(cornerRadius: 22)
    }

    private func short(_ n: Int) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", Double(n) / 1_000_000) }
        if n >= 1000 { return String(format: "%.1fK", Double(n) / 1000) }
        return "\(n)"
    }
}
