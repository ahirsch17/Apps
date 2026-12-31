import Foundation

enum Side: String, Codable { case warden, shadow }

enum Seat: String, Codable {
    case warden, shadow, mask

    var side: Side { self == .warden ? .warden : .shadow }
    var title: String {
        switch self {
        case .warden: return "Warden"
        case .shadow: return "Shadow"
        case .mask: return "Mask"
        }
    }
}

enum Card: String, Codable {
    case open, closed
    var title: String { self == .open ? "Open" : "Closed" }
}

enum Power: String, Codable {
    case look, peek, choose, remove
}

enum Winner: String, Codable { case wardens, shadows }

struct Player: Codable, Equatable, Identifiable {
    var id: Int
    var name: String
    var seat: Seat
    var alive: Bool = true
    var checked: Bool = false
}

enum Step: Codable, Equatable {
    case handoff
    case reveal
    case table
    case nominate
    case vote
    case votes
    case draw
    case clerk
    case vetoReply
    case power
    case chooseNext
    case over
}

enum Handoff: String, Codable {
    case role, vote, draw, clerk, veto, power
}

struct Game: Codable, Equatable {
    var players: [Player]
    var deck: [Card]
    var discard: [Card]
    var open: Int = 0
    var closed: Int = 0
    var misses: Int = 0
    var president: Int
    var nominee: Int?
    var lastPresident: Int?
    var lastClerk: Int?
    var votes: [Int: Bool] = [:]
    var voter: Int = 0
    var drawn: [Card] = []
    var offered: [Card] = []
    var power: Power?
    var peek: [Card] = []
    var looked: Side?
    var special: Bool = false
    var resumeAfter: Int?
    var step: Step = .handoff
    var handoff: Handoff = .role
    var seatIndex: Int = 0
    var winner: Winner?
    var note: String = ""
    var log: [String] = []

    var living: [Player] { players.filter(\.alive) }
    var vetoOpen: Bool { closed >= 5 }

    func name(_ id: Int) -> String { players[id].name }

    /// What this player is allowed to know about everyone else.
    func allies(for id: Int) -> [String] {
        let me = players[id]
        let small = players.count <= 6
        switch me.seat {
        case .warden:
            return []
        case .shadow:
            return players.filter { $0.id != id && $0.seat.side == .shadow }.map(\.name)
        case .mask:
            guard small else { return [] }
            return players.filter { $0.seat == .shadow }.map(\.name)
        }
    }
}

enum Rules {
    static let openToWin = 5
    static let closedToWin = 6

    static func shadowCount(_ players: Int) -> Int {
        switch players {
        case 5, 6: return 2
        case 7, 8: return 3
        default: return 4
        }
    }

    static func power(closed: Int, players: Int) -> Power? {
        let row: [Power?]
        switch players {
        case 5, 6: row = [nil, nil, .peek, .remove, .remove]
        case 7, 8: row = [nil, .look, .choose, .remove, .remove]
        default: row = [.look, .look, .choose, .remove, .remove]
        }
        guard (1...5).contains(closed) else { return nil }
        return row[closed - 1]
    }

    static func newGame(names: [String], stack: String? = nil) -> Game {
        let count = names.count
        var seats = Array(repeating: Seat.warden, count: count)
        let shadows = shadowCount(count)
        seats[0] = .mask
        if shadows > 1 {
            for i in 1..<shadows { seats[i] = .shadow }
        }
        seats.shuffle()
        if stack != nil {
            // Tests need a known table: the first player holds the Mask.
            seats = Array(repeating: .warden, count: count)
            seats[0] = .mask
            if shadows > 1 { for i in 1..<shadows { seats[i] = .shadow } }
        }
        let players = names.enumerated().map { Player(id: $0.offset, name: $0.element, seat: seats[$0.offset]) }
        var deck = Array(repeating: Card.open, count: 6) + Array(repeating: Card.closed, count: 11)
        deck.shuffle()
        if stack == "open" { deck = Array(repeating: .open, count: 6) + Array(repeating: .closed, count: 11) }
        if stack == "closed" { deck = Array(repeating: .closed, count: 11) + Array(repeating: .open, count: 6) }
        if stack == "mixed" { deck = (0..<5).flatMap { _ in [Card.open, .closed] } + [.open] + Array(repeating: .closed, count: 6) }
        if stack == "warden" { deck = (0..<5).flatMap { _ in [Card.open, .closed, .closed] } + [.open, .closed] }
        var game = Game(players: players, deck: deck, discard: [], president: 0)
        game.note = "Pass the phone to \(game.name(0))."
        return game
    }

