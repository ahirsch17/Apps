import Foundation

/// One question and its answer in a practice round.
struct Exchange: Identifiable, Equatable {
  let id = UUID()
  let asker: String
  let answerer: String
  let question: String
  var answer: String?
}

/// What the person practicing can say right now.
enum PracticePrompt: Equatable {
  case wait
  /// Pick who to question next.
  case choose
  /// Choose a question to put to `target`.
  case ask(target: String, questions: [Conversation.Question])
  /// Answer the yes-or-no question `from` asked.
  case answer(from: String, question: Conversation.Question)
}

/// A solo round against three computer players, using the same rules as a real game.
/// Computer players only use what their own cards and the conversation tell them.
@MainActor
final class PracticeGame {
  static let botNames = ["Pip", "Juno", "Otis"]

  let link: NearbyLink
  private let network = LoopbackNetwork()
  private var bots: [(name: String, link: NearbyLink)] = []
  private var views: [String: Room] = [:]
  private var tasks: [Task<Void, Never>] = []
  private let pace: Double
  private var rounds = 0
  private var activeRound: Int?
  private var human = ""

  private var evidence = Evidence()
  private var asked: Set<Int> = []
  private var exchanges = 0
  private var handledTurn = -1
  private var handledVote: Int?
  private var handledFinal: String?
  private var pending: (asker: String, target: String, question: Conversation.Question)?
  private var thinking: (asker: String, target: String)?

  private(set) var log: [Exchange] = [] { didSet { onChange?() } }
  private(set) var prompt: PracticePrompt = .wait { didSet { onChange?() } }
  var onChange: (() -> Void)?

  /// `pace` scales how long the computer players wait between moves.
  init(pace: Double = 1, timing: HostRoom.Timing = HostRoom.Timing()) {
    self.pace = pace
    let network = network
    link = NearbyLink(transport: { network.transport() }, timing: timing)
    link.configureRoom = { [weak self] room in
      guard let self else { return }
      let human = room.host
      self.human = human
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
      // A computer player opens, so there's an example before the person's own turn.
      room.chooseStarter = { [weak self] players in
        let others = players.filter { $0 != human }
        if let previous = self?.lastSpy, players.contains(previous) { return previous }
        return others.randomElement() ?? human
      }
      let code = room.code
      onMain { [weak self] in self?.seatBots(code: code, human: human) }
    }
  }

  private var lastSpy: String?

  func stop() {
    clearTasks()
    bots.forEach { $0.link.disconnect() }
    bots = []
    views = [:]
    onChange = nil
  }

  private func seatBots(code: String, human: String) {
    let names = (Self.botNames + ["Moss"]).filter { !NameRules.same($0, human) }.prefix(3)
    for name in names {
      let network = network
      let bot = NearbyLink(transport: { network.transport() })
      views[name] = Room(code: code, me: name)
      bot.onConnected = { [weak bot] in
        bot?.send("join_game", ["room": code, "user": name])
      }
      bot.onEvent = { [weak self] event, data in
        self?.react(event, data, name: name)
      }
      bots.append((name, bot))
      bot.connect()
    }
  }

  private func react(_ event: String, _ data: [String: Any], name: String) {
    views[name]?.apply(event, data)
    guard let view = views[name] else { return }
    if event == "game_started", let round = view.round, round != activeRound { begin(round) }
    if view.stage == .over, event == "vote_results" || event == "spy_guess_result" || event == "game_ended" {
      if name == bots.first?.name {
        lastSpy = view.matchOver ? nil : view.spy
        clearTasks()
        pending = nil
        thinking = nil
        prompt = .wait
      }
      return
    }
    guard name == bots.first?.name, view.stage == .playing else { return }
    step(view)
  }

  private var handled = ""

  private func begin(_ round: Int) {
    clearTasks()
    activeRound = round
    evidence = Evidence()
    asked = []
    exchanges = 0
    handled = ""
    handledTurn = -1
    handledVote = nil
    handledFinal = nil
    pending = nil
    thinking = nil
    log = []
    prompt = .wait
  }

  private var table: Room? { bots.first.flatMap { views[$0.name] } }

