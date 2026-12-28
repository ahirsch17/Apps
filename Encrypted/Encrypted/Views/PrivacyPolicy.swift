import Foundation

/// The privacy policy, bundled so it can be read offline.
enum PrivacyPolicy {
    static let title = "Encrypted Privacy Policy"
    static let operatorName = "Hirsch Engineering, LLC"
    static let email = "contact@hirschengineering.dev"
    static let privacyURL = URL(string: "https://alexis-hirsch.onrender.com/apps/encrypted/privacy.html")!
    static let supportURL = URL(string: "https://alexis-hirsch.onrender.com/apps/encrypted/support.html")!
    static let termsURL = URL(string: "https://alexis-hirsch.onrender.com/apps/encrypted/terms.html")!
    static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    static let sections: [(heading: String, text: String)] = [
        ("Effective date", "December 28, 2026"),
        ("Who we are", "Encrypted is made by Hirsch Engineering, LLC. This policy explains how the Encrypted app handles information."),
        ("No data collected", "Encrypted does not collect, store on our servers, share, or sell any personal information. The app has no accounts, no advertising, no analytics, and no tracking."),
        ("Team split names", "The optional team split lets you type names to divide players into teams. Those names stay on your device. They are held only in memory while the app is open, and they are never saved to storage or sent anywhere."),
        ("What stays on your device", "The app saves your current game, your timer choice, and the words already used on your device so you can continue later and see new words. This information never leaves your device. Deleting the app removes it."),
        ("Playing on a TV", "When you play on a TV, your device sends the game board to the display you connect through AirPlay or a cable. This happens through your device's own display features. We do not receive any of it."),
        ("Children", "Encrypted does not collect personal information from anyone, including children."),
        ("Links to our website", "The About & Privacy screen has links that open our website in your browser. The app itself does not send information to those pages."),
        ("Contacting us", "If you email us, we use your message only to reply to you."),
        ("Changes", "If this policy changes, we will update it in the app and on our website and change the effective date."),
        ("Contact", "Hirsch Engineering, LLC\ncontact@hirschengineering.dev"),
    ]
}
