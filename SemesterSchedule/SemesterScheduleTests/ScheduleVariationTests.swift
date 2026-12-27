import XCTest
@testable import SemesterSchedule

/// Extra registrar surface forms beyond the original Banner / VT / table / grid fixtures.
final class ScheduleVariationTests: XCTestCase {

    private static let semesterEnd: Date = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.current
        var c = DateComponents()
        c.year = 2026; c.month = 12; c.day = 11
        return cal.date(from: c)!
    }()

    func testTuThSlashDays() {
        let fixture = "21905 MUS 3064 Digital Sound Manipulation 9:30 AM - 10:45 AM Tu/Th LIBR 121"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
    }

    func testMWFWithSlashes() {
        let fixture = "22678 MATH 2114 Intro to Linear Algebra 9:00 AM - 9:50 AM M/W/F MCCH 311"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([2, 4, 6]))
    }

    func testTwentyFourHourTableRow() {
        let fixture = "22774 CS 4094 Computer Science Capstone 12:30-13:45 TR ONLINE"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].startHour, 12)
        XCTAssertEqual(events[0].startMinute, 30)
        XCTAssertEqual(events[0].endHour, 13)
        XCTAssertEqual(events[0].endMinute, 45)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
    }

    func testEnDashTimeRange() {
        let fixture = "21937 CS 4944 Seminar 2:30 PM – 3:20 PM F MCB 100"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].startHour, 14)
        XCTAssertEqual(events[0].endHour, 15)
        XCTAssertEqual(events[0].endMinute, 20)
    }

    func testISODateRangeBanner() {
        let fixture = """
Algorithms | CS 4104 Section 01
Registered
2026-08-24 -- 2026-12-11
Monday
   10:00 AM - 11:15 AM Type: Class Location: Main Campus Building: McBryde Room: 100
Instructor: Test, Prof (Primary)
CRN: 33333
"""
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: nil)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([2]))
        XCTAssertTrue(events[0].title.contains("Algorithms") || events[0].title.contains("4104"))
        XCTAssertTrue(events[0].notes.contains("33333"))
    }

    func testTTHBundle() {
        let fixture = "21905 MUS 3064 Digital Sound Manipulation 9:30 AM - 10:45 AM TTH LIBR 121"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
    }

    func testLowercaseDayCodes() {
        let fixture = "22774 CS 4094 Capstone 12:30 PM - 1:45 PM tr ONLINE"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
    }

    func testThroughDateRange() {
        let fixture = """
Algorithms | CS 4104 Section 01
Registered
08/24/2026 through 12/11/2026
Wednesday
   2:00 PM - 3:15 PM Type: Class Location: Main Campus Building: McBryde Room: 100
CRN: 44444
"""
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: nil)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([4]))
        XCTAssertTrue(events[0].notes.contains("44444"))
    }

    func testNoSpaceAmPmGlue() {
        let fixture = "21937 CS 4944 Seminar 2:30PM-3:20PM F MCB 100"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].startHour, 14)
        XCTAssertEqual(events[0].endHour, 15)
        XCTAssertEqual(events[0].endMinute, 20)
    }

    func testInstructorEmailKeptForCalendarNotes() {
        let line = "Instructor: Whitlock, Nora (mailto:instructor@example.edu) (Primary)"
        let formatted = ScheduleNoteFormatting.instructorDisplay(from: line)
        XCTAssertEqual(formatted, "Whitlock, Nora — instructor@example.edu")
        XCTAssertFalse(formatted?.localizedCaseInsensitiveContains("mailto") == true)
    }

    func testSyllabusStyleTwoLineClass() {
        let fixture = """
        CS 2114 Data Structures
        TR 12:30 PM - 1:45 PM Goodwin 135
        """
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
        XCTAssertEqual(events[0].startHour, 12)
        XCTAssertEqual(events[0].startMinute, 30)
        XCTAssertTrue(events[0].title.contains("2114") || events[0].title.lowercased().contains("data"))
        XCTAssertTrue(events[0].location.lowercased().contains("goodwin"))
    }

    func testCanvasStyleFullWeekdayNames() {
        let fixture = """
        Public Speaking
        Tuesday/Thursday 6:00 PM – 8:50 PM
        Shanks 160
        """
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([3, 5]))
        XCTAssertEqual(events[0].startHour, 18)
        XCTAssertEqual(events[0].endHour, 20)
        XCTAssertEqual(events[0].endMinute, 50)
    }

    func testOneLineWithoutCRN() {
        let fixture = "MATH 2114 Linear Algebra MWF 9:00 AM - 9:50 AM McBryde 100"
        let events = ScheduleTextParser.parse(fixture, defaultSemesterEnd: Self.semesterEnd)
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].weekdays, Set([2, 4, 6]))
        XCTAssertEqual(events[0].startHour, 9)
        XCTAssertEqual(events[0].endMinute, 50)
        XCTAssertTrue(events[0].title.lowercased().contains("algebra") || events[0].title.contains("2114"))
    }

    func testLoneDayLetterStaysOutOfTheTitle() {
        let events = ScheduleTextParser.parse("CHEM 1035 Lab R 2:00pm-4:50pm Hahn 200", defaultSemesterEnd: nil)
        XCTAssertEqual(events.first?.title, "CHEM 1035 Lab")
        XCTAssertEqual(events.first?.weekdays, [5])
    }
}