  private func step(_ view: Room) {
    if let vote = view.accusation {
      guard handledVote != vote.id else { return }
      handledVote = vote.id
      for (index, bot) in bots.enumerated() where vote.voted.contains(bot.name) == false && bot.name != vote.suspect {
        later(1.2 + Double(index) * 0.6) { [weak self] in
          guard let self, let me = self.views[bot.name], me.accusation?.id == vote.id else { return }
          self.send(bot.name, "ballot", ["yes": self.agrees(me, with: vote), "id": vote.id])
        }
      }
      return
    }
    if view.finale {
      pending = nil
      thinking = nil
      prompt = .wait
      guard let name = view.finalAccuser, name != handledFinal else { return }
      handledFinal = name
      guard name != human else { return }
      later(1.5) { [weak self] in
        guard let self, let me = self.views[name], me.finalAccuser == name, me.accusation == nil else { return }
        self.send(name, "accuse", ["target": self.suspect(for: me)])
      }
      return
    }
    if view.spyRevealed {
      pending = nil
      thinking = nil
      prompt = .wait
      return
    }
    let key = "\(view.turn)-\(view.asked ?? "")-\(view.questionID ?? -1)-\(view.asker ?? "")"
    guard key != handled else { return }
    handled = key
    guard let asker = view.asker else { return }
    if let target = view.asked {
      thinking = (asker, target)
      if let id = view.questionID, let question = Conversation.question(id) {
        // The question is already out. A later refresh must not leave the table stuck.
        thinking = nil
        if pending?.question != question { put(question, from: asker, to: target) }
        return
      }
      prompt = .wait
      if asker == human {
        prompt = .ask(target: target, questions: choices())
      } else {
        later(1.0) { [weak self] in
          guard let self, self.table?.asked == target, self.table?.questionID == nil,
                let question = self.choices().randomElement() else { return }
          self.send(asker, "question", ["id": question.id])
        }
      }
      return
    }
    if view.turn == 0 || view.lastAsker != nil { nextQuestion() }
  }

  // MARK: Conversation

  /// The person chose who to question. Returns false when it isn't time for that.
  func choose() -> Bool {
    guard prompt == .choose else { return false }
    prompt = .wait
    return true
  }

  /// The person picked a question to ask.
  func ask(_ question: Conversation.Question) {
    guard case .ask(let target, let options) = prompt, options.contains(question) else { return }
    speak("question", ["id": question.id])
    put(question, from: human, to: target)
  }

  /// The person answered yes or no.
  func answer(_ yes: Bool) {
    guard case .answer = prompt else { return }
    speak("answer", ["yes": yes])
    reply(yes)
  }

  private func put(_ question: Conversation.Question, from asker: String, to target: String) {
    thinking = nil
    pending = (asker, target, question)
    asked.insert(question.id)
    if asked.count == Conversation.questions.count { asked = [] }
    prompt = .wait
    log.append(Exchange(asker: asker, answerer: target, question: question.text))
    if target == human {
      prompt = .answer(from: asker, question: question)
      return
    }
    whenRunning(1.2) { [weak self] in
      guard let self, let me = self.views[target], self.pending?.question == question else { return }
      let yes = self.botAnswer(me, question)
      self.send(target, "answer", ["yes": yes])
      self.reply(yes)
    }
  }

  private func reply(_ yes: Bool) {
    guard let current = pending else { return }
    pending = nil
    thinking = nil
    prompt = .wait
    if !log.isEmpty { log[log.count - 1].answer = yes ? "Yes" : "No" }
    evidence.add(current.target, current.question, yes: yes)
    exchanges += 1
    // The host may publish the new turn before this reply lands, so start the next question here too.
    if table?.asked == nil, table?.stage == .playing, table?.accusation == nil { nextQuestion() }
  }

  private func botAnswer(_ me: Room, _ question: Conversation.Question) -> Bool {
    if let place = me.location { return Conversation.answer(to: question, at: place) }
    // A computer spy copies whatever place seems most likely so far.
    let guess = evidence.heard.isEmpty ? Place.all.randomElement()!.name : evidence.likelyPlaces().randomElement()!
    return Conversation.answer(to: question, at: guess)
  }

