import Foundation

enum Levels {
    static let all: [Level] = specs.enumerated().map { index, spec in
        Forge.level(
            number: index + 1,
            title: spec.title,
            chapter: spec.chapter,
            rows: spec.rows,
            columns: spec.columns,
            split: spec.split,
            stacked: spec.stacked,
            linked: spec.linked,
            keyed: spec.keyed,
            seed: UInt64(index + 11) &* 1_000_003
        )
    }

    static func level(_ number: Int) -> Level {
        all[max(0, min(all.count - 1, number - 1))]
    }

    private struct Spec {
        var title: String
        var chapter: String
        var rows: [String]
        var columns: Int
        var split: Int
        var stacked: Bool
        var linked: Bool
        var keyed: Bool
    }

    private static let specs: [Spec] = [
        Spec(title: "Moon", chapter: "Open cloth", rows: moon, columns: 4, split: 99, stacked: false, linked: false, keyed: false),
        Spec(title: "Leaf", chapter: "Open cloth", rows: leaf, columns: 5, split: 99, stacked: false, linked: false, keyed: false),
        Spec(title: "Cup", chapter: "Open cloth", rows: cup, columns: 5, split: 8, stacked: false, linked: false, keyed: false),
        Spec(title: "Boat", chapter: "Open cloth", rows: boat, columns: 5, split: 6, stacked: false, linked: false, keyed: false),
        Spec(title: "House", chapter: "Stacked thread", rows: house, columns: 4, split: 6, stacked: true, linked: false, keyed: false),
        Spec(title: "Fish", chapter: "Stacked thread", rows: fish, columns: 4, split: 5, stacked: true, linked: false, keyed: false),
        Spec(title: "Kite", chapter: "Stacked thread", rows: kite, columns: 4, split: 4, stacked: true, linked: false, keyed: false),
        Spec(title: "Cat", chapter: "Stacked thread", rows: cat, columns: 3, split: 4, stacked: true, linked: false, keyed: false),
        Spec(title: "Bell", chapter: "Tied pairs", rows: bell, columns: 4, split: 4, stacked: true, linked: true, keyed: false),
        Spec(title: "Pear", chapter: "Tied pairs", rows: pear, columns: 4, split: 4, stacked: true, linked: true, keyed: false),
        Spec(title: "Lamp", chapter: "Tied pairs", rows: lamp, columns: 4, split: 3, stacked: true, linked: true, keyed: false),
        Spec(title: "Moth", chapter: "Tied pairs", rows: moth, columns: 3, split: 3, stacked: true, linked: true, keyed: false),
        Spec(title: "Key", chapter: "Hidden stitch", rows: key, columns: 4, split: 3, stacked: true, linked: false, keyed: true),
        Spec(title: "Gate", chapter: "Hidden stitch", rows: gate, columns: 4, split: 3, stacked: true, linked: true, keyed: true),
        Spec(title: "Owl", chapter: "Hidden stitch", rows: owl, columns: 4, split: 3, stacked: true, linked: true, keyed: true),
        Spec(title: "Fox", chapter: "Hidden stitch", rows: fox, columns: 3, split: 3, stacked: true, linked: true, keyed: true),
        Spec(title: "Crown", chapter: "Tight cloth", rows: crown, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Ship", chapter: "Tight cloth", rows: ship, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Tower", chapter: "Tight cloth", rows: tower, columns: 3, split: 2, stacked: true, linked: false, keyed: true),
        Spec(title: "Mask", chapter: "Tight cloth", rows: mask, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Hound", chapter: "Tight cloth", rows: hound, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Garden", chapter: "Tight cloth", rows: garden, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Night", chapter: "Tight cloth", rows: night, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
        Spec(title: "Mottle", chapter: "Tight cloth", rows: finale, columns: 3, split: 2, stacked: true, linked: true, keyed: true),
    ]

    private static let moon = [
        "..........",
        "...aaaa...",
        "..aaaaaa..",
        ".aaaaaaaa.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "...aaaa...",
        "..........",
    ]

    private static let leaf = [
        "..........",
        "....aa....",
        "...abba...",
        "..abbbba..",
        ".abbbbbba.",
        "..abbbba..",
        "...abba...",
        "....aa....",
        ".....c....",
        "..........",
    ]

    private static let cup = [
        "..........",
        ".aaaaaaaa.",
        ".abbbbbba.",
        ".abbbbbba.",
        "..abbbba..",
        "...aaaa...",
        "....cc....",
        "...cccc...",
        "..........",
    ]

    private static let boat = [
        "..........",
        ".....a....",
        ".....a....",
        "..bbbbbb..",
        ".bbbbbbbb.",
        "cccccccccc",
        ".cccccccc.",
        "..cccccc..",
        "..........",
    ]

    private static let house = [
        "..........",
        "....aa....",
        "...aaaa...",
        "..aaaaaa..",
        ".aaaaaaaa.",
        ".bb.cc.bb.",
        ".bb.cc.bb.",
        ".bbbbbbbb.",
        ".bbbbbbbb.",
        "..........",
    ]

    private static let fish = [
        "..........",
        "..........",
        "..aaa..c..",
        ".aaaaaac..",
        "aaaabaaaaa",
        ".aaaaaac..",
        "..aaa..c..",
        "..........",
        "..........",
    ]

    private static let kite = [
        "..........",
        "....aa....",
        "...abba...",
        "..abbbaa..",
        "...abba...",
        "....aa....",
        ".....c....",
        "....c.c...",
        ".....c....",
        "..........",
    ]

    private static let cat = [
        "..........",
        ".aa....aa.",
        ".aaaaaaaa.",
        ".aabaabaa.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "...aaaa...",
        "..cc..cc..",
        "..........",
    ]

    private static let bell = [
        "..........",
        "....aa....",
        "...aaaa...",
        "..aaaaaa..",
        "..aaaaaa..",
        ".aaaaaaaa.",
        ".aaaaaaaa.",
        "...bbbb...",
        "....bb....",
        "..........",
    ]

    private static let pear = [
        "..........",
        "....cc....",
        "....cc....",
        "...aaaa...",
        "..aaaaaa..",
        ".aaaaaaaa.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "...aaaa...",
        "..........",
    ]

    private static let lamp = [
        "..........",
        "...aaaa...",
        "..aabbaa..",
        "..aabbaa..",
        "...aaaa...",
        "....cc....",
        "....cc....",
        "...cccc...",
        "..cccccc..",
        "..........",
    ]

    private static let moth = [
        "..........",
        ".aa....aa.",
        "aaa.aa.aaa",
        ".aaaaaaaa.",
        "..aa.aaa..",
        ".aaaaaaaa.",
        "aaa.aa.aaa",
        ".aa....aa.",
        "..........",
    ]

    private static let key = [
        "..........",
        "..aaaa....",
        ".aa..aa...",
        ".aa..aa...",
        "..aaaa....",
        "...aa.....",
        "...aaaa...",
        "...aa.....",
        "...aaaa...",
        "..........",
    ]

    private static let gate = [
        "..........",
        ".aaaaaaaa.",
        ".a......a.",
        ".a.bbbb.a.",
        ".a.b..b.a.",
        ".a.bbbb.a.",
        ".a......a.",
        ".aaaaaaaa.",
        ".cc....cc.",
        "..........",
    ]

    private static let owl = [
        "..........",
        "..aa..aa..",
        ".aaaaaaaa.",
        ".abbaabba.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "...acca...",
        "..cc..cc..",
        "..........",
    ]

    private static let fox = [
        "..........",
        ".aa....aa.",
        ".aaaaaaaa.",
        ".aabaabaa.",
        "..aaaaaa..",
        "...aaaa...",
        "..cc..cc..",
        ".cc....cc.",
        "..........",
    ]

    private static let crown = [
        "..........",
        ".a..aa..a.",
        ".aa.aa.aa.",
        ".aaaaaaaa.",
        ".abbbbbba.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "..........",
    ]

    private static let ship = [
        "..........",
        ".....a....",
        "....aaa...",
        ".....a....",
        ".bbbbbbbb.",
        "cccccccccc",
        ".cddccddc.",
        "..cccccc..",
        "..........",
    ]

    private static let tower = [
        "..........",
        "...aaaa...",
        "...abba...",
        "...aaaa...",
        "...aaaa...",
        "..aaaaaa..",
        "..abbbba..",
        "..aaaaaa..",
        ".aaaaaaaa.",
        "..........",
    ]

    private static let mask = [
        "..........",
        ".aaaaaaaa.",
        "aaaaaaaaaa",
        "aabbaabbaa",
        "aaaabbbaaa",
        ".aaa..aaa.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "..........",
    ]

    private static let hound = [
        "..........",
        ".aa.......",
        "aaaa...aa.",
        ".aaaaaaaa.",
        "..aaaaaa..",
        "..aa..aa..",
        ".cc....cc.",
        "..........",
    ]

    private static let garden = [
        "..........",
        "..a.bb.a..",
        ".aaabbaaa.",
        "..a.bb.a..",
        "....cc....",
        ".dddddddd.",
        "...dddd...",
        "....dd....",
        "..........",
    ]

    private static let night = [
        "..........",
        "...aaaa...",
        "..aa..aa..",
        ".aa.bb.aa.",
        ".aa.bb.aa.",
        "..aa..aa..",
        "...aaaa...",
        ".....c....",
        "....ccc...",
        "..........",
    ]

    private static let finale = [
        "..........",
        ".aa.bb.cc.",
        "aaaabbbbcc",
        ".aa.bb.cc.",
        "...dddd...",
        "..dddddd..",
        ".aa.bb.cc.",
        "aaaabbbbcc",
        ".aa.bb.cc.",
        "..........",
    ]
}
