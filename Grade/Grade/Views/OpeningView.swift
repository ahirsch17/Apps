import CoreImage
import SwiftUI

/// The first screen: one photo, wiped from flat to graded, look after look, by the app's own engine.
/// Drag the line yourself to compare.
struct OpeningView<Pick: View>: View {
    let library: LookLibrary
    var onTrySample: () -> Void
    @ViewBuilder var pick: () -> Pick

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var graded: [(name: String, image: UIImage)] = []
    @State private var index = 0
    /// How much of the width is graded, from the left.
    @State private var wipe: CGFloat = 0
    @State private var dragging = false

    private static var reel: [String] { ["azure", "golden", "tealorange", "portra", "noir"] }

    var body: some View {
        GeometryReader { geo in
            let full = CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom)
            ZStack(alignment: .bottom) {
                photo(Image("sample"), full)
                if graded.indices.contains(index) {
                    photo(Image(uiImage: graded[index].image), full)
                        .mask(alignment: .leading) { Rectangle().frame(width: full.width * wipe) }
                    line(full)
                }
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 380)
                    .allowsHitTesting(false)
                controls
                    .padding(.horizontal, 24)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 12)
            }
            .frame(width: full.width, height: full.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { drag in
                        dragging = true
                        wipe = min(max(drag.location.x / full.width, 0), 1)
                    }
                    .onEnded { _ in dragging = false }
            )
            .overlay(alignment: .topLeading) {
                Wordmark(height: 50)
                    .padding(.horizontal, 24)
                    .padding(.top, geo.safeAreaInsets.top + 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(alignment: .top) {
                        LinearGradient(colors: [.black.opacity(0.6), .clear], startPoint: .top, endPoint: .bottom)
                            .frame(height: 220)
                    }
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()
        }
        .background(.black)
        .task { await play() }
    }

    private func photo(_ image: Image, _ size: CGSize) -> some View {
        image
            .resizable()
            .scaledToFill()
            .frame(width: size.width, height: size.height)
            .clipped()
            .accessibilityHidden(true)
    }

    private func line(_ size: CGSize) -> some View {
        Rectangle()
            .fill(.white)
            .frame(width: 2, height: size.height)
            .overlay {
                Image(systemName: "chevron.left.chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 40, height: 40)
                    .background(.white, in: Circle())
            }
            .position(x: size.width * wipe, y: size.height / 2)
            .opacity(wipe > 0.01 && wipe < 0.99 ? 1 : 0)
            .accessibilityHidden(true)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(graded.indices.contains(index) ? graded[index].name : " ")
                .font(.system(size: 44, weight: .bold, design: .serif))
                .foregroundStyle(.white)
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.3), value: index)
            VStack(spacing: 6) {
                pick()
                Text("Add a set and Grade edits every photo. Open one only if it needs a fix.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(action: onTrySample) {
                    Text("Try it on this one")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
        }
    }

    private func play() async {
        if graded.isEmpty {
            let looks = Self.reel.compactMap { library.look("builtin.\($0)") }
            graded = await Task.detached(priority: .userInitiated) { Self.render(looks) }.value
        }
        guard !graded.isEmpty else { return }
        if reduceMotion { wipe = 0.5; return }
        while !Task.isCancelled {
            wipe = 0
            withAnimation(.easeInOut(duration: 1.5)) { wipe = 1 }
            try? await Task.sleep(for: .seconds(3.2))
            // Your finger on the line holds this look until you let go.
            while dragging { try? await Task.sleep(for: .seconds(1.5)) }
            guard !Task.isCancelled else { return }
            index = (index + 1) % graded.count
        }
    }

    nonisolated private static func render(_ looks: [Look]) -> [(name: String, image: UIImage)] {
        guard let sample = UIImage(named: "sample")?.cgImage else { return [] }
        let source = CIImage(cgImage: sample)
        return looks.compactMap { look in
            guard case .recipe(let recipe) = look.source else { return nil }
            let lut = LUTCache.shared.base(.recipe(recipe), protectSkin: true)
            return GradePipeline.cgImage(GradePipeline.apply(lut, to: source)).map { (look.name, UIImage(cgImage: $0)) }
        }
    }
}
