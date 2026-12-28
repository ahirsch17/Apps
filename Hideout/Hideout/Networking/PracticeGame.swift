import Foundation

/// A solo round against three computer players, using the same rules as a real game.
@MainActor
final class PracticeGame {
  static let botNames = ["Pip", "Juno", "Otis"]

  let link: NearbyLink
  private let network = LoopbackNetwork()
  private var bots: [NearbyLink] = []
  private var tasks: [Task<Void, Never>] = []
  private let pace: Double
  private var rounds = 0
  private var activeRound = 0

  /// `pace` scales how long the computer players wait between moves.
  init(pace: Double = 1, timing: HostRoom.Timing = HostRoom.Timing()) {
    self.pace = pace
    let network = network
    link = NearbyLink(transport: { network.transport() }, timing: timing)
    link.configureRoom = { [weak self] room in
      guard let self else { return }
      let human = room.host
      // The first practice round is as an agent and the second as the spy, so both sides are seen.
      room.chooseSpy = { [weak self] players in
        guard let self else { return players[0] }
        self.rounds += 1
        let others = players.filter { $0 != human }
        switch self.rounds {
        case 1: return others.randomElement() ?? human
        case 2: return human
        default: return players.randomElement() ?? human
        }
      }
      let code = room.code
      onMain { [weak self] in self?.seatBots(code: code, human: human) }
    }
  }

  func stop() {
    tasks.forEach { $0.cancel() }
    tasks = []
    bots.forEach { $0.disconnect() }
    bots = []
  }

  private func seatBots(code: String, human: String) {
    let names = (Self.botNames + ["Moss"]).filter { !NameRules.same($0, human) }.prefix(3)
    for (index, name) in names.enumerated() {
      let network = network
      let bot = NearbyLink(transport: { network.transport() })
      bot.onConnected = { [weak bot] in
        bot?.send("join_game", ["room": code, "user": name])
      }
      bot.onEvent = { [weak self, weak bot] event, data in
        guard let self, let bot else { return }
        self.react(event, data, bot: bot, name: name, index: index, human: human)
      }
      bots.append(bot)
      bot.connect()
    }
  }

  private func react(_ event: String, _ data: [String: Any], bot: NearbyLink, name: String, index: Int, human: String) {
    switch event {
    case "game_started":
      let round = data["round_id"] as? Int ?? 0
      if round != activeRound {
        activeRound = round
        tasks.forEach { $0.cancel() }
        tasks = []
      }
      let players = (data["room_state"] as? [String: Any])?["players"] as? [String] ?? []
      let isSpy = data["is_spy"] as? Bool ?? false
      let place = data["location"] as? String
      let clues = place.flatMap { Clues.byPlace[$0] } ?? Clues.vague
      let first = clues[index % clues.count]
      let second = clues[(index + 1) % clues.count]
      later(2 + Double(index) * 4) { [weak self] in self?.say(name, first) }
      later(16 + Double(index) * 5) { [weak self] in self?.say(name, second) }
      if isSpy {
        later(45) { [weak self] in
          let actual = self?.link.room?.currentPlace ?? "Beach"
          let guess = Bool.random() ? actual : Place.all.randomElement()!.name
          bot.send("guess_location", ["location": guess])
        }
      } else {
        let suspects = players.filter { $0 != name }
        later(30 + Double(index) * 3) { [weak self] in
          // Computer players sometimes see through the spy, and sometimes don't.
          let spy = self?.link.room?.currentSpy
          let target = (Bool.random() ? spy : nil) ?? suspects.randomElement() ?? human
          bot.send("vote_spy", ["vote_for": target])
        }
      }
    case "vote_results", "spy_guess_result", "game_ended":
      tasks.forEach { $0.cancel() }
      tasks = []
    default:
      break
    }
  }

  private func say(_ name: String, _ clue: String) {
    link.room?.announce("practice_clue", ["user": name, "text": clue])
  }

