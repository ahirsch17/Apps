import SwiftUI

struct MainMenuView: View {
  @EnvironmentObject private var store: BluffLocationStore
  @AppStorage("player.name") private var name = ""
  @State private var code = ""
  @State private var showRules = false
  @FocusState private var focus: Field?

  private enum Field { case name, code }
  private var hasName: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

  var body: some View {
    GeometryReader { geo in
      ScrollView {
        VStack(spacing: 0) {
          Color.clear
            .frame(height: (focus == nil ? max(260, geo.size.height * 0.5) : 90) + geo.safeAreaInsets.top)
            .overlay { DisguiseScene() }
            .clipped()
            .overlay(alignment: .bottom) { title.offset(y: 22) }
            .accessibilityElement()
            .accessibilityLabel("BluffLocation")
            .accessibilityAddTraits(.isHeader)

          VStack(spacing: 14) {
            TextField("Your name", text: $name, prompt: Text("Your name").foregroundStyle(Map.faded))
              .font(Map.label(20))
              .foregroundStyle(Map.ink)
              .multilineTextAlignment(.center)
              .textInputAutocapitalization(.words)
              .autocorrectionDisabled()
              .focused($focus, equals: .name)
              .submitLabel(.done)
              .onChange(of: name) { _, new in if new.count > 14 { name = String(new.prefix(14)) } }
              .frame(height: 56)
              .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white))
              .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.ink.opacity(0.18), lineWidth: 2))

            // Never a dead button: without a name it takes you to the name box.
            Button("New game") {
              guard hasName else { return ask(for: .name, "Type your name first.") }
              focus = nil
              store.create(name: name)
            }
            .buttonStyle(KeyStyle())
            .disabled(store.isEntering)

            HStack(spacing: 10) {
              TextField("Code", text: $code, prompt: Text("Code").foregroundStyle(Map.faded))
                .font(.system(size: 22, weight: .heavy, design: .monospaced))
                .foregroundStyle(Map.ink)
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focus, equals: .code)
                .submitLabel(.join)
                .onSubmit(join)
                .onChange(of: code) { _, new in
                  let clean = RoomCode.clean(new).uppercased()
                  if clean != new { code = clean }
                }
                .frame(height: 58)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Map.ink.opacity(0.18), style: StrokeStyle(lineWidth: 2, dash: [7, 5])))
                .padding(.bottom, 5)
              Button("Join", action: join)
                .buttonStyle(KeyStyle.paper)
                .disabled(store.isEntering)
                .frame(width: 120)
            }

            if store.isEntering {
              ProgressView().tint(Map.pin).padding(.top, 4)
            } else if let message = store.message {
              Text(message)
                .font(Map.label(15))
                .foregroundStyle(Map.pinDark)
                .multilineTextAlignment(.center)
            }

            Button { showRules = true } label: {
              Label("How to play", systemImage: "questionmark.circle.fill")
                .font(Map.label(16))
                .foregroundStyle(Map.ink)
                .frame(minHeight: 44)
            }
          }
          .padding(.horizontal, 24)
          .padding(.top, 44)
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
    .onAppear { if code.isEmpty { code = store.lastCode } }
    .sheet(isPresented: $showRules) { RulesView() }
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
    store.message = message
    focus = field
  }

  private func join() {
    guard !store.isEntering else { return }
    guard hasName else { return ask(for: .name, "Type your name first.") }
    guard code.count == 6 else { return ask(for: .code, "Type the six characters of your friend's code.") }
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
