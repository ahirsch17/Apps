import Foundation
import HealthKit

enum HealthKitError: LocalizedError {
    case unavailable
    case denied

    var errorDescription: String? {
        switch self {
        case .unavailable: return "Apple Health is not available on this device."
        case .denied: return "Heart rate access is needed to count your movement toward your weekly goal."
        }
    }
}

@MainActor
final class HealthKitService: HealthDataSource {
    static let shared = HealthKitService()

    private let store = HKHealthStore()

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    /// Every type Stoke reads, and nothing it doesn't. Requested once at onboarding (and once more for
    /// existing installs when the set grows) so iOS never pops mid-run for a newly added type.
    static var allReadableTypes: Set<HKObjectType> {
        [
            HKQuantityType(.heartRate),
            HKQuantityType(.restingHeartRate),
            HKQuantityType(.stepCount),
            HKQuantityType(.flightsClimbed),
            HKQuantityType(.appleExerciseTime),
            HKObjectType.workoutType(),
        ]
    }

    func requestAuthorization() async throws {
        guard isAvailable else { throw HealthKitError.unavailable }
        try await store.requestAuthorization(toShare: [], read: Self.allReadableTypes)
        UserDefaults.standard.set(Self.authorizationCatalogVersion, forKey: Self.authorizationCatalogKey)
    }

    /// Bump when `allReadableTypes` grows so existing installs get one catch-up sheet.
    private static let authorizationCatalogVersion = 2
    private static let authorizationCatalogKey = "health.authorizationCatalogVersion"

    /// Existing users who already allowed HR still need the newer types (steps, workouts, …).
    /// Safe to call on every launch; iOS only shows UI when undetermined types remain.
    func ensureFullAuthorizationCatchUpIfNeeded() async {
        guard isAvailable else { return }
        let seen = UserDefaults.standard.integer(forKey: Self.authorizationCatalogKey)
        guard seen < Self.authorizationCatalogVersion else { return }
        do {
            try await requestAuthorization()
        } catch {
            // Leave the version unset so the next launch can try again.
        }
    }

    /// Matches types we authorize and observe (`HKObserverQuery` + background delivery).
    private static let trackedTypesForObservers: [HKSampleType] = [
        HKQuantityType(.heartRate),
        HKQuantityType(.restingHeartRate),
        HKQuantityType(.stepCount),
        HKQuantityType(.flightsClimbed),
        HKQuantityType(.appleExerciseTime),
        HKObjectType.workoutType(),
    ]

    /// Enables Health background delivery (`Stoke.entitlements`). Safe to repeat; ignores failures after denial.
    func enableBackgroundDeliveryForTrackedTypesIfPossible() async {
        guard isAvailable else { return }
        for type in Self.trackedTypesForObservers {
            do {
                try await enableBackgroundDelivery(for: type, frequency: .immediate)
            } catch {}
        }
    }

    /// Caller must retain each query until `invalidate()` to keep receiving callbacks.
    /// The completion handler runs only after `onSamplesChanged` finishes, so iOS keeps the app awake
    /// long enough to actually read the new samples when it was woken in the background.
    func startObserverQueries(
        sampleTypes: [HKSampleType],
        onSamplesChanged: @escaping @MainActor () async -> Void
    ) -> [HKObserverQuery] {
        sampleTypes.map { sampleType in
            let query = HKObserverQuery(sampleType: sampleType, predicate: nil) { _, completionHandler, _ in
                Task { @MainActor in
                    await onSamplesChanged()
                    completionHandler()
                }
            }
            store.execute(query)
            return query
        }
    }

