import Foundation

/// Sideways questions for practice. Every answer fits several places, so no single one gives a place away.
enum Conversation {
  enum Trait: String, CaseIterable {
    // Surroundings
    case indoors, outdoors, mixed
    // Noise
    case quiet, chatty, loud
    // Getting in
    case ticket, paid, free
    // How people spend their time
    case sitting, walking, active
    // Who greets you
    case desk, host, nobody
    // What to bring
    case kit, snack, nothing
    // When it's busiest
    case morning, daytime, evening, weekend
    // Dress
    case casual, sporty, dressed
    // How long
    case short, hours, day
    // Food
    case meal, nibbles, noFood
    // Who comes
    case families, everyone, groups
  }

  struct Answer: Equatable {
    let trait: Trait
    let text: String
  }

  struct Question: Equatable, Identifiable {
    let id: Int
    let text: String
    let answers: [Answer]
  }

  private static func q(_ id: Int, _ text: String, _ answers: [(Trait, String)]) -> Question {
    Question(id: id, text: text, answers: answers.map { Answer(trait: $0.0, text: $0.1) })
  }

  static let questions: [Question] = [
    q(0, "Would rain spoil this?", [
      (.indoors, "Not really. It's cozy inside whatever the weather."),
      (.outdoors, "A little. I'd check the forecast before coming."),
      (.mixed, "We'd manage. There's cover if anyone needs it."),
    ]),
    q(1, "How noisy is it right now?", [
      (.quiet, "Pretty calm. You can hear yourself think."),
      (.chatty, "A steady hum of people talking."),
      (.loud, "Loud enough that I have to lean in to hear you."),
    ]),
    q(2, "Did it cost anything to get in?", [
      (.ticket, "I had something to show at the entrance."),
      (.paid, "Getting in was free. I pay for what I get here."),
      (.free, "Nope, anyone can wander in."),
    ]),
    q(3, "Are you on your feet much?", [
      (.sitting, "Mostly I find a spot and stay put."),
      (.walking, "I drift from one thing to the next."),
      (.active, "I'm moving around a lot, yes."),
    ]),
    q(4, "Who did you speak to first?", [
      (.desk, "Someone behind a counter checked me in."),
      (.host, "The person in charge came over to welcome me."),
      (.nobody, "Nobody in particular. I just got going."),
    ]),
    q(5, "What did you bring along?", [
      (.kit, "A bag with a few things I need here."),
      (.snack, "Something to drink and a little extra for later."),
      (.nothing, "Just myself. Everything I need is here."),
    ]),
    q(6, "When is it busiest here?", [
      (.morning, "Early on, before most people's day gets going."),
      (.daytime, "Through the middle of the day."),
      (.evening, "Later, once work and school are done."),
      (.weekend, "Saturdays get the biggest crowds."),
    ]),
    q(7, "What are most people wearing?", [
      (.casual, "Everyday clothes, nothing fancy."),
      (.sporty, "Clothes made for moving around."),
      (.dressed, "A few people made an effort to look nice."),
    ]),
    q(8, "How long will you stay?", [
      (.short, "Not long. Half an hour or so."),
      (.hours, "A couple of hours, I'd say."),
      (.day, "Most of the day, maybe longer."),
    ]),
    q(9, "Is there anything to eat?", [
      (.meal, "Yes, and that's a big part of why people come."),
      (.nibbles, "You can grab a snack if you get peckish."),
      (.noFood, "Not really. I'd eat before I came."),
    ]),
    q(10, "Who usually comes here?", [
      (.families, "Lots of families and younger visitors."),
      (.everyone, "A real mix of all sorts of people."),
      (.groups, "People who share the same interest, mostly."),
    ]),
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

  static func places(fitting answer: Answer) -> Set<String> {
    Set(traits.filter { $0.value.contains(answer.trait) }.keys)
  }

  static func fits(_ place: String) -> Set<Trait> { traits[place] ?? [] }

  static func goodAnswers(to question: Question, at place: String) -> [Answer] {
    let mine = fits(place)
    return question.answers.filter { mine.contains($0.trait) }
  }
}

/// What a listener has gathered from the answers so far.
struct Evidence {
  private(set) var heard: [(speaker: String, answer: Conversation.Answer)] = []

  mutating func add(_ speaker: String, _ answer: Conversation.Answer) { heard.append((speaker, answer)) }

  /// Places that fit the most answers.
  func likelyPlaces() -> [String] {
    let all = Place.all.map(\.name)
    let scored = all.map { place -> (String, Int) in
      let traits = Conversation.fits(place)
      return (place, heard.filter { traits.contains($0.answer.trait) }.count)
    }
    let best = scored.map(\.1).max() ?? 0
    return scored.filter { $0.1 == best }.map(\.0)
  }

  /// How often each speaker said something that doesn't fit.
  func suspicion(of players: [String], at place: String) -> [String: Int] {
    let traits = Conversation.fits(place)
    var result = Dictionary(uniqueKeysWithValues: players.map { ($0, 0) })
    for (speaker, answer) in heard where result[speaker] != nil && !traits.contains(answer.trait) {
      result[speaker, default: 0] += 1
    }
    return result
  }
}
