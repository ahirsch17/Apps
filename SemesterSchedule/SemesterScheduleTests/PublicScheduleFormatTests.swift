import XCTest
@testable import SemesterSchedule

/// Public schedule layouts from school registrar guides, written with sample names.
/// The original student-portal paste stays covered by the golden tests.
final class PublicScheduleFormatTests: XCTestCase {
    private let end: Date = {
        var cal = Calendar(identifier: .gregorian)
        var c = DateComponents()
        c.year = 2026; c.month = 12; c.day = 11
        return cal.date(from: c)!
    }()

    private func parse(_ text: String) -> [EditableScheduleEvent] {
        ScheduleTextParser.parse(text, defaultSemesterEnd: end)
    }

    private func describe(_ events: [EditableScheduleEvent]) -> String {
        events.map { "\($0.title) | \($0.weekdays.sorted()) | \($0.location) | \($0.notes)" }.joined(separator: " || ")
    }

    func testOriginalPortalPasteStillFindsTheNursingMeetings() {
        let events = parse(StudentPortalPasteGoldenTests.portalPaste)
        XCTAssertGreaterThanOrEqual(events.count, 7)
        XCTAssertTrue(events.allSatisfy { $0.weekdays.isEmpty == false })
        XCTAssertTrue(events.contains { $0.notes.contains("20011") })
    }

    func testBannerDetailOneLineKeepsTheCourseAndRoom() {
        let events = parse("""
        College Algebra - MAT 110 - 11
        Associated Term: Fall 2026
        CRN: 1097
        Status: Registered
        Scheduled Meeting Times
        Class 4:00 pm - 5:50 pm TR Kunsela Hall C108 Aug 24, 2026 - Dec 10, 2026 Lecture
        """)
        XCTAssertEqual(events.count, 1, describe(events))
        XCTAssertTrue(events[0].title.contains("College Algebra"), describe(events))
        XCTAssertEqual(events[0].weekdays, [3, 5])
        XCTAssertEqual(events[0].startHour, 16)
        XCTAssertEqual(events[0].endHour, 17)
        XCTAssertEqual(events[0].endMinute, 50)
        XCTAssertTrue(events[0].location.contains("Kunsela"))
        XCTAssertFalse(events[0].location.contains("2026"))
        XCTAssertTrue(events[0].notes.contains("1097"))
    }

    func testBannerDetailStackedLinesKeepsTheRoom() {
        let events = parse("""
        College Algebra - MAT 110 - 11
        Associated Term: Fall 2026
        CRN: 1097
        Scheduled Meeting Times
        Class
        4:00 pm - 5:50 pm
        TR
        Kunsela Hall C108
        Aug 24, 2026 - Dec 10, 2026
        Lecture
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("MAT 110"))
        XCTAssertEqual(events[0].weekdays, [3, 5])
        XCTAssertTrue(events[0].location.contains("Kunsela"))
    }

    func testBannerDetailHybridKeepsBothMeetings() {
        let events = parse("""
        First-Year Composition - ENG 101 - 03H
        CRN: 1254
        Scheduled Meeting Times
        Class 12:00 pm - 1:50 pm MW ONLINE Course Aug 24, 2026 - Dec 10, 2026 Lecture
        Class 12:00 pm - 1:50 pm R Cayan Library Aug 24, 2026 - Dec 10, 2026 Lecture
        """)
        XCTAssertEqual(events.count, 2)
        XCTAssertTrue(events.allSatisfy { $0.title.contains("ENG 101") })
        XCTAssertTrue(events.contains { $0.weekdays == [2, 4] && $0.location.localizedCaseInsensitiveContains("online") }, describe(events))
        XCTAssertTrue(events.contains { $0.weekdays == [5] && $0.location.contains("Cayan") }, describe(events))
    }

    func testPeopleSoftLabeledDaysAndRoom() {
        let events = parse("""
        ACC 211 - FUNDAMENTALS IN ACCOUNTING
        Status: Enrolled
        Class Nbr: 40238
        Section: 02
        Component: Lecture
        Days & Times: MoTh 2:00PM - 3:20PM
        Room: Business Building 122
        Instructor: Avery Cole
        Start/End Date: 08/24/2026 - 12/11/2026
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("ACC 211"))
        XCTAssertEqual(events[0].weekdays, [2, 5])
        XCTAssertEqual(events[0].startHour, 14)
        XCTAssertEqual(events[0].startMinute, 0)
        XCTAssertEqual(events[0].endHour, 15)
        XCTAssertEqual(events[0].endMinute, 20)
        XCTAssertTrue(events[0].location.contains("Business Building"), describe(events))
    }

