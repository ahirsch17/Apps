import AVFoundation
import Foundation

/// Category and activate/deactivate run off the main thread.
/// Apple warns that synchronous `setActive` on the main thread (especially while the session
/// is already active) can stall the UI — and the speak → mic flip was doing that every card.
enum ParlaAudioSession {
    private static let queue = DispatchQueue(label: "com.parla.audio.session")
    private static let lock = NSLock()
    private static var generation = 0
    private static var wantsActive = false

    enum Route {
        /// TTS that may hand off to the mic next — keep playAndRecord so we don't tear the session down.
        case speak
        /// Call mode: echo cancellation.
        case callListen
        /// Short drills: unprocessed input.
        case drillListen
    }

    /// Configure and activate. Always hops off the main actor before touching AVAudioSession.
    static func prepare(_ route: Route) async {
        cancelDeferredRelease()
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            queue.async {
                let session = AVAudioSession.sharedInstance()
                do {
                    switch route {
                    case .speak, .callListen:
                        try session.setCategory(
                            .playAndRecord,
                            mode: .voiceChat,
                            options: [.defaultToSpeaker, .allowBluetoothHFP, .duckOthers]
                        )
                    case .drillListen:
                        try session.setCategory(
                            .playAndRecord,
                            mode: .measurement,
                            options: [.duckOthers, .defaultToSpeaker]
                        )
                    }
                    try? session.setPreferredSampleRate(48_000)
                    try? session.setPreferredIOBufferDuration(0.02)
                    try session.setActive(true, options: .notifyOthersOnDeactivation)
                    markWanted(true)
                } catch {
                    // TTS and drills already tolerate a soft miss; listening will surface a real throw upstream.
                }
                cont.resume()
            }
        }
    }

    /// Same as `prepare`, but surfaces activation failures (mic start).
    static func prepareListening(_ route: Route) async throws {
        cancelDeferredRelease()
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            queue.async {
                let session = AVAudioSession.sharedInstance()
                do {
                    switch route {
                    case .speak, .callListen:
                        try session.setCategory(
                            .playAndRecord,
                            mode: .voiceChat,
                            options: [.defaultToSpeaker, .allowBluetoothHFP, .duckOthers]
                        )
                    case .drillListen:
                        try session.setCategory(
                            .playAndRecord,
                            mode: .measurement,
                            options: [.duckOthers, .defaultToSpeaker]
                        )
                    }
                    try? session.setPreferredSampleRate(48_000)
                    try? session.setPreferredIOBufferDuration(0.02)
                    try session.setActive(true, options: .notifyOthersOnDeactivation)
                    markWanted(true)
                    cont.resume()
                } catch {
                    cont.resume(throwing: error)
                }
            }
        }
    }

    /// Deactivate after a beat so speak → listen handoffs don't kill the session mid-flip.
    static func release(after delay: TimeInterval = 1.0) {
        lock.lock()
        generation += 1
        let gen = generation
        wantsActive = false
        lock.unlock()
        queue.asyncAfter(deadline: .now() + delay) {
            lock.lock()
            let should = gen == generation && !wantsActive
            lock.unlock()
            guard should else { return }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    private static func cancelDeferredRelease() {
        lock.lock()
        generation += 1
        wantsActive = true
        lock.unlock()
    }

    private static func markWanted(_ active: Bool) {
        lock.lock()
        wantsActive = active
        lock.unlock()
    }
}
