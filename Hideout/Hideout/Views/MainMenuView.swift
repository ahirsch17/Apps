import SwiftUI

struct MainMenuView: View {
  @EnvironmentObject private var store: HideoutStore
  @AppStorage("player.name") private var name = ""
  @State private var code = ""
  @State private var sheet: Sheet?
  @FocusState private var focus: Field?
  @Environment(\.dynamicTypeSize) private var typeSize

  private enum Field { case name, code }
  private enum Sheet: String, Identifiable { case rules, privacy; var id: String { rawValue } }

  var body: some View {
    GeometryReader { geo in
      ScrollView {
        VStack(spacing: 0) {
          Color.clear
            .frame(height: (focus == nil ? heroHeight(geo.size.height) : 90) + geo.safeAreaInsets.top)
            .overlay { DisguiseScene() }
            .clipped()
            .overlay(alignment: .bottom) { title.offset(y: 22) }
            .accessibilityElement()
            .accessibilityLabel("Hideout")
            .accessibilityAddTraits(.isHeader)

          VStack(spacing: geo.size.height < 700 ? 10 : 14) {
            TextField("Your name", text: $name, prompt: Text("Your name").foregroundStyle(Map.faded))
              .font(Map.label(20))
              .foregroundStyle(Map.ink)
              .multilineTextAlignment(.center)
              .textInputAutocapitalization(.words)
              .autocorrectionDisabled()
              .focused($focus, equals: .name)
              .submitLabel(.done)
              .onChange(of: name) { _, new in
                if new.count > NameRules.maxLength { name = String(new.prefix(NameRules.maxLength)) }
              }
              .padding(.horizontal, 12)
              .padding(.vertical, 10)
              .frame(minHeight: 56)
              .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.ink.opacity(0.18), lineWidth: 2))

            // Never a dead button: without a name it takes you to the name box.
            Button("New game") {
              guard checkName() else { return }
              focus = nil
              store.create(name: name)
            }
            .buttonStyle(KeyStyle())
            .disabled(store.isEntering)

            let joinLayout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            joinLayout {
              TextField("Game code", text: $code, prompt: Text("Code").foregroundStyle(Map.faded))
                .font(.system(.title2, design: .monospaced, weight: .heavy))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Map.ink)
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .focused($focus, equals: .code)
                .submitLabel(.join)
                .onSubmit(join)
                .onChange(of: code) { _, new in
                  let clean = RoomCode.clean(new).uppercased()
                  if clean != new { code = clean }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .frame(minHeight: 58)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.ink.opacity(0.18), style: StrokeStyle(lineWidth: 2, dash: [7, 5])))
                .padding(.bottom, 5)
              Button("Join", action: join)
                .buttonStyle(KeyStyle.paper)
                .disabled(store.isEntering)
                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 130)
            }

            if store.isEntering {
              HStack(spacing: 12) {
                ProgressView().tint(Map.pin)
                Text("Looking for the game nearby…")
                  .font(Map.label(15))
                  .foregroundStyle(Map.ink)
                Spacer(minLength: 0)
                Button("Cancel") { store.cancelEntry() }
                  .font(Map.label(15))
                  .foregroundStyle(Map.pinDark)
                  .frame(minHeight: 44)
              }
              .paperCard(12)
            } else if let message = store.message {
              Notice(text: message, settings: store.suggestsSettings)
            } else {
              Text("Play together in the same room. One person hosts and the rest join with the code.")
                .font(Map.label(14))
                .foregroundStyle(Map.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .paperCard(12)
            }

            ViewThatFits(in: .horizontal) {
              HStack(spacing: 16) { links }
              VStack(spacing: 0) { links }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Map.paper.opacity(0.9)))
          }
          .padding(.horizontal, 24)
          .padding(.top, 40)
          .padding(.bottom, 24)
          .frame(maxWidth: 480)
        }
        .frame(maxWidth: .infinity)
      }
      .animation(.snappy, value: focus)
      .scrollDismissesKeyboard(.interactively)
      .scrollBounceBehavior(.basedOnSize)
      .ignoresSafeArea(edges: .top)
    }
    .onAppear {
      if code.isEmpty { code = store.lastCode }
      #if DEBUG
      if Demo.scene != nil { name = Demo.players[0] }
      if Demo.scene == "rules" { sheet = .rules }
      if Demo.scene == "privacy" { sheet = .privacy }
      #endif
    }
    .sheet(item: $sheet) { sheet in
      switch sheet {
      case .rules: RulesView()
      case .privacy: PrivacyView()
      }
    }
  }

  /// Leaves room for the controls on shorter phones.
  private func heroHeight(_ height: CGFloat) -> CGFloat {
    if typeSize.isAccessibilitySize { return max(150, height * 0.25) }
    return min(max(170, height - 400), height * 0.52)
  }

  @ViewBuilder private var links: some View {
    menuLink("How to play") { sheet = .rules }
    menuLink("Practice solo") {
      focus = nil
      store.startPractice(name: name)
    }
    .disabled(store.isEntering)
    menuLink("Privacy") { sheet = .privacy }
  }

  private func menuLink(_ title: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Text(title)
        .font(Map.label(15))
        .foregroundStyle(Map.ink)
        .fixedSize()
        .frame(minHeight: 44)
    }
  }

  private var title: some View {
    Image("Wordmark").resizable().scaledToFit()
      .frame(maxWidth: 300)
      .padding(.horizontal, 22)
      .padding(.top, 12)
      .padding(.bottom, 14)
      .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Map.ink))
      .rotationEffect(.degrees(-2))
      .padding(.horizontal, 20)
  }

  private func ask(for field: Field, _ message: String) {
    store.show(message)
    focus = field
  }

  private func checkName() -> Bool {
    guard let problem = NameRules.problem(name) else { return true }
    ask(for: .name, problem.message)
    return false
  }

  private func join() {
    guard !store.isEntering, checkName() else { return }
    guard code.count == RoomCode.length else { return ask(for: .code, "Type the six characters of the host's code.") }
    focus = nil
    store.join(code: code, name: name)
  }
}

/// The game in one picture: a map full of pins, and one of them in disguise.
struct DisguiseScene: View {
  /// Where the other pins stand, as a share of the space, and how big.
  private static let others: [(x: CGFloat, y: CGFloat, size: CGFloat)] = [
    (0.14, 0.30, 46), (0.84, 0.26, 50), (0.30, 0.17, 34), (0.68, 0.13, 32), (0.10, 0.66, 56), (0.90, 0.62, 58),
  ]

  var body: some View {
    GeometryReader { geo in
      let w = geo.size.width, h = geo.size.height
      ZStack {
        MapBackground()
        ForEach(Self.others.indices, id: \.self) { i in
          let pin = Self.others[i]
          pinShadow(pin.size).position(x: pin.x * w, y: pin.y * h + pin.size * 0.64)
          PinShape().fill(Map.markers[(i + 1) % Map.markers.count])
            .overlay(alignment: .top) { Circle().fill(.white).padding(pin.size * 0.28).frame(width: pin.size, height: pin.size) }
            .frame(width: pin.size, height: pin.size * 1.28)
            .position(x: pin.x * w, y: pin.y * h)
        }
        pinShadow(h * 0.34).position(x: w / 2, y: h * 0.80)
        Image("SpyPin").resizable().scaledToFit()
          .frame(height: h * 0.57)
          .position(x: w / 2, y: h * 0.515)
      }
    }
    .accessibilityHidden(true)
  }

  private func pinShadow(_ width: CGFloat) -> some View {
    Ellipse().fill(Map.ink.opacity(0.2)).frame(width: width * 0.6, height: width * 0.15)
  }
}
