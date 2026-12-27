import SwiftUI

// MARK: - Starting looks

extension CharacterSpec {
    /// The first look for each starting avatar. The builder starts here, then the player changes whatever they like.
    static func preset(for avatar: PlayerAvatar) -> CharacterSpec {
        let p = CharacterPalette.self
        var s = CharacterSpec()
        switch avatar {
        case .girlWhiteSlim:
            s.skin = p.skins[1]; s.hair = p.hairs[2]; s.hairStyle = .long; s.build = .slim
            s.top = p.tops[0]; s.bottom = p.bottoms[0]; s.lashes = true
        case .girlWhiteSoft:
            s.skin = p.skins[0]; s.hair = p.hairs[4]; s.hairStyle = .bob; s.build = .broad
            s.outfit = .hoodie; s.top = p.tops[1]; s.bottom = p.bottoms[1]; s.lashes = true; s.freckles = true
        case .girlBlack:
            s.skin = p.skins[6]; s.hair = p.hairs[0]; s.hairStyle = .curly; s.build = .average
            s.outfit = .jacket; s.top = p.tops[2]; s.bottom = p.bottoms[0]; s.lashes = true
        case .girlAsian:
            s.skin = p.skins[1]; s.hair = p.hairs[0]; s.hairStyle = .bob; s.build = .average
            s.top = p.tops[3]; s.bottom = p.bottoms[3]; s.lashes = true
        case .boyWhiteSlim:
            s.skin = p.skins[1]; s.hair = p.hairs[2]; s.hairStyle = .short; s.build = .slim
            s.top = p.tops[3]; s.bottom = p.bottoms[1]
        case .boyWhiteSoft:
            s.skin = p.skins[0]; s.hair = p.hairs[3]; s.hairStyle = .short; s.build = .broad
            s.outfit = .hoodie; s.top = p.tops[4]; s.bottom = p.bottoms[0]; s.freckles = true
        case .boyBlack:
            s.skin = p.skins[6]; s.hair = p.hairs[0]; s.hairStyle = .buzz; s.build = .average
            s.outfit = .jacket; s.top = p.tops[1]; s.bottom = p.bottoms[1]
        case .boyAsian:
            s.skin = p.skins[1]; s.hair = p.hairs[0]; s.hairStyle = .short; s.build = .average
            s.outfit = .hoodie; s.top = p.tops[0]; s.bottom = p.bottoms[2]; s.glasses = true
        }
        return s
    }

    static func random() -> CharacterSpec {
        let p = CharacterPalette.self
        var s = CharacterSpec()
        s.skin = p.skins.randomElement()!
        s.hair = p.hairs.randomElement()!
        s.hairStyle = HairStyle.allCases.randomElement()!
        s.outfit = OutfitStyle.allCases.randomElement()!
        s.build = BodyBuild.allCases.randomElement()!
        s.top = p.tops.randomElement()!
        s.bottom = p.bottoms.randomElement()!
        s.eyes = p.eyes.randomElement()!
        s.glasses = Bool.random()
        s.freckles = Bool.random()
        s.lashes = Bool.random()
        return s
    }
}

// MARK: - Everyone else

/// Recurring characters. Each is just a spec, so more can be added as data.
enum Cast {
    static func sofia(stage: CharacterStage) -> CharacterSpec {
        guide(for: .spanish, stage: stage)
    }