  private func choices() -> [Conversation.Question] {
    let open = Conversation.questions.filter { !asked.contains($0.id) }.shuffled()
    let used = Conversation.questions.filter { asked.contains($0.id) }.shuffled()
    return Array((open + used).prefix(3))
  }

  private func nextQuestion() {
    guard let view = table else { return }
    let turn = view.turn
    if act(after: exchanges) {
      whenRunning(1.5) { [weak self] in
        guard let self, self.table?.turn == turn else { return }
        self.takeTurn()
      }
      return
    }
    takeTurn()
  }

  private func takeTurn() {
    guard let view = table, let asker = view.asker, pending == nil, thinking == nil else { return }
    guard asker != human else { return prompt = .choose }
    let turn = view.turn
    whenRunning(1.4) { [weak self] in
      guard let self, let view = self.table, view.turn == turn else { return }
      let targets = view.players.filter { $0 != asker && $0 != view.lastAsker }
      guard let target = targets.randomElement() else { return }
      // Bring the person in now and then.
      let due = self.exchanges >= 2 && !self.log.suffix(3).contains { $0.answerer == self.human }
      let chosen = targets.contains(self.human) && (due || Int.random(in: 0..<3) == 0) ? self.human : target
      self.send(asker, "ask", ["target": chosen])
    }
  }

  /// Returns true when a computer player ended the conversation instead.
  private func act(after count: Int) -> Bool {
    guard count >= 5, let view = table, view.clockRunning else { return false }
    for bot in bots.shuffled() {
      guard let me = views[bot.name] else { continue }
      if me.isSpy {
        let likely = evidence.likelyPlaces()
        if count >= 7, likely.count <= 2 || count >= 10 {
          send(bot.name, "reveal_spy", [:])
          let guess = likely.randomElement() ?? Place.all[0].name
          later(2.5) { [weak self] in self?.send(bot.name, "guess_location", ["location": guess]) }
          return true
        }
      } else if me.canAccuse, count % 2 == 1, let place = me.location {
        let scores = evidence.suspicion(of: me.suspects, at: place)
        if let top = scores.max(by: { $0.value < $1.value }), top.value >= 1 {
          send(bot.name, "accuse", ["target": top.key])
          // If the vote fails the conversation picks up again with the same asker.
          return true
        }
      }
    }
    return false
  }

  private func suspect(for me: Room) -> String {
    guard let place = me.location else { return me.suspects.randomElement()! }
    let scores = evidence.suspicion(of: me.suspects, at: place)
    let top = scores.values.max() ?? 0
    return scores.filter { $0.value == top }.keys.randomElement() ?? me.suspects[0]
  }

  private func agrees(_ me: Room, with vote: Accusation) -> Bool {
    guard let place = me.location else {
      // A computer spy goes along with blaming someone else.
      return vote.suspect != me.me
    }
    let scores = evidence.suspicion(of: me.suspects, at: place)
    let theirs = scores[vote.suspect] ?? 0
    let top = scores.values.max() ?? 0
    if top == 0 { return me.finale && Int.random(in: 0..<3) == 0 }
    return theirs > 0 && theirs == top
  }

  // MARK: Plumbing

  /// The person practicing talks on their own connection. Computer players have their own.
  private func speak(_ event: String, _ data: [String: Any]) {
    guard let round = activeRound else { return }
    var payload = data
    payload["round_id"] = round
    link.send(event, payload)
  }

  private func send(_ name: String, _ event: String, _ data: [String: Any]) {
    guard let bot = bots.first(where: { $0.name == name }), let round = activeRound else { return }
    var payload = data
    payload["round_id"] = round
    bot.link.send(event, payload)
  }

  /// Runs once the clock is running again, so a vote doesn't talk over the conversation.
  private func whenRunning(_ seconds: Double, _ work: @escaping @MainActor () -> Void) {
    later(seconds) { [weak self] in
      guard let self, let view = self.table, view.stage == .playing else { return }
      if view.clockRunning { return work() }
      if view.accusation != nil, !view.finale { self.whenRunning(0.8, work) }
    }
  }

  private func clearTasks() {
    tasks.forEach { $0.cancel() }
    tasks = []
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
