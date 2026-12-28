import XCTest
@testable import Parla

final class PrivacyTests: StoreTestCase {
    func testAgeGate() {
        XCTAssertFalse(AgeGate.allows(0))
        XCTAssertFalse(AgeGate.allows(12))
        XCTAssertTrue(AgeGate.allows(13))
        XCTAssertTrue(AgeGate.allows(99))
        XCTAssertFalse(AgeGate.allows(100))
        XCTAssertNil(AgeGate.parse("12"))
        XCTAssertNil(AgeGate.parse("abc"))
        XCTAssertEqual(AgeGate.parse(" 30 "), 30)
        XCTAssertTrue(AgeGate.isTooYoung("9"))
        XCTAssertFalse(AgeGate.isTooYoung("13"))
    }

    func testUnderageDetailsAreNotSaved() {
        let store = makeStore()
        XCTAssertFalse(store.savePlayerDetails(name: "Kid", age: 11, hometown: "Denver"))
        XCTAssertTrue(store.needsPlayerDetails)
        XCTAssertNil(defaults.string(forKey: "player.name"))
        XCTAssertNil(defaults.object(forKey: "player.age"))
        XCTAssertNil(defaults.string(forKey: "player.from"))
        XCTAssertTrue(store.savePlayerDetails(name: "Teen", age: 13, hometown: "Denver"))
        XCTAssertFalse(store.needsPlayerDetails)
    }

    func testStoredUnderageAgeReturnsToDetails() {
        defaults.set("Kid", forKey: "player.name")
        defaults.set(10, forKey: "player.age")
        defaults.set("Denver", forKey: "player.from")
        XCTAssertTrue(makeStore().needsPlayerDetails)
    }

    func testConsentIsOffByDefaultAndRequired() {
        let store = makeStore()
        XCTAssertFalse(AIDataConsent.isGranted(in: defaults))
        store.apiKey = "sk-test"
        XCTAssertFalse(store.canUseAI)
        AIDataConsent.set(true, in: defaults)
        XCTAssertTrue(store.canUseAI)
        store.apiKey = ""
        XCTAssertFalse(AIDataConsent.isGranted(in: defaults))
        XCTAssertFalse(store.canUseAI)
    }

    func testOpenAIRefusesWithoutConsent() async {
        do {
            _ = try await OpenAIService().chat(apiKey: "sk-test", model: "m", system: "s", messages: [])
            XCTFail("sent without consent")
        } catch OpenAIError.consentRequired {
        } catch {
            XCTFail("unexpected \(error)")
        }
    }

    func testOpenAIRefusesWithoutKey() async {
        AIDataConsent.set(true)
        do {
            _ = try await OpenAIService().chat(apiKey: " ", model: "m", system: "s", messages: [])
            XCTFail("sent without a key")
        } catch OpenAIError.missingKey {
        } catch {
            XCTFail("unexpected \(error)")
        }
    }

    func testCloudSpeechNeedsConsent() throws {
        try KeychainService.save("sk-test")
        XCTAssertFalse(CloudSpeech.isReady)
    }

    func testConversationDoesNotStartWithoutConsent() async {
        let store = makeStore()
        store.apiKey = "sk-test"
        let conversation = ConversationController()
        conversation.bind(store)
        await conversation.startText()
        XCTAssertEqual(conversation.phase, .idle)
        XCTAssertTrue(conversation.messages.isEmpty)
        XCTAssertNotNil(conversation.error)
    }

    func testSafetyPromptLeadsEveryRequest() {
        let system = OpenAIService.systemMessage("Be Sofía.")
        XCTAssertTrue(system.hasPrefix(OpenAIService.safetyPrompt))
        XCTAssertTrue(system.hasSuffix("Be Sofía."))
    }

    func testReportEmail() throws {
        let url = try XCTUnwrap(AIReport.mailURL(reply: "Hola & adiós", language: .spanish))
        XCTAssertEqual(url.scheme, "mailto")
        XCTAssertTrue(url.absoluteString.contains(LegalInfo.supportEmail))
        let body = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "body" }?.value
        XCTAssertTrue(body?.contains("Hola & adiós") == true)
    }

    func testEraseEverything() throws {
        let store = makeStore()
        store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver")
        store.passScene("es-you")
        store.apiKey = "sk-test"
        AIDataConsent.set(true, in: defaults)
        let book = PhrasebookStore(defaults: defaults)
        _ = book.add(phrase: "Hola", prompt: "Hello", note: "", language: .spanish, source: .lesson)
        try FileManager.default.createDirectory(at: VoicePack.main.folder, withIntermediateDirectories: true)

        store.eraseEverything()
        book.stopSaving()
        store.flushProgress()
        store.xp = 99
        _ = book.add(phrase: "Adiós", prompt: "Bye", note: "", language: .spanish, source: .lesson)

        XCTAssertTrue(store.erased)
        XCTAssertTrue((defaults.persistentDomain(forName: suite) ?? [:]).isEmpty)
        XCTAssertNil(KeychainService.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: VoiceLibrary.root.path))
        let fresh = makeStore()
        XCTAssertFalse(fresh.hasSeenWelcome)
        XCTAssertEqual(fresh.playerName, "")
        XCTAssertTrue(fresh.passedScenes.isEmpty)
    }

    func testLegalPagesAreComplete() {
        for page in LegalPage.allCases {
            XCTAssertFalse(page.sections.isEmpty)
            for text in page.sections.flatMap(\.body) {
                XCTAssertFalse(text.contains("["), text)
                XCTAssertFalse(text.isEmpty)
            }
        }
        let terms = LegalText.terms.flatMap(\.body).joined(separator: "\n")
        for letter in "abcdefghijklm" { XCTAssertTrue(terms.contains("• (\(letter)) "), "\(letter)") }
        XCTAssertTrue(terms.contains("Virginia"))
        XCTAssertNotNil(URL(string: LegalInfo.privacyURL))
        XCTAssertNotNil(URL(string: LegalInfo.supportURL))
    }

    func testLicensesAreBundled() {
        for license in LicenseFile.all {
            XCTAssertGreaterThan(license.text()?.count ?? 0, 500, license.file)
        }
    }

    func testVoiceIntegrityCheck() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try Data("abc".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        let hash = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        XCTAssertTrue(VoiceInstaller.verify(file, bytes: 3, sha256: hash))
        XCTAssertFalse(VoiceInstaller.verify(file, bytes: 4, sha256: hash))
        XCTAssertFalse(VoiceInstaller.verify(file, bytes: 3, sha256: String(repeating: "0", count: 64)))
        for pack in VoicePack.allCases {
            for f in pack.files {
                XCTAssertEqual(f.url.scheme, "https")
                XCTAssertEqual(f.sha256.count, 64)
            }
        }
    }

    func testMandarinVoiceSetup() {
        let meta = VoiceInstaller.mandarinMetadata
        XCTAssertEqual(meta.prefix(4), Data([0x72, 0x12, 0x0a, 0x0a]))
        let tokens = VoiceInstaller.mandarinTokens.split(separator: "\n")
        XCTAssertEqual(tokens.first, "_ 0")
        XCTAssertEqual(tokens.last, "  72")
        XCTAssertTrue(tokens.contains("5 68"))
    }
}
