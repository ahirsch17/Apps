import SwiftUI

struct LegalDocumentView: View {
    let document: LegalDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(LegalDocument.blocks(document.text() ?? "").enumerated()), id: \.offset) { _, block in
                    switch block {
                    case .title(let text):
                        Text(text).font(Logbook.heading(26)).accessibilityAddTraits(.isHeader)
                    case .heading(let text):
                        Text(text).font(Logbook.heading(19)).padding(.top, 8).accessibilityAddTraits(.isHeader)
                    case .paragraph(let text):
                        Text(text).font(Logbook.text(15))
                    case .bullet(let text):
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("•").accessibilityHidden(true)
                            Text(text)
                        }
                        .font(Logbook.text(15))
                    }
                }
                if document == .privacy {
                    Link("View online", destination: StokeLegal.privacyURL)
                        .font(Logbook.text(15, .semibold))
                        .padding(.top, 8)
                }
            }
            .foregroundStyle(StokeTheme.ink)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(StokeTheme.cream.ignoresSafeArea())
        .islandTitle(document.title)
    }
}

struct CreditsView: View {
    private func license(_ name: String) -> String {
        Bundle.main.url(forResource: name, withExtension: "txt").flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
    }

    private func licenseLink(_ title: String, _ name: String) -> some View {
        NavigationLink(title) {
            ScrollView {
                Text(license(name))
                    .font(.caption.monospaced())
                    .foregroundStyle(Logbook.ink)
                    .textSelection(.enabled)
                    .padding(20)
            }
            .background(PaperBackground())
            .islandTitle("Font license")
        }
    }

    var body: some View {
        List {
            Group {
                Section {
                    Text("Made by Hirsch Engineering, LLC.")
                } header: { ListHeading("Stoke") }
                Section {
                    Text("Lilita One, © 2011 Juan Montoreano. Licensed under the SIL Open Font License 1.1.")
                    licenseLink("Lilita One license", "LilitaOne-OFL")
                    Text("Rubik, © 2015 The Rubik Project Authors. Licensed under the SIL Open Font License 1.1.")
                    licenseLink("Rubik license", "Rubik-OFL")
                } header: { ListHeading("Typefaces") }
                Section {
                    Text(StokeLegal.trademarkNote)
                } header: { ListHeading("Trademarks") }
            }
            .font(Logbook.text(15))
            .islandRows()
        }
        .islandList("Credits")
    }
}

/// Privacy policy and terms, opened as sheets from onboarding.
struct LegalLinks: View {
    @State private var shown: LegalDocument?

    var body: some View {
        HStack(spacing: 18) {
            ForEach(LegalDocument.allCases) { document in
                Button(document.title) { shown = document }
                    .font(Logbook.text(14, .semibold))
                    .foregroundStyle(Logbook.sea)
                    .underline()
                    .frame(minHeight: 36)
            }
        }
        .sheet(item: $shown) { document in
            NavigationStack {
                LegalDocumentView(document: document)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button("Done") { shown = nil } }
                    }
            }
            .tint(Logbook.sea)
        }
    }
}
