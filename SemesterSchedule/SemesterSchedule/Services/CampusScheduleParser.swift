import Foundation

/// Clock text some schools print with periods: `11:00 a.m.`
enum ScheduleClock {
    private static let dottedMeridiem = try! NSRegularExpression(
        pattern: #"(\d{1,2}(?::\d{2})?)\s*([AaPp])\.?\s*[Mm]\."#
    )

    static func normalizeMeridiem(_ raw: String) -> String {
        let text = NSMutableString(string: raw)
        dottedMeridiem.replaceMatches(
            in: text,
            options: [],
            range: NSRange(location: 0, length: text.length),
            withTemplate: "$1 $2M"
        )
        return text as String
    }
}

/// Day codes used on PeopleSoft, Workday, and syllabus lines: `MoTh`, `TuFr`, `Mon/Wed/Fri`.
enum ScheduleDayCodes {
    private static let glued = try! NSRegularExpression(
        pattern: #"\b(?:Mo|Tu|We|Th|Fr|Sa|Su){2,}\b"#,
        options: [.caseInsensitive]
    )
    private static let shortWord = try! NSRegularExpression(
        pattern: #"\b(Mon|Tue|Wed|Thu|Fri|Sat|Sun)\b"#,
        options: [.caseInsensitive]
    )
    /// A lone PeopleSoft day, only when a clock follows: `Mo 6:00PM`.
    private static let loneBeforeTime = try! NSRegularExpression(
        pattern: #"\b(Mo|Tu|We|Th|Fr|Sa|Su)\b(?=\s*\|?\s*\d)"#,
        options: [.caseInsensitive]
    )
    /// Uppercase subject codes only, so `to 12` and `Building 122` are not courses.
    private static let courseLine = try! NSRegularExpression(
        pattern: #"\b[A-Z]{2,8}(?:-\d{2,4}|\s+\d{2,4})[A-Z]?\b"#
    )

    static func days(in text: String) -> Set<Int> {
        var set = Set<Int>()
        let ns = text as NSString
        let full = NSRange(location: 0, length: ns.length)

        glued.enumerateMatches(in: text, options: [], range: full) { match, _, _ in
            guard let match, let range = Range(match.range, in: text) else { return }
            set.formUnion(expandGlued(String(text[range])))
        }
        shortWord.enumerateMatches(in: text, options: [], range: full) { match, _, _ in
            guard let match, let range = Range(match.range(at: 1), in: text) else { return }
            if let day = shortName(String(text[range])) { set.insert(day) }
        }
        loneBeforeTime.enumerateMatches(in: text, options: [], range: full) { match, _, _ in
            guard let match, let range = Range(match.range(at: 1), in: text) else { return }
            if let day = shortName(String(text[range])) { set.insert(day) }
        }
        return set
    }

    static func strippingDayCodes(from text: String) -> String {
        var t = text
        for pattern in [
            #"\b(?:Mo|Tu|We|Th|Fr|Sa|Su){2,}\b"#,
            #"\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)(?:\s*/\s*(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun))+\b"#,
            #"\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)\b"#,
            #"\b(?:Mo|Tu|Th|Fr|Sa|Su)\b"#,
        ] {
            t = t.replacingOccurrences(of: pattern, with: "", options: [.regularExpression, .caseInsensitive])
        }
        t = t.replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func looksLikeCourseLine(_ line: String) -> Bool {
        let lower = line.lowercased()
        let blocked = [
            "start date", "end date", "start/end", "associated term", "class nbr",
            "days &", "days and", "meeting pattern", "room:", "location:", "instructor:",
            "dates:", "status:", "component:", "section:", "credits:", "units:",
            "time:", "assigned instructor", "grade mode", "campus:", "level:",
        ]
        if blocked.contains(where: { lower.hasPrefix($0) }) { return false }
        let ns = line as NSString
        return courseLine.firstMatch(in: line, options: [], range: NSRange(location: 0, length: ns.length)) != nil
    }

    private static func expandGlued(_ token: String) -> Set<Int> {
        var set = Set<Int>()
        let chars = Array(token.uppercased())
        var i = 0
        while i + 1 < chars.count {
            let pair = String(chars[i]) + String(chars[i + 1])
            if let day = shortName(pair) { set.insert(day) }
            i += 2
        }
        return set
    }

    private static func shortName(_ raw: String) -> Int? {
        switch raw.lowercased() {
        case "su", "sun": return 1
        case "mo", "mon": return 2
        case "tu", "tue": return 3
        case "we", "wed": return 4
        case "th", "thu": return 5
        case "fr", "fri": return 6
        case "sa", "sat": return 7
        default: return nil
        }
    }
}

/// Readers for school schedule pages that are not the original student-portal paste.
enum CampusScheduleParser {
    static func parseIfRecognized(_ text: String, defaultSemesterEnd: Date?) -> [EditableScheduleEvent]? {
        let end = defaultSemesterEnd ?? Calendar.current.date(byAdding: .month, value: 4, to: Date()) ?? Date()
        let start = Calendar.current.date(byAdding: .month, value: -4, to: end) ?? end
        let lower = text.lowercased()

        let events: [EditableScheduleEvent]
        if lower.contains("scheduled meeting times") {
            events = parseBannerDetail(text, start: start, end: end)
        } else if lower.contains("days & times") || lower.contains("days and times") || lower.contains("class nbr") {
            events = parsePeopleSoft(text, start: start, end: end)
        } else if lower.contains("meeting pattern") {
            events = parseWorkday(text, start: start, end: end)
        } else if lower.contains("meeting information") {
            events = parseColleague(text, start: start, end: end)
        } else {
            return nil
        }
        return events.isEmpty ? nil : events
    }