    static func guide(for language: Language, stage: CharacterStage) -> CharacterSpec {
        let p = CharacterPalette.self
        var s = CharacterSpec()
        s.lashes = true
        switch language {
        case .spanish:
            s.skin = p.skins[2]; s.hair = RGB(0x2B1A14); s.hairStyle = .long; s.eyes = p.eyes[0]; s.bottom = p.bottoms[2]
            s.art = "art_sofia"
        case .german:
            s.skin = p.skins[1]; s.hair = p.hairs[4]; s.hairStyle = .bob; s.eyes = p.eyes[2]; s.bottom = p.bottoms[0]
            s.art = "art_anna"
        case .italian:
            s.skin = p.skins[2]; s.hair = p.hairs[1]; s.hairStyle = .curly; s.eyes = p.eyes[1]; s.bottom = p.bottoms[1]
            s.art = "art_giulia"
        case .portuguese:
            s.skin = p.skins[3]; s.hair = p.hairs[0]; s.hairStyle = .curly; s.eyes = p.eyes[0]; s.bottom = p.bottoms[1]
            s.art = "art_julia"
        case .tagalog:
            s.skin = p.skins[4]; s.hair = p.hairs[0]; s.hairStyle = .long; s.eyes = p.eyes[0]; s.bottom = p.bottoms[2]
            s.art = "art_maya"
        case .korean:
            s.skin = p.skins[1]; s.hair = p.hairs[0]; s.hairStyle = .bob; s.eyes = p.eyes[0]; s.bottom = p.bottoms[3]
            s.art = "art_jiyeon"
        case .hindi:
            s.skin = p.skins[4]; s.hair = p.hairs[0]; s.hairStyle = .long; s.eyes = p.eyes[0]; s.bottom = p.bottoms[1]
            s.art = "art_priya"
        case .mandarin:
            s.skin = p.skins[1]; s.hair = p.hairs[0]; s.hairStyle = .bun; s.eyes = p.eyes[0]; s.bottom = p.bottoms[0]
            s.art = "art_lin"
        case .russian:
            s.skin = p.skins[0]; s.hair = p.hairs[5]; s.hairStyle = .long; s.eyes = p.eyes[2]; s.bottom = p.bottoms[2]
            s.art = "art_katya"
        }
        switch stage {
        case .stranger: s.top = RGB(0xB9AFA4); s.outfit = .tee
        case .friend: s.top = p.tops[0]; s.outfit = .jacket
        case .ally: s.top = p.tops[1]; s.outfit = .jacket
        }
        return s
    }

    static func person(_ id: String) -> CharacterSpec {
        let p = CharacterPalette.self
        var s = CharacterSpec()
        switch id {
        case "mateo":
            s.art = "art_mateo"
            s.skin = p.skins[3]; s.hair = p.hairs[0]; s.hairStyle = .short; s.build = .broad
            s.top = p.tops[6]; s.bottom = p.bottoms[2]
        case "lucia":
            s.art = "art_lucia"
            s.skin = p.skins[1]; s.hair = p.hairs[6]; s.hairStyle = .bun; s.lashes = true
            s.outfit = .hoodie; s.top = p.tops[2]; s.bottom = p.bottoms[0]; s.freckles = true
        case "paco":
            s.art = "art_paco"
            s.skin = p.skins[4]; s.hair = p.hairs[7]; s.hairStyle = .buzz; s.build = .broad
            s.outfit = .jacket; s.top = p.tops[3]; s.bottom = p.bottoms[1]
        case "pilar":
            s.art = "art_pilar"
            s.skin = p.skins[0]; s.hair = p.hairs[7]; s.hairStyle = .bob; s.lashes = true; s.glasses = true
            s.top = p.tops[5]; s.bottom = p.bottoms[3]
        case "carmen":
            s.art = "art_carmen"
            s.skin = p.skins[3]; s.hair = p.hairs[0]; s.hairStyle = .bun; s.lashes = true
            s.top = p.tops[1]; s.bottom = p.bottoms[4]
        case "dani":
            s.art = "art_dani"
            s.skin = p.skins[2]; s.hair = p.hairs[1]; s.hairStyle = .short; s.build = .slim
            s.outfit = .jacket; s.top = p.tops[7]; s.bottom = p.bottoms[0]
        default:
            s.skin = p.skins[2]; s.hair = p.hairs[1]; s.hairStyle = .short
        }
        return s
    }
}

// MARK: - Store hooks

@MainActor
extension SettingsStore {
    /// Switch girl or boy. Keeps the look the player built and only swaps the parts tied to gender.
    func setGender(_ gender: PlayerGender) {
        guard playerAvatar.gender != gender, let first = PlayerAvatar.avatars(for: gender).first else { return }
        let base = CharacterSpec.preset(for: first)
        // Only a look the player drew is kept. A starting preset belongs to the gender it was made for.
        var look = hasBuiltLook ? playerLook : base
        if hasBuiltLook {
            look.hairStyle = base.hairStyle
            look.lashes = base.lashes
        }
        if let art = ArtLook(prefix: playerLook.art), art.gender != gender {
            look.art = ArtLook.closest(to: playerLook, gender: gender).prefix
        } else {
            look.art = playerLook.art
        }
        playerAvatar = first
        playerLook = look
    }

    /// Pick one of the illustrated looks of the current gender.
    /// Only looks of the chosen gender are offered, so picking a look never changes the grammar gender.
    func chooseLook(_ art: ArtLook) {
        guard art.gender == playerAvatar.gender else { return }
        playerLook.art = art.prefix
    }

    func markIntroSeen(_ chapterID: String) {
        guard !seenIntros.contains(chapterID) else { return }
        seenIntros.insert(chapterID)
    }
}
