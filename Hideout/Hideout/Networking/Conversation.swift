import Foundation

/// Yes-or-no questions. Each yes and each no fits several places, so one answer does not name the place.
enum Conversation {
  enum Trait: String, CaseIterable {
    case indoors, outdoors, mixed
    case quiet, chatty, loud
    case ticket, paid, free
    case sitting, walking, active
    case desk, host, nobody
    case kit, snack, nothing
    case morning, daytime, evening, weekend
    case casual, sporty, dressed
    case short, hours, day
    case meal, nibbles, noFood
    case families, everyone, groups
  }

  struct Question: Equatable, Identifiable {
    let id: Int
    let text: String
    let trait: Trait
  }

  static let questions: [Question] = [
    Question(id: 0, text: "Is it indoors?", trait: .indoors),
    Question(id: 1, text: "Is it outdoors?", trait: .outdoors),
    Question(id: 2, text: "Is it quiet?", trait: .quiet),
    Question(id: 3, text: "Is it loud?", trait: .loud),
    Question(id: 4, text: "Do you need a ticket?", trait: .ticket),
    Question(id: 5, text: "Can anyone walk in for free?", trait: .free),
    Question(id: 6, text: "Are you mostly sitting?", trait: .sitting),
    Question(id: 7, text: "Are you walking around?", trait: .walking),
    Question(id: 8, text: "Are you moving a lot?", trait: .active),
    Question(id: 9, text: "Is there a front desk?", trait: .desk),
    Question(id: 10, text: "Does someone welcome you?", trait: .host),
    Question(id: 11, text: "Do you bring a kit?", trait: .kit),
    Question(id: 12, text: "Is it busiest in the morning?", trait: .morning),
    Question(id: 13, text: "Is it busiest in the evening?", trait: .evening),
    Question(id: 14, text: "Is it busiest on the weekend?", trait: .weekend),
    Question(id: 15, text: "Do people dress up?", trait: .dressed),
    Question(id: 16, text: "Do people wear sporty clothes?", trait: .sporty),
    Question(id: 17, text: "Are you there most of the day?", trait: .day),
    Question(id: 18, text: "Is a meal a big part of it?", trait: .meal),
    Question(id: 19, text: "Can you grab a snack?", trait: .nibbles),
    Question(id: 20, text: "Do families come a lot?", trait: .families),
  ]