    // MARK: - Banner detail schedule

    private static func parseBannerDetail(_ text: String, start: Date, end: Date) -> [EditableScheduleEvent] {
        let lines = lines(of: text)
        var out: [EditableScheduleEvent] = []
        var title = "Class"
        var crn = ""
        var i = 0
        while i < lines.count {
            let line = lines[i]
            if isBannerCourseHeading(line) {
                title = line
            }
            if let found = firstCapture(#"(?i)\bCRN:\s*(\d+)"#, in: line) {
                crn = found
            }
            if let times = clockRange(in: line) {
                var days = daysOnMeetingLine(line)
                var location = labeledWhere(in: line) ?? locationAfterTime(line)
                if days.isEmpty {
                    var look = i + 1
                    while look < lines.count, look <= i + 4 {
                        let next = lines[look]
                        if isBannerCourseHeading(next) || clockRange(in: next) != nil { break }
                        if days.isEmpty, isDayLine(next) {
                            days = meetingDays(in: next)
                        } else if location.isEmpty || looksLikeRoom(location) == false, let whereRoom = labeledWhere(in: next) {
                            location = whereRoom
                        } else if location.isEmpty, looksLikeRoom(next) {
                            location = next
                        }
                        look += 1
                    }
                }
                if days.isEmpty == false {
                    out.append(event(title: title, location: cleanRoom(location), notes: crnNote(crn), days: days, times: times, start: start, end: end))
                }
            }
            i += 1
        }
        return out
    }

    private static func isBannerCourseHeading(_ line: String) -> Bool {
        guard clockRange(in: line) == nil else { return false }
        return ScheduleDayCodes.looksLikeCourseLine(line)
    }

    // MARK: - PeopleSoft

    private static func parsePeopleSoft(_ text: String, start: Date, end: Date) -> [EditableScheduleEvent] {
        let lines = lines(of: text)
        var out: [EditableScheduleEvent] = []
        var title = "Class"
        var classNbr = ""
        var pendingDays = Set<Int>()
        var pendingTimes: Clock?
        var pendingRoom = ""
        var pendingStart = start
        var pendingEnd = end

        func flush() {
            guard let times = pendingTimes, pendingDays.isEmpty == false else { return }
            out.append(event(
                title: title,
                location: pendingRoom,
                notes: classNbr.isEmpty ? "" : "Class \(classNbr)",
                days: pendingDays,
                times: times,
                start: pendingStart,
                end: pendingEnd
            ))
            pendingDays = []
            pendingTimes = nil
            pendingRoom = ""
        }

        for line in lines {
            if ScheduleDayCodes.looksLikeCourseLine(line), clockRange(in: line) == nil, line.lowercased().contains("class nbr") == false {
                flush()
                title = line
                classNbr = ""
                pendingStart = start
                pendingEnd = end
            }
            if let nbr = firstCapture(#"(?i)class nbr:\s*(\d+)"#, in: line) {
                classNbr = nbr
            }
            if line.lowercased().hasPrefix("days & times") || line.lowercased().hasPrefix("days and times") {
                flush()
                pendingDays = meetingDays(in: line)
                pendingTimes = clockRange(in: line)
            } else if let row = peopleSoftTableRow(line) {
                flush()
                classNbr = row.nbr
                pendingDays = row.days
                pendingTimes = row.times
                pendingRoom = row.room
                if let dates = row.dates {
                    pendingStart = dates.start
                    pendingEnd = dates.end
                }
                flush()
            }
            if line.lowercased().hasPrefix("room:") {
                pendingRoom = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
            }
            if line.lowercased().hasPrefix("start/end date"), let dates = slashDates(in: line) {
                pendingStart = dates.start
                pendingEnd = dates.end
            }
        }
        flush()
        return out
    }