    private func enableBackgroundDelivery(
        for type: HKObjectType,
        frequency: HKUpdateFrequency
    ) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            store.enableBackgroundDelivery(for: type, frequency: frequency) { _, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    func heartRateReadings(from start: Date, to end: Date) async throws -> [HeartRateReading] {
        guard isAvailable else { throw HealthKitError.unavailable }

        let heartRate = HKQuantityType(.heartRate)
        // Default overlap (not strictStartDate) so workout HR samples that span boundaries still count.
        // End is exclusive in HealthKit — pad by 1s so a sample that ends "now" still lands.
        let paddedEnd = end.addingTimeInterval(1)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: paddedEnd)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        let samples: [HKQuantitySample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: heartRate,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { _, results, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }

        let unit = HKUnit.count().unitDivided(by: .minute())
        return samples.map {
            HeartRateReading(bpm: $0.quantity.doubleValue(for: unit), start: $0.startDate, end: $0.endDate)
        }
    }

    func latestHeartRateSampleDate() async throws -> Date? {
        guard isAvailable else { throw HealthKitError.unavailable }
        // Two strategies — nil-predicate limit-1 has been flaky on some iOS builds when series
        // samples exist; a bounded recent window is what Health's own charts effectively use.
        async let recent: Date? = newestSampleEnd(
            type: HKQuantityType(.heartRate),
            start: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date().addingTimeInterval(-14 * 86_400)
        )
        async let any: Date? = newestSampleEnd(type: HKQuantityType(.heartRate), start: nil)
        let dates = [await recent, await any].compactMap { $0 }
        return dates.max()
    }

    /// Newest end date for a quantity type. `start == nil` searches all time.
    private func newestSampleEnd(type: HKQuantityType, start: Date?) async -> Date? {
        await newestSample(type: type, start: start)?.endDate
    }

    private func newestSample(type: HKQuantityType, start: Date?, matching extra: NSPredicate? = nil) async -> HKSample? {
        let recent = start.map { HKQuery.predicateForSamples(withStart: $0, end: Date().addingTimeInterval(60)) }
        let parts = [recent, extra].compactMap { $0 }
        let predicate: NSPredicate? = parts.isEmpty ? nil : NSCompoundPredicate(andPredicateWithSubpredicates: parts)
        let samples: [HKSample] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: 1,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]
            ) { _, results, _ in
                continuation.resume(returning: results ?? [])
            }
            store.execute(query)
        }
        return samples.first
    }

    /// Newest resting-HR sample — proves the Watch→Phone Health pipe is alive even when
    /// continuous HR is sparse (between workouts / Low Power).
    func latestRestingHeartRateSampleDate() async throws -> Date? {
        guard isAvailable else { throw HealthKitError.unavailable }
        return await newestSampleEnd(
            type: HKQuantityType(.restingHeartRate),
            start: Calendar.current.date(byAdding: .day, value: -28, to: Date())
        )
    }

    func stepCount(from start: Date, to end: Date) async throws -> Double {
        try await sumQuantity(.stepCount, unit: .count(), from: start, to: end)
    }

    func flightsClimbed(from start: Date, to end: Date) async throws -> Double {
        try await sumQuantity(.flightsClimbed, unit: .count(), from: start, to: end)
    }

    func exerciseMinutes(from start: Date, to end: Date) async throws -> Double {
        try await sumQuantity(.appleExerciseTime, unit: .minute(), from: start, to: end)
    }

    func latestStepSampleDate() async throws -> Date? {
        guard isAvailable else { throw HealthKitError.unavailable }
        return await newestSample(
            type: HKQuantityType(.stepCount),
            start: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
            matching: HKQuery.predicateForObjects(withDeviceProperty: HKDevicePropertyKeyModel, allowedValues: ["Watch"])
        )?.endDate
    }

    func latestHeartRateDevice() async -> HealthDevice? {
        guard isAvailable, let sample = await newestSample(type: HKQuantityType(.heartRate), start: nil) else { return nil }
        let revision = sample.sourceRevision
        return HealthDevice.identify(source: revision.source.name, bundleID: revision.source.bundleIdentifier, productType: revision.productType)
    }

    private func sumQuantity(
        _ id: HKQuantityTypeIdentifier,
        unit: HKUnit,
        from start: Date,
        to end: Date
    ) async throws -> Double {
        guard isAvailable else { throw HealthKitError.unavailable }
        let type = HKQuantityType(id)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end.addingTimeInterval(1))
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, stats, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let value = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }

    /// Gym / lift-adjacent Health workout types. Fetched as *all* workouts then filtered in-process —
    /// compound OR predicates have dropped sessions on some iOS versions / third-party writers.
    private static let liftActivityTypes: Set<HKWorkoutActivityType> = [
        .traditionalStrengthTraining,
        .functionalStrengthTraining,
        .crossTraining,
        .coreTraining,
        .highIntensityIntervalTraining,
        .mixedCardio,
        .stairClimbing,
        .stepTraining,
        .flexibility,
        .pilates,
        .barre,
        .martialArts,
        .boxing,
        .kickboxing,
        .wrestling,
        .gymnastics,
        .hockey,
        .lacrosse,
        .play,
        .other, // Strong / Hevy / Whoop / many gym apps write "Other"
    ]

    /// Recorded, but not effort by themselves. Heart rate during them still counts. Everything that's neither this nor a
    /// lift is cardio: a list of sports to include left out volleyball, pickleball and skiing.
    private static let restfulActivityTypes: Set<HKWorkoutActivityType> = [
        .mindAndBody, .preparationAndRecovery, .taiChi, .transition,
        .archery, .bowling, .curling, .golf, .hunting, .sailing, .underwaterDiving,
    ]

    enum WorkoutKind { case lift, cardio, restful }

    static func kind(of type: HKWorkoutActivityType) -> WorkoutKind {
        // Prefer the lift floor when a type could be either (e.g. stepTraining).
        if liftActivityTypes.contains(type) { return .lift }
        return restfulActivityTypes.contains(type) ? .restful : .cardio
    }

    private func workouts(from start: Date, to end: Date) async throws -> [HKWorkout] {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let samples: [HKSample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
            ) { _, results, error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume(returning: results ?? []) }
            }
            store.execute(query)
        }
        // Stoke's own Watch sessions are scored from their live heart rate; a floor on top would pay twice
        // and would pay for an idle session left running.
        return samples.compactMap { $0 as? HKWorkout }
            .filter { !Self.isStokeSession($0) }
    }

    private static func isStokeSession(_ workout: HKWorkout) -> Bool {
        workout.sourceRevision.source.bundleIdentifier.hasPrefix("com.hirschengineering.stoke")
    }

    func strengthSessions(from start: Date, to end: Date) async throws -> [StrengthSession] {
        guard isAvailable else { throw HealthKitError.unavailable }
        // Pull every workout in range, then keep lift-like ones. Narrow HK predicates miss app-logged lifts.
        return try await workouts(from: start, to: end).compactMap { workout -> StrengthSession? in
            guard Self.kind(of: workout.workoutActivityType) == .lift else { return nil }
            // Ignore tiny accidental taps / 2-minute "Other" noise.
            let minutes = workout.endDate.timeIntervalSince(workout.startDate) / 60
            guard minutes >= 5 else { return nil }
            return StrengthSession(start: workout.startDate, end: workout.endDate)
        }
    }

    func cardioSessions(from start: Date, to end: Date) async throws -> [StrengthSession] {
        guard isAvailable else { throw HealthKitError.unavailable }
        return try await workouts(from: start, to: end).compactMap { workout -> StrengthSession? in
            guard Self.kind(of: workout.workoutActivityType) == .cardio else { return nil }
            let minutes = workout.endDate.timeIntervalSince(workout.startDate) / 60
            guard minutes >= 5 else { return nil }
            return StrengthSession(start: workout.startDate, end: workout.endDate)
        }
    }

    /// Newest workout end Stoke can see (any activity). Used so a quiet HR stream doesn't hide a fresh lift.
    func latestWorkoutEndDate() async throws -> Date? {
        guard isAvailable else { throw HealthKitError.unavailable }
        let samples: [HKSample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: nil,
                limit: 1,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]
            ) { _, results, error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume(returning: results ?? []) }
            }
            store.execute(query)
        }
        return samples.first?.endDate
    }

    func restingHeartRateReadings(from start: Date, to end: Date) async throws -> [Double] {
        guard isAvailable else { throw HealthKitError.unavailable }

        let resting = HKQuantityType(.restingHeartRate)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let samples: [HKQuantitySample] = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: resting,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { _, results, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }

        let unit = HKUnit.count().unitDivided(by: .minute())
        return samples.map { $0.quantity.doubleValue(for: unit) }
    }

    /// What Health actually returns right now, for the "Check Apple Health" button and support.
    /// Looks at all time (not just this week) so "no data" can be told apart from "no recent data".
    func diagnose() async -> String {
        guard isAvailable else { return "Health is not available on this device." }
        var lines: [String] = []
        let now = Date()
        func fetch(_ id: HKQuantityTypeIdentifier, from: Date, limit: Int, ascending: Bool = false) async -> Result<[HKQuantitySample], Error> {
            await withCheckedContinuation { continuation in
                let predicate = HKQuery.predicateForSamples(withStart: from, end: nil)
                let query = HKSampleQuery(
                    sampleType: HKQuantityType(id),
                    predicate: predicate,
                    limit: limit,
                    sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: ascending)]
                ) { _, results, error in
                    if let error { continuation.resume(returning: .failure(error)) }
                    else { continuation.resume(returning: .success((results as? [HKQuantitySample]) ?? [])) }
                }
                store.execute(query)
            }
        }
        let df = DateFormatter(); df.dateFormat = "MMM d h:mm a"
        // Steps vs HR mismatch is the clearest "Watch sensor paused" signal.
        if let stepEnd = try? await latestStepSampleDate() {
            let stepSum = (try? await stepCount(from: Calendar.current.startOfDay(for: now), to: now)) ?? 0
            lines.append("Steps: latest \(df.string(from: stepEnd)) · \(Int(stepSum)) today")
        } else {
            lines.append("Steps: none from an Apple Watch visible to Stoke")
        }
        if let ex = try? await exerciseMinutes(from: Calendar.current.startOfDay(for: now), to: now) {
            lines.append("Exercise minutes today: \(Int(ex))")
        }

        for (name, id) in [("Heart rate", HKQuantityTypeIdentifier.heartRate), ("Resting HR", .restingHeartRate)] {
            switch await fetch(id, from: .distantPast, limit: 1) {
            case .failure(let error):
                lines.append("\(name): ERROR \(error.localizedDescription)")
            case .success(let latest):
                guard let s = latest.first else {
                    lines.append("\(name): no samples visible to Stoke — if Health shows this, open Health → Apps → Stoke → Turn On All")
                    continue
                }
                let day = Calendar.current.date(byAdding: .hour, value: -24, to: now) ?? now
                let recentSamples = (try? (await fetch(id, from: day, limit: HKObjectQueryNoLimit, ascending: true)).get()) ?? []
                let unit = HKUnit.count().unitDivided(by: .minute())
                lines.append("\(name): latest \(df.string(from: s.endDate)) · \(Int(s.quantity.doubleValue(for: unit))) bpm · from \(s.sourceRevision.source.name) · \(recentSamples.count) in last 24h")
                for sample in recentSamples.suffix(15) {
                    lines.append("  \(df.string(from: sample.endDate)) \(Int(sample.quantity.doubleValue(for: unit))) bpm · \(sample.sourceRevision.source.name)")
                }
            }
        }
        // Authorization request status (read access is opaque, but "unnecessary" vs "shouldRequest" still helps).
        let readTypes = Self.allReadableTypes
        do {
            let status = try await store.statusForAuthorizationRequest(toShare: [], read: readTypes)
            let label: String
            switch status {
            case .unnecessary: label = "already determined (if counts are 0, Heart Rate is likely OFF for Stoke in Health → Apps)"
            case .shouldRequest: label = "not asked yet — Stoke will prompt"
            case .unknown: label = "unknown"
            @unknown default: label = "other"
            }
            lines.append("Health auth request status: \(label)")
        } catch {
            lines.append("Health auth request status: ERROR \(error.localizedDescription)")
        }
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        switch try? await strengthSessions(from: weekAgo, to: now) {
        case .some(let lifts): lines.append("Lift-credit workouts, last 7 days: \(lifts.count)" + lifts.map { " [\(df.string(from: $0.start)) – \(Int($0.end.timeIntervalSince($0.start) / 60)) min]" }.joined())
        case .none: lines.append("Lift-credit workouts: could not be read")
        }
        // Raw workout dump so we can see types Health has that Stoke might still be filtering out.
        let rawWorkouts: [HKWorkout] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: HKQuery.predicateForSamples(withStart: weekAgo, end: now),
                limit: 20,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]
            ) { _, results, _ in
                continuation.resume(returning: (results as? [HKWorkout]) ?? [])
            }
            store.execute(query)
        }
        if rawWorkouts.isEmpty {
            lines.append("All workouts, last 7 days: none visible to Stoke (check Health → Apps → Stoke → Workouts)")
        } else {
            lines.append("All workouts, last 7 days: \(rawWorkouts.count)")
            for w in rawWorkouts.prefix(12) {
                let mins = Int(w.endDate.timeIntervalSince(w.startDate) / 60)
                let lift = Self.kind(of: w.workoutActivityType) == .lift && mins >= 5
                let cardio = Self.kind(of: w.workoutActivityType) == .cardio && mins >= 5
                let tag = lift ? " ✓lift" : (cardio ? " ✓cardio" : "")
                lines.append("  \(df.string(from: w.startDate)) \(mins)m \(Self.workoutTypeName(w.workoutActivityType))\(tag) · \(w.sourceRevision.source.name)")
            }
        }
        if let latestWorkout = try? await latestWorkoutEndDate() {
            lines.append("Newest workout end: \(df.string(from: latestWorkout))")
        }
        lines.append("Phone time: \(df.string(from: now))")
        return lines.joined(separator: "\n")
    }

    private static func workoutTypeName(_ type: HKWorkoutActivityType) -> String {
        switch type {
        case .traditionalStrengthTraining: return "Strength"
        case .functionalStrengthTraining: return "Functional strength"
        case .crossTraining: return "Cross training"
        case .coreTraining: return "Core"
        case .highIntensityIntervalTraining: return "HIIT"
        case .mixedCardio: return "Mixed cardio"
        case .other: return "Other"
        case .running: return "Run"
        case .walking: return "Walk"
        case .hiking: return "Hike"
        case .cycling: return "Cycle"
        case .swimming: return "Swim"
        case .elliptical: return "Elliptical"
        case .rowing: return "Row"
        case .yoga: return "Yoga"
        case .flexibility: return "Flexibility"
        case .pilates: return "Pilates"
        case .dance, .socialDance, .cardioDance: return "Dance"
        default: return "type(\(type.rawValue))"
        }
    }

    func dailyPointsHistory(
        days: Int,
        zones: HeartRateZones,
        calendar: Calendar = .current
    ) async throws -> [Date: Double] {
        var result: [Date: Double] = [:]
        let today = calendar.startOfDay(for: Date())

        for offset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayEnd: Date
            if offset == 0 {
                dayEnd = Date()
            } else if let next = calendar.date(byAdding: .day, value: 1, to: day) {
                dayEnd = next
            } else {
                continue
            }
            let dayPoints = try await points(from: day, to: dayEnd, zones: zones)
            result[day] = dayPoints.points
        }
        return result
    }
}