    func testPeopleSoftWeekLines() {
        let events = parse("""
        ACC 211-02 LEC (40238) MoTh 2:00PM - 3:20PM Business Building 122
        FIN 201-05 LDI (42628) Mo 6:00PM - 9:20PM Business Building 226
        POL 335-01 LWD (42225) TuFr 9:30AM - 10:50AM Social Sciences Building 223
        """)
        XCTAssertEqual(events.count, 3)
        let acc = events.first { $0.title.contains("ACC 211") }
        let fin = events.first { $0.title.contains("FIN 201") }
        let pol = events.first { $0.title.contains("POL 335") }
        XCTAssertEqual(acc?.weekdays, [2, 5])
        XCTAssertEqual(fin?.weekdays, [2])
        XCTAssertEqual(pol?.weekdays, [3, 6])
        XCTAssertTrue(acc?.location.contains("Business Building 122") == true)
        XCTAssertFalse(acc?.title.contains("MoTh") == true)
    }

    func testPeopleSoftTableRow() {
        let events = parse("""
        ASN 202 - Ottoman World
        Status: Enrolled
        Class Nbr Section Component Days & Times Room Instructor Start/End Date
        1068 0001 Lecture TuTh 11:55AM - 1:20PM Stern Hall 201 Avery Cole 08/24/2026 - 12/11/2026
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("ASN 202"))
        XCTAssertEqual(events[0].weekdays, [3, 5])
        XCTAssertEqual(events[0].startHour, 11)
        XCTAssertEqual(events[0].startMinute, 55)
        XCTAssertTrue(events[0].location.contains("Stern Hall"))
        XCTAssertFalse(events[0].location.contains("2026"))
    }

    func testWorkdayMeetingPattern() {
        let events = parse("""
        ENGL 130 - Academic Writing
        Meeting Patterns: LKH-202 | Monday, Wednesday, Friday | 10:10 AM - 11:00 AM
        Start Date: 08/24/2026
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("ENGL 130"), describe(events))
        XCTAssertEqual(events[0].weekdays, [2, 4, 6])
        XCTAssertEqual(events[0].startHour, 10)
        XCTAssertEqual(events[0].startMinute, 10)
        XCTAssertTrue(events[0].location.contains("LKH-202"), describe(events))
    }