    private static func peopleSoftTableRow(_ line: String) -> (nbr: String, days: Set<Int>, times: Clock, room: String, dates: (start: Date, end: Date)?)? {
        guard let times = clockRange(in: line) else { return nil }
        let days = meetingDays(in: line)
        guard days.isEmpty == false else { return nil }
        guard let nbr = firstCapture(#"^(\d{3,6})\b"#, in: line) else { return nil }
        var room = locationAfterTime(line)
        if let dates = slashDates(in: line) {
            room = room.replacingOccurrences(
                of: #"\d{1,2}/\d{1,2}/\d{2,4}\s*-\s*\d{1,2}/\d{1,2}/\d{2,4}"#,
                with: "",
                options: .regularExpression
            )
            // Instructor names sit between the room and the dates. Keep the room words only.
            room = room.replacingOccurrences(of: #"\s+[A-Z][a-z]+(?:\s+[A-Z][a-z]+)+\s*$"#, with: "", options: .regularExpression)
            room = room.trimmingCharacters(in: .whitespaces)
            return (nbr, days, times, room, dates)
        }
        return (nbr, days, times, room.trimmingCharacters(in: .whitespaces), nil)
    }

    // MARK: - Workday

    private static func parseWorkday(_ text: String, start: Date, end: Date) -> [EditableScheduleEvent] {
        let lines = lines(of: text)
        var out: [EditableScheduleEvent] = []
        var title = "Class"
        for (i, line) in lines.enumerated() {
            if ScheduleDayCodes.looksLikeCourseLine(line), clockRange(in: line) == nil {
                title = line
            }
            let lower = line.lowercased()
            let meetingLine = lower.contains("meeting pattern") || (clockRange(in: line) != nil && meetingDays(in: line).isEmpty == false)
            guard meetingLine, let times = clockRange(in: line) else { continue }
            let days = meetingDays(in: line)
            guard days.isEmpty == false else { continue }
            var location = workdayRoom(in: line)
            if location.isEmpty, i + 1 < lines.count, looksLikeRoom(lines[i + 1]) {
                location = lines[i + 1]
            }
            out.append(event(title: title, location: location, notes: "", days: days, times: times, start: start, end: end))
        }
        return out
    }

    private static func workdayRoom(in line: String) -> String {
        let parts = line.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
        if parts.count >= 2 {
            let room = parts[0]
                .replacingOccurrences(of: #"(?i)meeting patterns?:\s*"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespaces)
            if room.isEmpty == false, clockRange(in: room) == nil, meetingDays(in: room).isEmpty {
                return room
            }
        }
        return ""
    }

    // MARK: - Colleague

    private static func parseColleague(_ text: String, start: Date, end: Date) -> [EditableScheduleEvent] {
        let lines = lines(of: text)
        var out: [EditableScheduleEvent] = []
        var title = "Class"
        var pendingDays = Set<Int>()
        var pendingTimes: Clock?
        var pendingRoom = ""
        var pendingStart = start
        var pendingEnd = end

        func flush() {
            guard let times = pendingTimes, pendingDays.isEmpty == false else { return }
            out.append(event(title: title, location: pendingRoom, notes: "", days: pendingDays, times: times, start: pendingStart, end: pendingEnd))
            pendingDays = []
            pendingTimes = nil
            pendingRoom = ""
        }

        for line in lines {
            if line.contains(":"), ScheduleDayCodes.looksLikeCourseLine(line), line.lowercased().hasPrefix("time:") == false {
                flush()
                title = line
                pendingStart = start
                pendingEnd = end
            }
            if line.lowercased().hasPrefix("time:") {
                flush()
                pendingDays = meetingDays(in: line)
                pendingTimes = clockRange(in: line)
            }
            if line.lowercased().hasPrefix("location:") {
                pendingRoom = String(line.dropFirst(9)).trimmingCharacters(in: .whitespaces)
            }
            if line.lowercased().hasPrefix("dates:"), let dates = slashDates(in: line) {
                pendingStart = dates.start
                pendingEnd = dates.end
            }
        }
        flush()
        return out
    }

    // MARK: - Shared

    private struct Clock {
        var startHour: Int
        var startMinute: Int
        var endHour: Int
        var endMinute: Int
    }

    private static let timePattern = try! NSRegularExpression(
        pattern: #"(\d{1,2}(?::\d{2})?\s*[AP]M)\s*(?:-|–|—|to)\s*(\d{1,2}(?::\d{2})?\s*[AP]M)"#,
        options: [.caseInsensitive]
    )

    private static func lines(of text: String) -> [String] {
        text.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.isEmpty == false }
    }

    private static func clockRange(in line: String) -> Clock? {
        let normalized = line.replacingOccurrences(
            of: #"(\d{1,2}:\d{2})([AP]M)"#,
            with: "$1 $2",
            options: [.regularExpression, .caseInsensitive]
        )
        let ns = normalized as NSString
        guard let match = timePattern.firstMatch(in: normalized, options: [], range: NSRange(location: 0, length: ns.length)),
              match.numberOfRanges >= 3,
              let r0 = Range(match.range(at: 1), in: normalized),
              let r1 = Range(match.range(at: 2), in: normalized),
              let t0 = parseClock(String(normalized[r0])),
              let t1 = parseClock(String(normalized[r1]))
        else { return nil }
        return Clock(startHour: t0.hour, startMinute: t0.minute, endHour: t1.hour, endMinute: t1.minute)
    }

    private static func parseClock(_ raw: String) -> (hour: Int, minute: Int)? {
        let text = raw.trimmingCharacters(in: .whitespaces)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        for format in ["h:mm a", "h a"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: text) {
                return (calendar.component(.hour, from: date), calendar.component(.minute, from: date))
            }
        }
        return nil
    }

    private static func meetingDays(in line: String) -> Set<Int> {
        var set = ScheduleDayCodes.days(in: line).union(abbrevDays(line))
        let lower = line.lowercased()
        let names: [(String, Int)] = [
            ("sunday", 1), ("monday", 2), ("tuesday", 3), ("wednesday", 4),
            ("thursday", 5), ("friday", 6), ("saturday", 7),
        ]
        for (name, day) in names where lower.contains(name) {
            set.insert(day)
        }
        return set
    }

    private static func abbrevDays(_ line: String) -> Set<Int> {
        let pattern = try! NSRegularExpression(
            pattern: #"\b(MTWRF|MTWR|MWF|TTH|TR|MW|WF|MF|[MTWRF]{1,5})\b"#,
            options: [.caseInsensitive]
        )
        let ns = line as NSString
        var set = Set<Int>()
        pattern.enumerateMatches(in: line, options: [], range: NSRange(location: 0, length: ns.length)) { match, _, _ in
            guard let match, let range = Range(match.range, in: line) else { return }
            if let days = LooseScheduleParser.parseAbbrevDays(String(line[range])) {
                set.formUnion(days)
            }
        }
        return set
    }

    private static func daysOnMeetingLine(_ line: String) -> Set<Int> {
        meetingDays(in: line)
    }

    private static func isDayLine(_ line: String) -> Bool {
        let days = meetingDays(in: line)
        guard days.isEmpty == false else { return false }
        let unlabeled = line.replacingOccurrences(of: #"(?i)^\s*days\s*:\s*"#, with: "", options: .regularExpression)
        let stripped = ScheduleDayCodes.strippingDayCodes(from: unlabeled)
            .replacingOccurrences(of: #"\b[MTWRF]+\b"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndPunctuation)
        return stripped.isEmpty
    }

    /// `Where: Kunsela Hall C108` on a Banner meeting row or its own line.
    private static func labeledWhere(in line: String) -> String? {
        guard let room = firstCapture(#"(?i)\bWhere\s*:\s*([^|]+)"#, in: line) else { return nil }
        let cleaned = room
            .replacingOccurrences(of: #"(?i)\s*(Date Range|Schedule Type|Instructors)\s*:.*$"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndPunctuation)
        return cleaned.isEmpty ? nil : cleaned
    }

    private static func locationAfterTime(_ line: String) -> String {
        let normalized = line.replacingOccurrences(
            of: #"(\d{1,2}:\d{2})([AP]M)"#,
            with: "$1 $2",
            options: [.regularExpression, .caseInsensitive]
        )
        let ns = normalized as NSString
        guard let match = timePattern.firstMatch(in: normalized, options: [], range: NSRange(location: 0, length: ns.length)),
              let span = Range(match.range, in: normalized)
        else { return "" }
        var rest = String(normalized[span.upperBound...])
        rest = ScheduleDayCodes.strippingDayCodes(from: rest)
        rest = rest.replacingOccurrences(of: #"^\s*[MTWRF]{1,5}\b"#, with: "", options: .regularExpression)
        return cleanRoom(rest)
    }

    private static func cleanRoom(_ raw: String) -> String {
        var t = raw
        t = t.replacingOccurrences(
            of: #"\b(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:t(?:ember)?)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+\d{1,2},\s+\d{4}.*$"#,
            with: "",
            options: [.regularExpression, .caseInsensitive]
        )
        t = t.replacingOccurrences(of: #"\b(?:Lecture|Laboratory|Lab|Class|Seminar)\b.*$"#, with: "", options: [.regularExpression, .caseInsensitive])
        t = t.replacingOccurrences(of: #"(?i)\b(?:Days|Where|Date Range|Schedule Type|Instructors|Type|Time)\s*:"#, with: "", options: .regularExpression)
        return t.trimmingCharacters(in: .whitespacesAndPunctuation)
    }

    private static func looksLikeRoom(_ line: String) -> Bool {
        let lower = line.lowercased()
        if clockRange(in: line) != nil { return false }
        if isDayLine(line) { return false }
        if lower.hasPrefix("lecture") || lower.hasPrefix("instructor") || lower.hasPrefix("status") { return false }
        if lower.contains("scheduled meeting") { return false }
        return line.count >= 2 && line.count <= 60
    }

    private static func slashDates(in line: String) -> (start: Date, end: Date)? {
        guard let startText = firstCapture(#"(\d{1,2}/\d{1,2}/\d{2,4})"#, in: line) else { return nil }
        let rest = line.components(separatedBy: startText).dropFirst().joined(separator: startText)
        guard let endText = firstCapture(#"(\d{1,2}/\d{1,2}/\d{2,4})"#, in: rest) else { return nil }
        guard let start = parseSlashDate(startText), let end = parseSlashDate(endText) else { return nil }
        return (start, end)
    }

    private static func parseSlashDate(_ text: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = text.split(separator: "/").last?.count == 2 ? "M/d/yy" : "M/d/yyyy"
        return formatter.date(from: text)
    }

    private static func firstCapture(_ pattern: String, in line: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = line as NSString
        guard let match = regex.firstMatch(in: line, options: [], range: NSRange(location: 0, length: ns.length)),
              match.numberOfRanges >= 2,
              let range = Range(match.range(at: 1), in: line)
        else { return nil }
        return String(line[range])
    }

    private static func crnNote(_ crn: String) -> String {
        crn.isEmpty ? "" : "CRN \(crn)"
    }

    private static func event(
        title: String,
        location: String,
        notes: String,
        days: Set<Int>,
        times: Clock,
        start: Date,
        end: Date
    ) -> EditableScheduleEvent {
        EditableScheduleEvent(
            title: title,
            location: location,
            notes: notes,
            semesterStart: start,
            semesterEnd: end,
            weekdays: days,
            startHour: times.startHour,
            startMinute: times.startMinute,
            endHour: times.endHour,
            endMinute: times.endMinute
        )
    }
}

private extension CharacterSet {
    static let whitespacesAndPunctuation = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
}
