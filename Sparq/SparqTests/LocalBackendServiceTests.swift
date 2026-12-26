import XCTest
@testable import Sparq

final class LocalBackendServiceTests: XCTestCase {
    func testMarkEventInterestedIncrementsRealCount() async throws {
        let db = try TestFixtures.seedDatabase()
        let service = LocalBackendService(database: db)
        let session = AuthSession(userId: "stu-alex", email: "alex.demo@vt.edu", token: "test")

        let before = try await service.fetchEvents(session: session)
        let vbBefore = before.events.first(where: { $0.id == "evt-vb-im" })
        XCTAssertEqual(vbBefore?.interestedCount, 11)
        XCTAssertEqual(vbBefore?.isInterested, false)

        try await service.markEventInterested(session: session, eventId: "evt-vb-im")

        let after = try await service.fetchEvents(session: session)
        let vbAfter = after.events.first(where: { $0.id == "evt-vb-im" })
        XCTAssertEqual(vbAfter?.interestedCount, 12)
        XCTAssertEqual(vbAfter?.isInterested, true)
    }

    func testSavingThenRemovingPutsTheCountBack() async throws {
        let service = LocalBackendService(database: try TestFixtures.seedDatabase())
        let session = AuthSession(userId: "stu-alex", email: "alex.demo@vt.edu", token: "test")
        try await service.markEventInterested(session: session, eventId: "evt-vb-im")
        try await service.unmarkEvent(session: session, eventId: "evt-vb-im")
        let vb = try await service.fetchEvents(session: session).events.first { $0.id == "evt-vb-im" }
        XCTAssertEqual(vb?.isInterested, false)
        XCTAssertEqual(vb?.interestedCount, 11)
    }

    func testPostedEventShowsUpSavedForItsAuthor() async throws {
        let service = LocalBackendService(database: try TestFixtures.seedDatabase())
        let session = AuthSession(userId: "stu-alex", email: "alex.demo@vt.edu", token: "test")
        let start = Date().addingTimeInterval(3600)
        try await service.createEvent(session: session, draft: EventDraft(
            title: " Frisbee ", location: "Drillfield", startTime: start, interestId: "int-pickup"
        ))
        let posted = try await service.fetchEvents(session: session).events.first { $0.title == "Frisbee" }
        XCTAssertEqual(posted?.isInterested, true)
        XCTAssertEqual(posted?.startTime, start)
    }

    func testDemoEventsAreAlwaysUpcomingOnTheSameWeekdayAndTime() throws {
        let yoga = try XCTUnwrap(TestFixtures.seedDatabase().campusEvents.first { $0.id == "evt-yoga-sunset" })
        let december = Date(timeIntervalSince1970: 1_798_300_000)
        let moved = yoga.rolledForward(from: december)
        let parts: Set<Calendar.Component> = [.weekday, .hour, .minute]
        XCTAssertGreaterThan(moved.endTime ?? .distantPast, december)
        XCTAssertLessThan(moved.startTime, december.addingTimeInterval(8 * 86_400))
        XCTAssertEqual(Calendar.campus.dateComponents(parts, from: moved.startTime),
                       Calendar.campus.dateComponents(parts, from: yoga.startTime))
        XCTAssertEqual(Calendar.campus.component(.weekday, from: moved.startTime), 5)
    }

    func testSavesAndPostsSurviveARelaunch() async throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "sparq-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: file) }
        let session = AuthSession(userId: "stu-alex", email: "alex.demo@vt.edu", token: "test")
        let first = LocalBackendService(database: try TestFixtures.seedDatabase(), savedStateURL: file)
        try await first.markEventInterested(session: session, eventId: "evt-vb-im")
        try await first.createEvent(session: session, draft: EventDraft(
            title: "Frisbee", location: "Drillfield", startTime: Date().addingTimeInterval(3600), interestId: "int-pickup"
        ))

        let second = LocalBackendService(database: try TestFixtures.seedDatabase(), savedStateURL: file)
        let events = try await second.fetchEvents(session: session).events
        XCTAssertEqual(events.first { $0.id == "evt-vb-im" }?.isInterested, true)
        XCTAssertEqual(events.filter { $0.title == "Frisbee" }.count, 1)
    }

    func testMarkEventInterestedRejectsUnenrolledStudent() async throws {
        let db = try TestFixtures.seedDatabase()
        let service = LocalBackendService(database: db)
        let session = AuthSession(userId: "stu-sug-00", email: "emerson.clark@vt.edu", token: "test")

        do {
            try await service.markEventInterested(session: session, eventId: "evt-vb-im")
            XCTFail("expected invalidRequest for unenrolled student")
        } catch let error as BackendError {
            if case .invalidRequest = error {
                // expected
            } else {
                XCTFail("unexpected BackendError: \(error)")
            }
        } catch {
            XCTFail("unexpected error: \(error)")
        }
    }
}