    func testWorkdayShortDayAndPlaceOnTheNextLine() {
        let events = parse("""
        SOCA 102 - Cultural Anthropology
        Lecture
        Mon | 3:30 PM - 4:55 PM
        Virtual Campus
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("SOCA 102"), describe(events))
        XCTAssertEqual(events[0].weekdays, [2])
        XCTAssertEqual(events[0].startHour, 15)
        XCTAssertEqual(events[0].startMinute, 30)
        XCTAssertTrue(events[0].location.localizedCaseInsensitiveContains("virtual"))
    }

    func testColleagueMeetingInformation() {
        let events = parse("""
        LAW-007-B: Constitutional Law
        Registered
        Instructor: Cole, Avery
        Dates: 8/24/2026 to 12/11/2026
        Meeting Information
        Time: TTh 1:40 PM - 3:05 PM
        Dates: 8/24/2026 - 12/11/2026
        Location: McCarty Classroom 3
        """)
        XCTAssertEqual(events.count, 1)
        XCTAssertTrue(events[0].title.contains("Constitutional Law"), describe(events))
        XCTAssertEqual(events[0].weekdays, [3, 5])
        XCTAssertEqual(events[0].startHour, 13)
        XCTAssertEqual(events[0].startMinute, 40)
        XCTAssertTrue(events[0].location.contains("McCarty"), describe(events))
    }

    func testSyllabusSlashDaysAndDottedTimes() {
        let slash = parse("""
        CHEM 1035 General Chemistry
        Mon/Wed/Fri 9:05 AM - 9:55 AM
        Hahn Hall 100
        """)
        XCTAssertEqual(slash.count, 1)
        XCTAssertEqual(slash[0].weekdays, [2, 4, 6])
        XCTAssertTrue(slash[0].title.contains("CHEM 1035"))
        XCTAssertTrue(slash[0].location.contains("Hahn"))

        let dotted = parse("""
        HIST 1115 US History
        Tue/Thu 11:00 a.m. - 12:15 p.m.
        Major Williams 220
        """)
        XCTAssertEqual(dotted.count, 1)
        XCTAssertEqual(dotted[0].weekdays, [3, 5])
        XCTAssertEqual(dotted[0].startHour, 11)
        XCTAssertEqual(dotted[0].endHour, 12)
        XCTAssertEqual(dotted[0].endMinute, 15)
        XCTAssertTrue(dotted[0].location.contains("Williams"))
    }

    func testBannerLabeledMeetingRowKeepsTheRoom() {
        let events = parse("""
        College Algebra - MAT 110 - 11
        Associated Term: Fall 2026
        CRN: 1097
        Status: Registered
        Scheduled Meeting Times
        Type: Class | Time: 4:00 pm - 5:50 pm | Days: TR | Where: Kunsela Hall C108 | Date Range: Aug 24, 2026 - Dec 10, 2026 | Schedule Type: Lecture
        """)
        XCTAssertEqual(events.count, 1, describe(events))
        XCTAssertTrue(events[0].title.contains("MAT 110"), describe(events))
        XCTAssertEqual(events[0].weekdays, [3, 5])
        XCTAssertEqual(events[0].location, "Kunsela Hall C108")
        XCTAssertEqual(events[0].startHour, 16)
    }

    func testBannerStackedLabeledFieldsKeepTheRoom() {
        let events = parse("""
        Survey of Media Production Modes - 11283 - CFV 123 - 02
        CRN: 11283
        Scheduled Meeting Times
        Type: Class
        Time: 3:00 pm - 4:50 pm
        Days: MW
        Where: Lake Superior Hall 174
        Date Range: Aug 26, 2026 - Dec 14, 2026
        Schedule Type: Lecture and Discussion
        """)
        XCTAssertEqual(events.count, 1, describe(events))
        XCTAssertTrue(events[0].title.contains("CFV 123"), describe(events))
        XCTAssertEqual(events[0].weekdays, [2, 4])
        XCTAssertTrue(events[0].location.contains("Superior"), describe(events))
    }

    func testPeopleSoftStudentCenterStack() {
        let events = parse("""
        This Week's Schedule
        AMM 108-01; LEC (32273)
        MoWeFr 11:45AM - 12:50PM
        24C 1228
        ENG 104-07; LEC (30281)
        MoWeFr 2:15PM - 3:20PM
        1 306
        """)
        XCTAssertEqual(events.count, 2, describe(events))
        let amm = events.first { $0.title.contains("AMM 108") }
        XCTAssertEqual(amm?.weekdays, [2, 4, 6], describe(events))
        XCTAssertEqual(amm?.startHour, 11)
        XCTAssertEqual(amm?.startMinute, 45)
        XCTAssertTrue(amm?.location.contains("1228") == true, describe(events))
    }

    func testPeopleSoftSectionBlockWithMoWeFr() {
        let events = parse("""
        COMM 1000 - Oral Communication
        Section 01-LEC(2165)
        Days & Times: MoWeFr 8:00AM - 8:50AM
        Room: Lang Hall 222
        Meeting Dates: 08/26/2026 - 12/13/2026
        """)
        XCTAssertEqual(events.count, 1, describe(events))
        XCTAssertTrue(events[0].title.contains("COMM 1000"), describe(events))
        XCTAssertEqual(events[0].weekdays, [2, 4, 6])
        XCTAssertTrue(events[0].location.contains("Lang"))
    }

    func testPeopleSoftShoppingCartRow() {
        let events = parse("""
        ECON 251-01 (6383) | Economics & the Arts | MoWeFr 11:15AM - 12:10PM | Gulick Hall 206B
        ENG 200-01 (5754) | Critical Methods | TuTh 11:55AM - 1:20PM | TBA
        """)
        XCTAssertEqual(events.count, 2, describe(events))
        let econ = events.first { $0.title.contains("ECON 251") }
        XCTAssertEqual(econ?.weekdays, [2, 4, 6], describe(events))
        XCTAssertTrue(econ?.location.contains("Gulick") == true, describe(events))
    }
}

final class SampleScheduleTests: XCTestCase {
    func testSampleScheduleFindsEveryClassReadyToExport() {
        let events = ScheduleTextParser.parse(SampleSchedule.text, defaultSemesterEnd: nil)
        XCTAssertEqual(Set(events.map(\.title)), ["Biology", "Calculus", "Painting", "History", "Robotics", "Ecology"])
        XCTAssertEqual(CalendarEventPlanner.blueprints(from: events).count, 6)
    }
}
