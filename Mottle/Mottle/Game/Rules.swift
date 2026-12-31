import Foundation

struct Picture: Equatable {
    var rows: [String]

    var height: Int { rows.count }
    var width: Int { rows.first?.count ?? 0 }
    var count: Int { width * height }

    func color(at index: Int) -> Character {
        let row = index / width
        let column = index % width
        return Array(rows[row])[column]
    }

    var pictureCells: [Int] {
        (0..<count).filter { color(at: $0) != "." }
    }
}

struct Card: Equatable, Codable {
    var id: Int
    var color: Character
    var count: Int
    var link: Int?

    enum CodingKeys: String, CodingKey { case id, color, count, link }

    init(id: Int, color: Character, count: Int, link: Int? = nil) {
        self.id = id
        self.color = color
        self.count = count
        self.link = link
    }

    init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        id = try box.decode(Int.self, forKey: .id)
        let raw = try box.decode(String.self, forKey: .color)
        color = raw.first ?? "?"
        count = try box.decode(Int.self, forKey: .count)
        link = try box.decodeIfPresent(Int.self, forKey: .link)
    }

    func encode(to encoder: Encoder) throws {
        var box = encoder.container(keyedBy: CodingKeys.self)
        try box.encode(id, forKey: .id)
        try box.encode(String(color), forKey: .color)
        try box.encode(count, forKey: .count)
        try box.encodeIfPresent(link, forKey: .link)
    }
}

struct Bobbin: Equatable, Codable {
    var card: Card
}

struct Level: Equatable {
    var number: Int
    var title: String
    var chapter: String
    var picture: Picture
    var columns: [[Card]]
    var keyCell: Int?
    var sealedColumn: Int?
    var solution: [Int]
}

struct Game: Equatable, Codable {
    var levelNumber: Int
    /// True once that cube has been taken off the picture.
    var cleared: [Bool]
    var columns: [[Card]]
    var bobbins: [Bobbin]
    var keyOpened: Bool

    static let bobbinCount = 5

    static func start(_ level: Level) -> Game {
        Game(
            levelNumber: level.number,
            cleared: Array(repeating: false, count: level.picture.count),
            columns: level.columns,
            bobbins: [],
            keyOpened: level.keyCell == nil
        )
    }

    func isPicture(_ level: Level, _ index: Int) -> Bool {
        level.picture.color(at: index) != "."
    }

    func isClearedPicture(_ level: Level) -> Bool {
        level.picture.pictureCells.allSatisfy { cleared[$0] }
    }

    /// Open cells that a path can walk from outside the picture. A hole sealed by cubes does not count.
    func exterior(_ level: Level) -> [Bool] {
        let width = level.picture.width
        let height = level.picture.height
        var open = Array(repeating: false, count: level.picture.count)
        var queue: [Int] = []
        func offer(_ index: Int) {
            guard index >= 0, index < open.count, !open[index] else { return }
            guard !isPicture(level, index) || cleared[index] else { return }
            open[index] = true
            queue.append(index)
        }
        for row in 0..<height {
            for column in 0..<width where row == 0 || column == 0 || row == height - 1 || column == width - 1 {
                offer(row * width + column)
            }
        }
        // A picture inset from the grid edge is open wherever a blank cell touches the outside.
        // Blanks that do not touch the border still join the outside if a blank neighbor already did.
        var head = 0
        while head < queue.count {
            let index = queue[head]
            head += 1
            let row = index / width
            let column = index % width
            if column > 0 { offer(index - 1) }
            if column + 1 < width { offer(index + 1) }
            if row > 0 { offer(index - width) }
            if row + 1 < height { offer(index + width) }
        }
        // Blank cells anywhere on the rim are already offered. Also seed any blank that sits on the border
        // of the drawing even when the grid itself has a blank margin: those blanks are the outside.
        return open
    }

    /// A cube can be taken only when it shares a side with open space that connects to the outside.
    /// Touching only at a corner does not count.
    func reachable(_ level: Level, _ index: Int) -> Bool {
        guard isPicture(level, index), !cleared[index] else { return false }
        let width = level.picture.width
        let height = level.picture.height
        let row = index / width
        let column = index % width
        if row == 0 || column == 0 || row == height - 1 || column == width - 1 { return true }
        let outside = exterior(level)
        let neighbors = [index - 1, index + 1, index - width, index + width]
        for next in neighbors where outside[next] {
            return true
        }
        return false
    }

    func firstReachable(_ level: Level, color: Character) -> Int? {
        level.picture.pictureCells.first { reachable(level, $0) && level.picture.color(at: $0) == color }
    }

    /// A cube an animal can claim. Claimed cubes stay in the picture until that animal picks them up.
    func nextTarget(_ level: Level, color: Character, claimed: Set<Int>) -> Int? {
        level.picture.pictureCells.first {
            !claimed.contains($0) && reachable(level, $0) && level.picture.color(at: $0) == color
        }
    }

