import SwiftUI

/// Privacy, terms, refunds, cookies, licenses and business details. Reachable from Settings, so it works offline.
struct LegalIndexView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(LegalPage.allCases) { page in
                    NavigationLink {
                        LegalPageView(page: page)
                    } label: {
                        LegalRow(title: page.title)
                    }
                    .buttonStyle(.plain)
                    Hairline()
                }
                Link(destination: URL(string: LegalInfo.privacyURL)!) {
                    PlainRow(title: "Privacy policy online", trailing: "arrow.up.right")
                }
            }
            .padding(.horizontal, Parla.gutter)
            .padding(.vertical, 12)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Privacy and legal")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct LegalRow: View {
    let title: String

    var body: some View { PlainRow(title: title) }
}

struct LegalPageView: View {
    let page: LegalPage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(page.sections) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(section.title)
                            .font(Parla.display(21))
                            .foregroundStyle(Parla.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(section.body, id: \.self) { paragraph in
                            Text(paragraph)
                                .font(Parla.ui(15))
                                .lineSpacing(3)
                                .foregroundStyle(Parla.ink.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                        }
                    }
                }
                if page == .licenses {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Full license texts")
                            .font(Parla.display(21))
                            .foregroundStyle(Parla.ink)
                            .padding(.bottom, 6)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(LicenseFile.all) { license in
                            NavigationLink {
                                LicenseTextView(license: license)
                            } label: {
                                LegalRow(title: license.title)
                            }
                            .buttonStyle(.plain)
                            Hairline()
                        }
                    }
                }
            }
            .padding(Parla.gutter)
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