    static func eligibleClerks(_ game: Game) -> [Int] {
        let living = game.living.map(\.id)
        return living.filter { id in
            if id == game.president { return false }
            if living.count <= 5 { return id != game.lastClerk }
            return id != game.lastClerk && id != game.lastPresident
        }
    }

    static func draw(_ game: inout Game) {
        if game.deck.count < 3 {
            game.deck.append(contentsOf: game.discard)
            game.discard = []
            game.deck.shuffle()
        }
        game.drawn = Array(game.deck.prefix(3))
        game.deck.removeFirst(min(3, game.deck.count))
    }
}

extension Game {
    /// A secret left on screen is covered again, so the next person has to take the phone.
    mutating func coverSecret() {
        switch step {
        case .reveal:
            step = .handoff
            handoff = .role
        case .vote:
            step = .handoff
            handoff = .vote
        case .draw:
            step = .handoff
            handoff = .draw
        case .clerk:
            step = .handoff
            handoff = .clerk
        case .vetoReply:
            step = .handoff
            handoff = .veto
        case .power, .chooseNext:
            step = .handoff
            handoff = .power
        default:
            break
        }
    }

    mutating func takePhone() {
        guard step == .handoff else { return }
        switch handoff {
        case .role:
            step = .reveal
            note = "Look, then hide the seat before you pass the phone."
        case .vote:
            step = .vote
            note = "Vote in private."
        case .draw:
            step = .draw
            note = "Set one card aside. The other two go to the clerk."
        case .clerk:
            step = .clerk
            note = "Play one card."
        case .veto:
            step = .vetoReply
            note = "The clerk asked to set both cards aside."
        case .power:
            step = .power
            note = "Use the power, then pass the phone on."
        }
    }

    mutating func hideRole() {
        guard step == .reveal else { return }
        if seatIndex + 1 < players.count {
            seatIndex += 1
            step = .handoff
            handoff = .role
            note = "Pass the phone to \(name(seatIndex))."
        } else {
            step = .table
            note = "\(name(president)) is president. Talk, then hand them the phone."
        }
    }

    mutating func beginNomination() {
        guard step == .table else { return }
        step = .nominate
        note = "\(name(president)), choose a clerk."
    }

    mutating func nominate(_ id: Int) {
        guard step == .nominate, Rules.eligibleClerks(self).contains(id) else { return }
        nominee = id
        votes = [:]
        voter = nextVoter(from: 0)
        step = .handoff
        handoff = .vote
        note = "Pass the phone to \(name(voter)) to vote."
    }

    mutating func cast(_ yes: Bool) {
        guard step == .vote else { return }
        votes[voter] = yes
        if votes.count == living.count {
            step = .votes
            let ayes = votes.values.filter { $0 }.count
            note = ayes * 2 > living.count ? "The vote passes." : "The vote fails."
        } else {
            voter = nextVoter(from: voter + 1)
            step = .handoff
            handoff = .vote
            note = "Pass the phone to \(name(voter)) to vote."
        }
    }

    mutating func settleVote() {
        guard step == .votes, let nominee else { return }
        let ayes = votes.values.filter { $0 }.count
        if ayes * 2 > living.count {
            lastPresident = president
            lastClerk = nominee
            misses = 0
            log.append("\(name(president)) and \(name(nominee)) were elected.")
            if closed >= 3 && players[nominee].seat == .mask {
                finish(.shadows, "The Mask was elected clerk.")
                return
            }
            Rules.draw(&self)
            step = .handoff
            handoff = .draw
            note = "Pass the phone to \(name(president))."
        } else {
            misses += 1
            log.append("The vote failed.")
            if misses >= 3 {
                chaos()
            } else {
                advancePresident()
                step = .table
                note = "\(name(president)) is president. Talk, then hand them the phone."
            }
        }
        self.nominee = nil
        votes = [:]
    }

    mutating func presidentSetsAside(_ index: Int) {
        guard step == .draw, drawn.indices.contains(index) else { return }
        discard.append(drawn.remove(at: index))
        offered = drawn
        drawn = []
        step = .handoff
        handoff = .clerk
        note = "Pass the phone to \(name(lastClerk ?? president))."
    }

    mutating func clerkEnacts(_ index: Int) {
        guard step == .clerk, offered.indices.contains(index) else { return }
        let card = offered[index]
        let other = offered[1 - index]
        discard.append(other)
        offered = []
        enact(card, powered: true)
    }