    mutating func pickUp(_ level: Level, cell: Int, penID: Int) {
        guard cell >= 0, cell < cleared.count, !cleared[cell] else { return }
        cleared[cell] = true
        if let index = bobbins.firstIndex(where: { $0.card.id == penID }) {
            bobbins[index].card.count = max(0, bobbins[index].card.count - 1)
        }
        openKey(level)
    }

    func columnOpen(_ level: Level, _ column: Int) -> Bool {
        if level.sealedColumn == column && !keyOpened { return false }
        return column < columns.count && !columns[column].isEmpty
    }

    func canPlace(_ level: Level, column: Int) -> Bool {
        guard columnOpen(level, column) else { return false }
        let card = columns[column][0]
        if let link = card.link {
            guard let partner = partnerColumn(link: link, besides: column), columnOpen(level, partner) else { return false }
            return bobbins.count + 2 <= Self.bobbinCount
        }
        return bobbins.count + 1 <= Self.bobbinCount
    }

    func partnerColumn(link: Int, besides column: Int) -> Int? {
        columns.indices.first { index in
            index != column && columns[index].first?.link == link
        }
    }

    mutating func place(_ level: Level, column: Int) -> Bool {
        guard release(level, column: column) else { return false }
        settle(level)
        return true
    }

    /// Move the front box, and its tied partner, into the slots. Cubes leave later, one at a time.
    mutating func release(_ level: Level, column: Int) -> Bool {
        guard canPlace(level, column: column) else { return false }
        let card = columns[column].removeFirst()
        bobbins.append(Bobbin(card: card))
        if let link = card.link, let partner = partnerColumn(link: link, besides: column) {
            let other = columns[partner].removeFirst()
            bobbins.append(Bobbin(card: other))
        }
        return true
    }

    /// Take one reachable cube. Boxes take turns, and each turn removes a single cube.
    /// `cursor` is the next box to serve. Returns false when no waiting box can reach its color.
    mutating func takeCube(_ level: Level, cursor: inout Int) -> Bool {
        openKey(level)
        guard !bobbins.isEmpty else { return false }
        if cursor >= bobbins.count { cursor = 0 }
        for offset in 0..<bobbins.count {
            let index = (cursor + offset) % bobbins.count
            guard bobbins[index].card.count > 0 else { continue }
            if let cell = firstReachable(level, color: bobbins[index].card.color) {
                cleared[cell] = true
                bobbins[index].card.count -= 1
                cursor = (index + 1) % bobbins.count
                openKey(level)
                return true
            }
        }
        return false
    }

    mutating func settle(_ level: Level) {
        var cursor = 0
        while takeCube(level, cursor: &cursor) {}
        bobbins.removeAll { $0.card.count == 0 }
        openKey(level)
    }

    mutating func finishGrab(_ level: Level) {
        bobbins.removeAll { $0.card.count == 0 }
        openKey(level)
    }

    private mutating func openKey(_ level: Level) {
        if let key = level.keyCell, cleared[key] { keyOpened = true }
    }

    func isWon(_ level: Level) -> Bool { isClearedPicture(level) }

    func isStuck(_ level: Level) -> Bool {
        if isWon(level) { return false }
        let working = bobbins.contains { firstReachable(level, color: $0.card.color) != nil && $0.card.count > 0 }
        if working { return false }
        let canOpen = columns.indices.contains { canPlace(level, column: $0) }
        return !canOpen
    }
}

enum Forge {
    static func level(number: Int, title: String, chapter: String, rows: [String], columns columnCount: Int, split: Int, stacked: Bool, linked: Bool, keyed: Bool, seed: UInt64) -> Level {
        let picture = Picture(rows: rows)
        var rng = Seed(seed)
        var cards = carve(picture, split: split, rng: &rng)
        if linked, cards.count >= 2 {
            let index = min(cards.count - 2, 1 + Int(rng.next() % UInt64(max(1, cards.count - 2))))
            cards[index].link = 1
            cards[index + 1].link = 1
        }
        var dealt = deal(cards, columns: max(columnCount, linked ? 2 : 1), stacked: stacked)
        var keyCell: Int?
        var sealed: Int?
        if keyed {
            let filledOrder = fillOrder(picture, cards: cards)
            if filledOrder.count > 3, dealt.count > 1 {
                keyCell = filledOrder[filledOrder.count / 2]
                sealed = dealt.count - 1
            }
        }
        var level = Level(
            number: number,
            title: title,
            chapter: chapter,
            picture: picture,
            columns: dealt,
            keyCell: keyCell,
            sealedColumn: sealed,
            solution: []
        )
        if let witness = witness(for: level) {
            level.solution = witness
            return level
        }
        if keyed {
            let filledOrder = fillOrder(picture, cards: cards)
            for column in dealt.indices {
                for cell in filledOrder.dropLast() {
                    level.sealedColumn = column
                    level.keyCell = cell
                    if let witness = witness(for: level) {
                        level.solution = witness
                        return level
                    }
                }
            }
            level.keyCell = nil
            level.sealedColumn = nil
            if let witness = witness(for: level) {
                level.solution = witness
                return level
            }
        }
        // A tight deal can bury the solution. Open the board until a path plays.
        dealt = deal(cards, columns: cards.count, stacked: false)
        level.columns = dealt
        level.keyCell = nil
        level.sealedColumn = nil
        level.solution = witness(for: level) ?? []
        return level
    }

