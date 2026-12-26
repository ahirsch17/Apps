import Foundation

/// In-process backend backed by bundled `seed_data.json`. Drop-in replacement for `RemoteBackendService`.
actor LocalBackendService: SparqBackendServicing {
    private var database: SeedDatabase
    private var friendRequests: [FriendRequest]
    private var friendships: [Friendship]
    private var presenceByStudentId: [String: PresenceRecord]
    private var plans: [Plan]
    private var campusEvents: [CampusEvent]
    private var studentProfiles: [StudentProfile]
    private var eventParticipations: [EventParticipation]
    private var partnerProfiles: [PartnerSeekingProfile]
    private var shareFreeTimeWithByStudentId: [String: Set<String>] = [:]
    private var activeModeByStudentId: [String: (mode: ActivityMode, expiresAt: Date)] = [:]
    private let deviceContactsProvider: any DeviceContactsProviding
    private let savedStateURL: URL?

    /// What this person did in the demo: saves, posts, friends and interests. The seed file never changes.
    private struct SavedState: Codable {
        var friendRequests: [FriendRequest]
        var friendships: [Friendship]
        var postedEvents: [CampusEvent]
        var studentProfiles: [StudentProfile]
        var eventParticipations: [EventParticipation]
        var partnerProfiles: [PartnerSeekingProfile]
    }

    init(database: SeedDatabase, deviceContactsProvider: any DeviceContactsProviding = SimulatedDeviceContactsProvider(), savedStateURL: URL? = nil) {
        self.savedStateURL = savedStateURL
        self.deviceContactsProvider = deviceContactsProvider
        self.database = database
        self.friendRequests = database.friendRequests
        self.friendships = database.friendships
        self.presenceByStudentId = Dictionary(uniqueKeysWithValues: database.presence.map { ($0.studentId, $0) })
        self.plans = database.plans
        self.campusEvents = database.campusEvents.map { $0.rolledForward(from: Date()) }
        self.studentProfiles = database.studentProfiles
        self.eventParticipations = database.eventParticipations
        self.partnerProfiles = database.partnerProfiles

        guard let savedStateURL, let data = try? Data(contentsOf: savedStateURL),
              let saved = try? JSONDecoder().decode(SavedState.self, from: data) else { return }
        friendRequests = saved.friendRequests
        friendships = saved.friendships
        campusEvents += saved.postedEvents
        studentProfiles = saved.studentProfiles
        eventParticipations = saved.eventParticipations
        partnerProfiles = saved.partnerProfiles
    }

    private func persist() {
        guard let savedStateURL else { return }
        let seeded = Set(database.campusEvents.map(\.id))
        let state = SavedState(
            friendRequests: friendRequests,
            friendships: friendships,
            postedEvents: campusEvents.filter { !seeded.contains($0.id) },
            studentProfiles: studentProfiles,
            eventParticipations: eventParticipations,
            partnerProfiles: partnerProfiles
        )
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: savedStateURL, options: .atomic)
        }
    }

    static func live() throws -> LocalBackendService {
        let folder = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return LocalBackendService(
            database: try SeedDataLoader.loadFromBundle(),
            savedStateURL: folder.appending(path: "demo-state.json")
        )
    }

    func fetchLoginCandidates() async -> [Student] {
        Array(database.students.prefix(LocalDemoConfiguration.loginCandidateLimit))
    }

    func login(email: String, password: String?) async throws -> AuthSession {
        guard let me = database.students.first(where: { $0.email.lowercased() == email.lowercased() }) else {
            throw BackendError.userNotFound
        }
        if let password, !password.isEmpty, password != LocalDemoConfiguration.demoPassword {
            throw BackendError.server(message: "Incorrect password.")
        }
        return AuthSession(userId: me.id, email: me.email, token: "local-\(me.id)")
    }

    func loginWithSSO(email: String) async throws -> AuthSession {
        guard email.lowercased().hasSuffix("@vt.edu") else {
            throw BackendError.server(message: "SSO requires a @vt.edu email.")
        }
        return try await login(email: email, password: nil)
    }

    func submitConsent(session: AuthSession) async throws {
        _ = session
    }

    func activateNewUser(email: String, code: String) async throws -> AuthSession {
        guard code == LocalDemoConfiguration.activationCode else {
            throw BackendError.server(message: "Invalid activation code.")
        }
        guard let me = database.students.first(where: { $0.email.lowercased() == email.lowercased() }) else {
            throw BackendError.userNotFound
        }
        return AuthSession(userId: me.id, email: me.email, token: "local-\(me.id)")
    }

    func searchSections(query: String) async -> [CourseSection] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return [] }
        return database.sections.filter { section in
            section.courseCode.lowercased().contains(trimmed)
                || section.courseName.lowercased().contains(trimmed)
                || section.sectionId.lowercased().contains(trimmed)
                || section.sectionLabel.lowercased().contains(trimmed)
        }
        .sorted { $0.courseCode < $1.courseCode }
    }

    func refreshDashboard(session: AuthSession) async throws -> DashboardData {
        try await dashboard(for: session.userId)
    }

    func sendFriendRequest(session: AuthSession, to studentId: String) async throws {
        defer { persist() }
        let from = session.userId
        guard from != studentId else { throw BackendError.invalidRequest }

        let alreadyFriends = friendships.contains {
            ($0.studentA == from && $0.studentB == studentId) || ($0.studentA == studentId && $0.studentB == from)
        }
        if alreadyFriends { return }

        let pendingAlready = friendRequests.contains {
            (($0.fromStudentId == from && $0.toStudentId == studentId) || ($0.fromStudentId == studentId && $0.toStudentId == from))
            && $0.status == "pending"
        }
        if pendingAlready { return }

        friendRequests.append(
            FriendRequest(
                id: "req-\(UUID().uuidString.prefix(8))",
                fromStudentId: from,
                toStudentId: studentId,
                status: "pending",
                createdAt: Date()
            )
        )
    }

    func acceptFriendRequest(session: AuthSession, requestId: String) async throws {
        defer { persist() }
        guard let idx = friendRequests.firstIndex(where: {
            $0.id == requestId && $0.toStudentId == session.userId && $0.status == "pending"
        }) else {
            throw BackendError.invalidRequest
        }
        let req = friendRequests[idx]
        friendRequests[idx].status = "accepted"
        friendships.append(Friendship(studentA: req.fromStudentId, studentB: req.toStudentId, status: "accepted"))
    }

    func setPresence(session: AuthSession, status: PresenceStatus, activity: String) async throws {
        guard var presence = presenceByStudentId[session.userId] else {
            throw BackendError.userNotFound
        }
        presence.status = status
        presence.activity = activity
        presence.lastUpdated = Date()
        presenceByStudentId[session.userId] = presence
    }

    func setActivityMode(session: AuthSession, mode: ActivityMode) async throws {
        let expires = Date().addingTimeInterval(mode.defaultDuration)
        activeModeByStudentId[session.userId] = (mode, expires)
        try await setPresence(
            session: session,
            status: mode.presenceStatus,
            activity: mode.label
        )
    }

    func fetchEvents(session: AuthSession) async throws -> EventsData {
        try eventsData(for: session.userId)
    }

    func markEventInterested(session: AuthSession, eventId: String) async throws {
        defer { persist() }
        // Same rule as the API: saving needs a class schedule on file.
        guard database.students.contains(where: { $0.id == session.userId }),
              database.enrollments.contains(where: { $0.studentId == session.userId }),
              campusEvents.contains(where: { $0.id == eventId }) else {
            throw BackendError.invalidRequest
        }
        eventParticipations.removeAll { $0.eventId == eventId && $0.studentId == session.userId }
        eventParticipations.append(
            EventParticipation(eventId: eventId, studentId: session.userId, kind: .interested)
        )
    }

    func unmarkEvent(session: AuthSession, eventId: String) async throws {
        defer { persist() }
        eventParticipations.removeAll { $0.eventId == eventId && $0.studentId == session.userId }
        partnerProfiles.removeAll { $0.eventId == eventId && $0.studentId == session.userId }
    }

    func createEvent(session: AuthSession, draft: EventDraft) async throws {
        defer { persist() }
        guard database.students.contains(where: { $0.id == session.userId }), draft.isComplete else {
            throw BackendError.invalidRequest
        }
        let event = CampusEvent(
            id: "evt-\(UUID().uuidString.prefix(8))",
            schoolId: profileSchoolId(for: session.userId),
            interestId: draft.interestId,
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: draft.details.trimmingCharacters(in: .whitespacesAndNewlines),
            location: draft.location.trimmingCharacters(in: .whitespacesAndNewlines),
            startTime: draft.startTime,
            matchingKind: .none,
            category: draft.category
        )
        campusEvents.append(event)
        eventParticipations.append(
            EventParticipation(eventId: event.id, studentId: session.userId, kind: .interested)
        )
    }

    func markLookingForPartner(session: AuthSession, eventId: String, note: String, experience: String) async throws {
        defer { persist() }
        guard let me = database.students.first(where: { $0.id == session.userId }),
              let event = campusEvents.first(where: { $0.id == eventId }),
              event.matchingKind != .none else {
            throw BackendError.invalidRequest
        }
        eventParticipations.removeAll { $0.eventId == eventId && $0.studentId == session.userId }
        eventParticipations.append(
            EventParticipation(eventId: eventId, studentId: session.userId, kind: .lookingForPartner)
        )
        partnerProfiles.removeAll { $0.eventId == eventId && $0.studentId == session.userId }
        partnerProfiles.append(
            PartnerSeekingProfile(
                studentId: session.userId,
                eventId: eventId,
                displayName: me.name.components(separatedBy: " ").first ?? me.name,
                year: me.year,
                experienceNote: experience,
                lookingNote: note,
                socialHandle: nil
            )
        )
    }

    func updateInterests(session: AuthSession, interestIds: [String]) async throws {
        defer { persist() }
        if let idx = studentProfiles.firstIndex(where: { $0.studentId == session.userId }) {
            studentProfiles[idx].interestIds = interestIds
            studentProfiles[idx].onboardingComplete = true
        } else {
            studentProfiles.append(
                StudentProfile(studentId: session.userId, interestIds: interestIds, onboardingComplete: true)
            )
        }
    }

    func updateShareFreeTime(session: AuthSession, friendId: String, allowed: Bool) async throws {
        guard DashboardBuilder.friendIds(for: session.userId, friendships: friendships).contains(friendId) else {
            throw BackendError.invalidRequest
        }
        setShareFreeTime(studentId: session.userId, friendId: friendId, allowed: allowed)
    }

    func uploadCourseHashes(session: AuthSession, hashes: [String]) async throws -> CourseHashSyncResult {
        CourseHashSyncResult(matches: courseHashMatches(studentId: session.userId, hashedCourseIds: hashes))
    }

    func createPlan(session: AuthSession, type: String, title: String, location: String) async throws -> Plan {
        let plan = Plan(
            id: "plan-\(UUID().uuidString.prefix(8))",
            creatorId: session.userId,
            type: type,
            title: title,
            location: location,
            startTime: Date().addingTimeInterval(15 * 60),
            visibility: "friends"
        )
        plans.append(plan)
        return plan
    }

    func sendNudge(session: AuthSession, to friendId: String, message: String) async throws {
        guard database.students.contains(where: { $0.id == session.userId }),
              database.students.contains(where: { $0.id == friendId }) else {
            throw BackendError.userNotFound
        }
        _ = message
    }

    func connectPresenceStream(session: AuthSession) async -> AsyncStream<PresenceRecord> {
        _ = session
        return AsyncStream { continuation in
            let task = Task.detached { [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(4))
                    guard let self else { continue }
                    if let updated = await self.randomPresenceUpdate() {
                        continuation.yield(updated)
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private func eventsData(for studentId: String) throws -> EventsData {
        guard database.students.contains(where: { $0.id == studentId }) else {
            throw BackendError.userNotFound
        }
        let profile = studentProfiles.first(where: { $0.studentId == studentId })
        let modeEntry = activeModeByStudentId[studentId]
        let schoolEvents = campusEvents.filter { $0.schoolId == profileSchoolId(for: studentId) }
        let schoolInterests = database.interests.filter { $0.schoolId == profileSchoolId(for: studentId) }

        return EventsBuilder.build(
            events: schoolEvents,
            interests: schoolInterests,
            participations: eventParticipations,
            partnerProfiles: partnerProfiles,
            students: database.students,
            viewerId: studentId,
            myInterestIds: profile?.interestIds ?? [],
            activeMode: modeEntry?.mode,
            modeExpiresAt: modeEntry?.expiresAt,
            onboardingComplete: profile?.onboardingComplete ?? false
        )
    }

    private func profileSchoolId(for studentId: String) -> String {
        database.students.first(where: { $0.id == studentId })?.schoolId ?? "vt"
    }

    private func dashboard(for studentId: String) async throws -> DashboardData {
        guard let me = database.students.first(where: { $0.id == studentId }) else {
            throw BackendError.userNotFound
        }
        let friendIds = DashboardBuilder.friendIds(for: studentId, friendships: friendships)
        let deviceContacts = (try? await deviceContactsProvider.fetchContacts(forOwnerStudentId: studentId)) ?? []
        let contactMatchedStudentIds = ContactSuggestionMatcher.matchedStudentIds(
            students: database.students,
            deviceContacts: deviceContacts
        )
        return DashboardBuilder.build(
            DashboardBuilder.Input(
                me: me,
                students: database.students,
                sections: database.sections,
                enrollments: database.enrollments,
                friendships: friendships,
                friendRequests: friendRequests,
                presenceByStudentId: presenceByStudentId,
                plans: plans,
                syncTime: Date(),
                shareFreeTimeWithByStudentId: shareFreeTimeWithByStudentId,
                myShareFreeTimeWith: shareFreeTimeWith(for: studentId, friendIds: friendIds),
                contactMatchedStudentIds: contactMatchedStudentIds,
                walkDistanceLabels: LocalDemoConfiguration.walkDistanceLabels
            )
        )
    }

    private func shareFreeTimeWith(for studentId: String, friendIds: Set<String>) -> Set<String> {
        if let saved = shareFreeTimeWithByStudentId[studentId] {
            return saved
        }
        return friendIds
    }

    private func setShareFreeTime(studentId: String, friendId: String, allowed: Bool) {
        let friendIds = DashboardBuilder.friendIds(for: studentId, friendships: friendships)
        var current = shareFreeTimeWith(for: studentId, friendIds: friendIds)
        if allowed {
            current.insert(friendId)
        } else {
            current.remove(friendId)
        }
        shareFreeTimeWithByStudentId[studentId] = current
    }

    private func courseHashMatches(studentId: String, hashedCourseIds: [String]) -> [CourseHashMatch] {
        guard let me = database.students.first(where: { $0.id == studentId }) else { return [] }
        let schoolId = me.schoolId
        let sectionById = Dictionary(uniqueKeysWithValues: database.sections.map { ($0.sectionId, $0) })
        let friendIds = DashboardBuilder.friendIds(for: studentId, friendships: friendships)
        let mySectionIds = Set(database.enrollments.filter { $0.studentId == studentId }.map(\.sectionId))
        let mySections = mySectionIds.compactMap { sectionById[$0] }
        let myByCanonical = Dictionary(grouping: mySections, by: \.canonicalCourseId)
        let hashSet = Set(hashedCourseIds)

        var results: [CourseHashMatch] = []
        for section in mySections {
            let hash = CourseHashService.hash(canonicalCourseId: section.canonicalCourseId, schoolId: schoolId)
            guard hashSet.contains(hash) else { continue }

            var classmateCount = 0
            var friendConnections: [ClassConnection] = []
            var seenFriends: Set<String> = []

            for enrollment in database.enrollments where enrollment.studentId != studentId {
                guard let peerSection = sectionById[enrollment.sectionId],
                      peerSection.canonicalCourseId == section.canonicalCourseId,
                      database.students.first(where: { $0.id == enrollment.studentId })?.schoolId == schoolId
                else { continue }

                classmateCount += 1
                guard friendIds.contains(enrollment.studentId), !seenFriends.contains(enrollment.studentId),
                      let friend = database.students.first(where: { $0.id == enrollment.studentId })
                else { continue }

                seenFriends.insert(enrollment.studentId)
                let myMatch = myByCanonical[section.canonicalCourseId]?.first
                let sameSection = myMatch?.sectionId == peerSection.sectionId
                friendConnections.append(
                    ClassConnection(
                        id: "\(friend.id)-\(section.canonicalCourseId)",
                        courseCode: peerSection.courseCode,
                        courseName: peerSection.courseName,
                        friendName: friend.name,
                        kind: sameSection ? .sameSection : .differentSection,
                        sectionLabel: sameSection
                            ? "Section \(peerSection.sectionLabel)"
                            : "Sec \(myMatch?.sectionLabel ?? "--") vs \(peerSection.sectionLabel)",
                        meetingDays: peerSection.meetingDays
                    )
                )
            }

            if classmateCount > 0 {
                results.append(CourseHashMatch(hash: hash, classmateCount: classmateCount, friendConnections: friendConnections))
            }
        }
        return results
    }

    private func randomPresenceUpdate() -> PresenceRecord? {
        let sim = LocalDemoConfiguration.presenceSimulation
        guard let key = presenceByStudentId.keys.randomElement(), var presence = presenceByStudentId[key] else { return nil }
        presence.status = PresenceStatus.allCases.randomElement() ?? .freeNow
        presence.activity = sim.activities.randomElement() ?? "Free"
        presence.location = sim.locations.randomElement() ?? "Campus"
        presence.lastUpdated = Date()
        presenceByStudentId[key] = presence
        return presence
    }
}