  private func later(_ seconds: Double, _ work: @escaping @MainActor () -> Void) {
    let wait = seconds * pace
    tasks.append(Task {
      try? await Task.sleep(for: .seconds(wait))
      guard !Task.isCancelled else { return }
      work()
    })
  }
}

/// Short hints the computer players give during practice.
enum Clues {
  static let vague = [
    "It's usually pretty busy here.",
    "I come here every now and then.",
    "You can find people of all ages here.",
    "I'd say it's a fairly normal place.",
  ]

  static let byPlace: [String: [String]] = [
    "Hotel": ["I needed a key card to get in.", "Someone offered to carry my bags.", "Breakfast is included if you get up early."],
    "Hospital": ["I hope my visit is quick.", "I hope I don't have to stay overnight.", "Visiting hours end soon."],
    "Corporate Party": ["My manager is giving a speech.", "Everyone from the office showed up.", "It's strange seeing coworkers relax."],
    "Restaurant": ["We had to book a table.", "I can't decide what to order.", "Someone will bring the bill at the end."],
    "School": ["A bell rings every hour.", "I forgot my homework.", "Recess is the best part of the day."],
    "Supermarket": ["I grabbed a cart on the way in.", "I always forget something on my list.", "The frozen aisle is chilly."],
    "Beach": ["I should have brought sunscreen.", "I took my shoes off as soon as I arrived.", "The waves are loud today."],
    "Movie Theatre": ["Please turn off your phone.", "The snacks cost more than I expected.", "I like sitting in the middle row."],
    "Circus": ["Look up, something is happening overhead.", "The host has a very loud voice.", "The performers make me nervous."],
    "Airport": ["I had to go through a checkpoint to get in.", "Where I need to be changed twice.", "I hope my luggage made it."],
    "Coffee Shop": ["They spelled my name wrong on the cup.", "I need something to wake me up.", "It smells wonderful in the morning."],
    "Gym": ["I'm sweating already.", "I came to get stronger.", "Someone is using the machine I wanted."],
    "Library": ["We should keep our voices down.", "I have to return these in two weeks.", "The shelves go on forever."],
    "Museum": ["Please don't touch anything on display.", "Some of these things are ancient.", "I rented an audio guide."],
    "Zoo": ["I can't get too close to what I came to see.", "Feeding time is at noon.", "The tall ones are my favorite."],
    "Amusement Park": ["I waited an hour for two minutes of fun.", "I screamed the whole way down.", "I won a giant stuffed animal."],
    "Cruise Ship": ["", "My cabin is tiny.", "The buffet never seems to close."],
    "Bowling Alley": ["I had to rent special shoes.", "I keep missing to the side.", "Knocking everything down is the goal."],
    "Subway": ["It's underground and crowded.", "Mind the gap.", "I tapped my card to get through."],
    "Spa / Salon": ["I came here to relax and look nice.", "My appointment is for a trim.", "I feel much more relaxed now."],
    "Police Station": ["I came to report a missing bike.", "People in uniform are coming and going.", "Everyone working here seems very official."],
    "Fire Station": ["There's a big vehicle waiting inside.", "They have a quick way to get downstairs.", "The alarm could go off any second."],
    "University Campus": ["My next class is all the way across.", "Finals are next week.", "I live just a short walk from class."],
    "Shopping Mall": ["Lunch is upstairs.", "There are stores on every floor.", "I'm carrying way too many bags."],
    "Concert": ["The crowd is singing along.", "I hope they come back for one more.", "The speakers are really loud."],
    "Talent Show": ["The judges are holding up scores.", "Everyone performs something different.", "I'm nervous about my act."],
    "Farm": ["The mornings start very early here.", "There's a lot of work to do outdoors.", "I helped out before breakfast."],
    "Camping Site": ["We brought our own shelter.", "I'm making a snack over the fire.", "I forgot something warm to sleep in."],
    "Aquarium": ["There's water on the other side of the glass.", "Something big just passed over my head.", "Some of them seem to glow."],
    "Wedding Reception": ["Everyone is watching the couple dance.", "Someone is about to give a toast.", "Dessert is taller than usual."],
  ]
}