    static func witness(for level: Level) -> [Int]? {
        var nodes = 0
        var seen = Set<String>()
        func walk(_ game: Game, _ moves: [Int]) -> [Int]? {
            if game.isWon(level) { return moves }
            if game.isStuck(level) || nodes > 60_000 { return nil }
            nodes += 1
            let key = game.columns.map { $0.map(\.id).description }.joined(separator: "|")
                + game.bobbins.map { "\($0.card.id):\($0.card.count)" }.joined(separator: ",")
                + game.cleared.map { $0 ? "1" : "0" }.joined()
                + (game.keyOpened ? "1" : "0")
            if !seen.insert(key).inserted { return nil }
            for column in level.columns.indices where game.canPlace(level, column: column) {
                var next = game
                guard next.place(level, column: column) else { continue }
                if let found = walk(next, moves + [column]) { return found }
            }
            return nil
        }
        return walk(Game.start(level), [])
    }

    private static func carve(_ picture: Picture, split: Int, rng: inout Seed) -> [Card] {
        var game = Game(
            levelNumber: 0,
            cleared: Array(repeating: false, count: picture.count),
            columns: [],
            bobbins: [],
            keyOpened: true
        )
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [], keyCell: nil, sealedColumn: nil, solution: [])
        var cards: [Card] = []
        var nextID = 1
        while !game.isClearedPicture(level) {
            let colors = Set(picture.pictureCells.compactMap { game.reachable(level, $0) ? picture.color(at: $0) : nil })
            guard !colors.isEmpty else { break }
            let ordered = colors.sorted()
            let color = ordered[Int(rng.next() % UInt64(ordered.count))]
            var made = 0
            while game.firstReachable(level, color: color) != nil {
                let cell = game.firstReachable(level, color: color)!
                game.cleared[cell] = true
                made += 1
            }
            var left = made
            let chunk = max(1, split)
            while left > 0 {
                let take = min(left, chunk == 1 ? left : max(1, min(left, 1 + Int(rng.next() % UInt64(chunk)))))
                cards.append(Card(id: nextID, color: color, count: take))
                nextID += 1
                left -= take
            }
        }
        return cards
    }

    private static func fillOrder(_ picture: Picture, cards: [Card]) -> [Int] {
        var game = Game(levelNumber: 0, cleared: Array(repeating: false, count: picture.count), columns: [], bobbins: [], keyOpened: true)
        let level = Level(number: 0, title: "", chapter: "", picture: picture, columns: [], keyCell: nil, sealedColumn: nil, solution: [])
        var order: [Int] = []
        for card in cards {
            var left = card.count
            while left > 0, let cell = game.firstReachable(level, color: card.color) {
                game.cleared[cell] = true
                order.append(cell)
                left -= 1
            }
        }
        return order
    }

    private static func deal(_ cards: [Card], columns: Int, stacked: Bool) -> [[Card]] {
        let count = max(1, columns)
        var board = Array(repeating: [Card](), count: count)
        if !stacked {
            for (index, card) in cards.enumerated() {
                board[index % count].append(card)
            }
            // Face-up boards still show a stack, but every card can be reached only from the top.
            // Keep early levels shallow by giving each card its own short column when there is room.
            if cards.count <= count {
                board = cards.map { [$0] }
            }
            return board
        }
        for (index, card) in cards.enumerated() {
            board[index % count].append(card)
        }
        return board
    }
}

struct Seed {
    var state: UInt64
    init(_ seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

enum Solver {
    static func solutionCount(_ level: Level, limit: Int = 3, nodeCap: Int = 80_000) -> Int {
        var found = 0
        var nodes = 0
        var seen = Set<String>()
        func walk(_ game: Game) {
            if found >= limit || nodes >= nodeCap { return }
            nodes += 1
            if game.isWon(level) {
                found += 1
                return
            }
            if game.isStuck(level) { return }
            let key = signature(game)
            if !seen.insert(key).inserted { return }
            for column in level.columns.indices where game.canPlace(level, column: column) {
                var next = game
                guard next.place(level, column: column) else { continue }
                walk(next)
                if found >= limit || nodes >= nodeCap { return }
            }
        }
        walk(Game.start(level))
        return found
    }

    private static func signature(_ game: Game) -> String {
        let fills = game.cleared.map { $0 ? "1" : "0" }.joined()
        let columns = game.columns.map { $0.map { "\($0.id)" }.joined(separator: ",") }.joined(separator: "|")
        let bobbins = game.bobbins.map { "\($0.card.id):\($0.card.count)" }.joined(separator: ",")
        return fills + "#" + columns + "#" + bobbins + (game.keyOpened ? "1" : "0")
    }
}
