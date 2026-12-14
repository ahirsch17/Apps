import SwiftUI

/// Privacy, terms, refunds, cookies and business details. Reachable from Settings, so it works offline.
struct LegalIndexView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if LegalInfo.isDraft {
                    Label("Business details are still placeholders. Fill them in before release.", systemImage: "exclamationmark.triangle.fill")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.danger)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Parla.dangerSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                ForEach(LegalPage.allCases) { page in
                    NavigationLink {
                        LegalPageView(page: page)
                    } label: {
                        HStack {
                            Text(page.title)
                                .font(Parla.uiBold(16))
                                .foregroundStyle(Parla.ink)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Parla.faint)
                                .accessibilityHidden(true)
                        }
                        .padding(16)
                        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Parla.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Privacy and legal")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LegalPageView: View {
    let page: LegalPage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(page.sections) { section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.title)
                            .font(Parla.uiBold(17))
                            .foregroundStyle(Parla.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(section.body, id: \.self) { paragraph in
                            Text(paragraph)
                                .font(Parla.ui(15))
                                .foregroundStyle(Parla.ink.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(20)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Shown after "Erase all my data". The app's stored data is gone, so the only thing left is a restart.
struct EraseDoneView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(Parla.success)
                .accessibilityHidden(true)
            Text("Your data is erased")
                .font(Parla.display(26))
                .foregroundStyle(Parla.ink)
            Text("Parla removed your progress, details, look, key and settings from this iPhone. Close the app and open it again to start fresh.")
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Parla.bg.ignoresSafeArea())
    }
}
