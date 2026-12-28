import SwiftUI

/// Privacy, terms, refunds, cookies, licenses and business details. Reachable from Settings, so it works offline.
struct LegalIndexView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(LegalPage.allCases) { page in
                    NavigationLink {
                        LegalPageView(page: page)
                    } label: {
                        LegalRow(title: page.title)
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

private struct LegalRow: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.ink)
                .multilineTextAlignment(.leading)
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
                                .textSelection(.enabled)
                        }
                    }
                }
                if page == .licenses {
                    Text("Full license texts")
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(LicenseFile.all) { license in
                        NavigationLink {
                            LicenseTextView(license: license)
                        } label: {
                            LegalRow(title: license.title)
                        }
                        .buttonStyle(.plain)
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

private struct LicenseTextView: View {
    let license: LicenseFile

    var body: some View {
        let chunks = (license.text() ?? "").components(separatedBy: "\n\n")
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                ForEach(chunks.indices, id: \.self) { i in
                    Text(chunks[i])
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Parla.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(16)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle(license.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Shown after "Erase all my data". Starting again opens a fresh Parla.
struct EraseDoneView: View {
    var onRestart: () -> Void = {}

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(Parla.success)
                .accessibilityHidden(true)
            Text("Your data is erased")
                .font(Parla.display(26))
                .foregroundStyle(Parla.ink)
            Text("Parla removed your progress, details, look, voices, key and settings from this iPhone.")
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Start again", action: onRestart)
                .buttonStyle(PrimaryButton())
                .padding(.horizontal, 40)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Parla.bg.ignoresSafeArea())
    }
}