  static let traits: [String: Set<Trait>] = [
    "Lodge": [.indoors, .quiet, .ticket, .sitting, .host, .kit, .weekend, .casual, .day, .meal, .everyone, .outdoors],
    "Clinic": [.indoors, .quiet, .ticket, .sitting, .desk, .nothing, .morning, .casual, .hours, .noFood, .everyone],
    "Bakery": [.indoors, .chatty, .paid, .walking, .host, .nothing, .morning, .casual, .short, .meal, .everyone],
    "Diner": [.indoors, .chatty, .paid, .sitting, .host, .nothing, .morning, .casual, .hours, .meal, .families, .evening],
    "Art Class": [.indoors, .quiet, .ticket, .sitting, .host, .kit, .daytime, .casual, .hours, .noFood, .groups],
    "Market Stall": [.outdoors, .mixed, .chatty, .paid, .walking, .host, .kit, .weekend, .casual, .hours, .meal, .families, .morning, .free],
    "Lakeshore": [.outdoors, .quiet, .free, .active, .nobody, .snack, .weekend, .sporty, .day, .nibbles, .families, .walking],
    "Cinema": [.indoors, .dressed, .loud, .ticket, .sitting, .desk, .nothing, .evening, .casual, .hours, .nibbles, .everyone, .quiet],
    "Fairground": [.outdoors, .loud, .ticket, .walking, .desk, .nothing, .weekend, .casual, .hours, .nibbles, .families, .evening],
    "Airport": [.indoors, .loud, .chatty, .ticket, .walking, .desk, .kit, .morning, .casual, .hours, .nibbles, .everyone],
    "Coffee Shop": [.indoors, .chatty, .paid, .sitting, .desk, .kit, .morning, .casual, .short, .nibbles, .everyone, .nothing],
    "Gym": [.indoors, .chatty, .ticket, .active, .desk, .kit, .evening, .sporty, .hours, .noFood, .groups, .morning],
    "Library": [.indoors, .quiet, .free, .sitting, .nobody, .kit, .daytime, .casual, .hours, .noFood, .everyone],
    "Museum": [.indoors, .dressed, .quiet, .ticket, .walking, .desk, .nothing, .weekend, .casual, .hours, .nibbles, .families],
    "Zoo": [.outdoors, .mixed, .chatty, .ticket, .walking, .desk, .snack, .weekend, .casual, .day, .nibbles, .families, .daytime],
    "Amusement Park": [.outdoors, .loud, .ticket, .walking, .desk, .nothing, .weekend, .casual, .day, .nibbles, .families, .active],
    "Ferry Dock": [.mixed, .chatty, .ticket, .walking, .desk, .snack, .morning, .casual, .short, .nibbles, .everyone, .kit],
    "Bowling Alley": [.indoors, .loud, .paid, .active, .desk, .nothing, .evening, .casual, .hours, .nibbles, .families, .groups],
    "Subway": [.indoors, .loud, .ticket, .sitting, .nobody, .nothing, .morning, .casual, .short, .noFood, .everyone],
    "Barbershop": [.indoors, .chatty, .paid, .sitting, .host, .nothing, .weekend, .casual, .short, .noFood, .everyone],
    "Toy Workshop": [.indoors, .chatty, .ticket, .active, .host, .nothing, .daytime, .casual, .hours, .noFood, .groups, .families],
    "Fire Station": [.indoors, .mixed, .quiet, .free, .walking, .host, .nothing, .daytime, .sporty, .short, .noFood, .groups],
    "Summer Camp": [.mixed, .loud, .ticket, .active, .host, .kit, .daytime, .sporty, .day, .meal, .families, .outdoors],
    "Arcade": [.indoors, .loud, .paid, .active, .nobody, .nothing, .weekend, .casual, .hours, .nibbles, .families, .free],
    "Concert": [.mixed, .loud, .ticket, .active, .desk, .nothing, .evening, .dressed, .hours, .nibbles, .groups, .casual],
    "Talent Show": [.indoors, .loud, .ticket, .sitting, .host, .nothing, .evening, .dressed, .hours, .nibbles, .families, .free],
    "Farm": [.outdoors, .mixed, .quiet, .free, .active, .host, .nothing, .morning, .casual, .day, .nibbles, .families, .walking],
    "Camping Site": [.outdoors, .quiet, .ticket, .active, .nobody, .kit, .weekend, .sporty, .day, .meal, .groups, .families],
    "Aquarium": [.indoors, .chatty, .ticket, .walking, .desk, .nothing, .weekend, .casual, .hours, .nibbles, .families],
    "Ice Rink": [.mixed, .loud, .paid, .active, .desk, .kit, .weekend, .sporty, .hours, .nibbles, .families, .indoors, .casual],
  ]

  static func question(_ id: Int) -> Question? { questions.first { $0.id == id } }

  static func fits(_ place: String) -> Set<Trait> { traits[place] ?? [] }

  /// The true answer for someone who knows the place.
  static func answer(to question: Question, at place: String) -> Bool {
    fits(place).contains(question.trait)
  }

  static func places(answering question: Question, yes: Bool) -> Set<String> {
    Set(traits.filter { answer(to: question, at: $0.key) == yes }.keys)
  }
}

/// What a listener has gathered from the yes and no answers so far.
struct Evidence {
  private(set) var heard: [(speaker: String, question: Conversation.Question, yes: Bool)] = []

  mutating func add(_ speaker: String, _ question: Conversation.Question, yes: Bool) {
    heard.append((speaker, question, yes))
  }

  /// Places that fit the most answers.
  func likelyPlaces() -> [String] {
    let all = Place.all.map(\.name)
    let scored = all.map { place -> (String, Int) in
      (place, heard.filter { Conversation.answer(to: $0.question, at: place) == $0.yes }.count)
    }
    let best = scored.map(\.1).max() ?? 0
    return scored.filter { $0.1 == best }.map(\.0)
  }

  /// How often each speaker said something that doesn't fit.
  func suspicion(of players: [String], at place: String) -> [String: Int] {
    var result = Dictionary(uniqueKeysWithValues: players.map { ($0, 0) })
    for item in heard where result[item.speaker] != nil && Conversation.answer(to: item.question, at: place) != item.yes {
      result[item.speaker, default: 0] += 1
    }
    return result
  }
}
