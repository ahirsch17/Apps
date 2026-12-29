import Foundation

/// Terms shown in the app, so they can be read without a network.
enum TermsOfUse {
    static let title = "Encrypted Terms of Use"
    static let sections: [(heading: String, text: String)] = [
        ("Agreement", "These terms are between you and Hirsch Engineering, LLC. If you do not agree, do not use Encrypted. If you downloaded Encrypted from the App Store, Apple’s standard license also applies. The Encrypted privacy policy is part of these terms."),
        ("The game", "Encrypted is a free word game for two teams. One handler on each team sees the secret colors and gives clues. The app works offline and has no accounts."),
        ("Players", "You are responsible for names typed on the phone and for how you treat other players."),
        ("Our content", "Encrypted’s words, code, artwork, and design belong to Hirsch Engineering, LLC. The word list and artwork were made for this game. Encrypted is not affiliated with any other word game. We give you a personal license to use the app. Do not copy, modify, reverse engineer, or resell it."),
        ("No warranty", "Encrypted is provided as is. Playing on a TV depends on the display you connect."),
        ("Limit of liability", "To the fullest extent the law allows, Hirsch Engineering, LLC is not liable for a dispute between players or for indirect damages. While Encrypted is free, our total liability for a claim about Encrypted is zero, except where the law does not allow that limit."),
        ("Contact", "Hirsch Engineering, LLC · contact@hirschengineering.dev"),
    ]
}