    mutating func askVeto() {
        guard step == .clerk, vetoOpen else { return }
        step = .handoff
        handoff = .veto
        note = "Pass the phone to \(name(lastPresident ?? president))."
    }

    mutating func answerVeto(_ agree: Bool) {
        guard step == .vetoReply else { return }
        if agree {
            discard.append(contentsOf: offered)
            offered = []
            misses += 1
            log.append("Both cards were set aside.")
            if misses >= 3 { chaos() } else {
                advancePresident()
                step = .table
                note = "\(name(president)) is president. Talk, then hand them the phone."
            }
        } else {
            step = .clerk
            note = "The president refused. Play one card."
        }
    }

    mutating func finishPower(target: Int?) {
        guard step == .power, let power else { return }
        switch power {
        case .look:
            guard let target, players.indices.contains(target), players[target].alive, !players[target].checked, target != (lastPresident ?? president) else { return }
            players[target].checked = true
            looked = players[target].seat.side
            log.append("\(name(lastPresident ?? president)) looked at a team.")
            note = "That person is \(players[target].seat.side == .warden ? "a Warden" : "a Shadow")."
        case .peek:
            log.append("\(name(president)) read the next cards.")
            peek = []
            self.power = nil
            advancePresident()
            step = .table
            note = "\(name(president)) is president. Talk, then hand them the phone."
        case .choose:
            step = .chooseNext
        case .remove:
            guard let target, players.indices.contains(target), players[target].alive, target != president else { return }
            players[target].alive = false
            log.append("\(name(target)) was removed from the council.")
            self.power = nil
            if players[target].seat == .mask {
                finish(.wardens, "The Mask was removed.")
                return
            }
            advancePresident()
            step = .table
            note = "\(name(president)) is president. Talk, then hand them the phone."
        }
    }

    mutating func finishLook() {
        guard step == .power, power == .look, looked != nil else { return }
        looked = nil
        power = nil
        advancePresident()
        step = .table
        note = "\(name(president)) is president. Talk, then hand them the phone."
    }

    mutating func chooseNext(_ id: Int) {
        guard step == .chooseNext, players.indices.contains(id), players[id].alive, id != president else { return }
        resumeAfter = president
        president = id
        special = true
        power = nil
        step = .table
        note = "\(name(president)) is president for this vote only."
        log.append("\(name(id)) was named president for one vote.")
    }

    private mutating func enact(_ card: Card, powered: Bool) {
        if card == .open { open += 1 } else { closed += 1 }
        log.append("A \(card.title) card was played.")
        note = "A \(card.title) card was played."
        if open >= Rules.openToWin { finish(.wardens, "Five open cards are on the table."); return }
        if closed >= Rules.closedToWin { finish(.shadows, "Six closed cards are on the table."); return }
        if powered, card == .closed, let next = Rules.power(closed: closed, players: players.count) {
            power = next
            if next == .peek {
                var preview = self
                if preview.deck.count < 3 {
                    preview.deck.append(contentsOf: preview.discard)
                }
                peek = Array(preview.deck.prefix(3))
            }
            step = .handoff
            handoff = .power
            note = "Pass the phone to \(name(lastPresident ?? president))."
            return
        }
        advancePresident()
        step = .table
        note = "\(name(president)) is president. Talk, then hand them the phone."
    }

    private mutating func chaos() {
        misses = 0
        lastPresident = nil
        lastClerk = nil
        if deck.isEmpty {
            deck = discard
            discard = []
            deck.shuffle()
        }
        let card = deck.removeFirst()
        log.append("Three votes failed. The top card was played.")
        enact(card, powered: false)
    }

    private mutating func advancePresident() {
        if special, let resumeAfter {
            president = nextLiving(after: resumeAfter)
            special = false
            self.resumeAfter = nil
        } else {
            president = nextLiving(after: president)
        }
    }

    private func nextLiving(after id: Int) -> Int {
        var next = (id + 1) % players.count
        while !players[next].alive { next = (next + 1) % players.count }
        return next
    }

    private func nextVoter(from start: Int) -> Int {
        var next = start % players.count
        while !players[next].alive || votes[next] != nil {
            next = (next + 1) % players.count
        }
        return next
    }

    private mutating func finish(_ winner: Winner, _ note: String) {
        self.winner = winner
        self.note = note
        step = .over
        log.append(note)
    }
}
