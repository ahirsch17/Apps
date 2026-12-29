import SwiftUI

/// About the app, the privacy policy, and where to get help.
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showLicense = false

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("About & Privacy").font(Theme.type(32)).accessibilityAddTraits(.isHeader)
                    Text("Encrypted · \(version)").font(Theme.type(17)).foregroundStyle(Theme.dim)
                    Text("© 2026 \(PrivacyPolicy.operatorName)").font(Theme.type(17)).foregroundStyle(Theme.dim)
                }

                VStack(spacing: 10) {
                    link("Privacy policy online", PrivacyPolicy.privacyURL)
                    link("Support", PrivacyPolicy.supportURL)
                    link("Terms of use", PrivacyPolicy.termsURL)
                    link("License agreement (Apple standard EULA)", PrivacyPolicy.eulaURL)
                    link("Email support", URL(string: "mailto:\(PrivacyPolicy.email)")!)
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text(PrivacyPolicy.title).font(Theme.type(24)).accessibilityAddTraits(.isHeader)
                    ForEach(PrivacyPolicy.sections, id: \.heading) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.heading).font(Theme.type(18)).foregroundStyle(Theme.lamp).accessibilityAddTraits(.isHeader)
                            Text(section.text).font(.body).textSelection(.enabled)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text(TermsOfUse.title).font(Theme.type(24)).accessibilityAddTraits(.isHeader)
                    ForEach(TermsOfUse.sections, id: \.heading) { section in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(section.heading).font(Theme.type(18)).foregroundStyle(Theme.lamp).accessibilityAddTraits(.isHeader)
                            Text(section.text).font(.body).textSelection(.enabled)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Credits").font(Theme.type(24)).accessibilityAddTraits(.isHeader)
                    Text("Barlow Condensed font. Copyright 2017 The Barlow Project Authors. Used under the SIL Open Font License 1.1.")
                        .font(.body)
                    QuietButton(showLicense ? "Hide font license" : "Show font license") { showLicense.toggle() }
                    if showLicense {
                        Text(Self.fontLicense).font(.footnote).foregroundStyle(Theme.dim)
                    }
                }

                Button("Done") { dismiss() }.buttonStyle(LampButton())
            }
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Theme.paper)
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.night.ignoresSafeArea())
        .presentationDragIndicator(.visible)
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Link(destination: url) {
            HStack {
                Text(title).font(Theme.type(18)).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right").font(.system(size: 14, weight: .bold)).accessibilityHidden(true)
            }
            .foregroundStyle(Theme.paper)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(RoundedRectangle(cornerRadius: 6).fill(Theme.desk))
        }
    }

    static var fontLicense: String {
        Bundle.main.url(forResource: "OFL", withExtension: "txt").flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
    }
}
