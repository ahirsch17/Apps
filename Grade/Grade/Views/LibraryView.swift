import PhotosUI
import SwiftUI

struct LibraryView: View {
    @Environment(MediaStore.self) private var store
    @Environment(LookLibrary.self) private var library
    @State private var picks: [PhotosPickerItem] = []
    @State private var toast: String?
    @State private var saving = false
    @State private var confirmingRemoveAll = false
    @State private var showLegal = false
    @State private var path: [MediaItem.ID] = []

    private let columns = [GridItem(.adaptive(minimum: 108), spacing: 4)]

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.items.isEmpty && store.importing == 0 {
                    emptyState
                } else {
                    grid
                }
            }
            .navigationTitle("Grade")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: MediaItem.ID.self) { id in
                if let item = store.items.first(where: { $0.id == id }) {
                    EditorView(item: item, library: library)
                }
            }
            .toolbar {
                if !store.items.isEmpty {
                    ToolbarItem(placement: .principal) { Wordmark(height: 26) }
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Save all") { saveAll() }
                            .disabled(!store.items.contains(where: { $0.edit.isEdited }) || saving)
                    }
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Menu {
                            if store.items.contains(where: { $0.kind == .photo && $0.edit.scene == nil }) {
                                Button("Grade all", systemImage: "wand.and.stars") {
                                    Task { await store.gradeUngraded(library: library) }
                                }
                            }
                            if let copied = store.copiedEdit {
                                Button("Paste edit to all", systemImage: "doc.on.clipboard") {
                                    store.pasteToAll(copied, library: library)
                                    toast = "Pasted to \(store.items.count) photos"
                                }
                            }
                            Button("Terms & Privacy", systemImage: "doc.text") { showLegal = true }
                            Button("Remove all", systemImage: "trash", role: .destructive) {
                                confirmingRemoveAll = true
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle").accessibilityLabel("More")
                        }
                        picker { Text("Add") }
                    }
                }
            }
            .sheet(isPresented: $showLegal) { GradeLegalView() }
            .toast($toast)
            .confirmationDialog("Remove all photos from Grade?", isPresented: $confirmingRemoveAll, titleVisibility: .visible) {
                Button("Remove all", role: .destructive) { store.removeAll() }
            } message: {
                Text("Your originals in Photos aren't touched. Unsaved edits are lost.")
            }
            .overlay {
                if let label = store.progressLabel {
                    BusyOverlay(label: label, progress: store.progress)
                }
            }
        }
        .onChange(of: picks) { _, newValue in
            guard !newValue.isEmpty else { return }
            Task {
                await store.add(newValue)
                picks = []
                await store.gradeUngraded(library: library)
            }
        }
    }

    private var emptyState: some View {
        OpeningView(library: library, onTrySample: { Task { if let item = await store.addSample() { path = [item.id] } } }) {
            VStack(spacing: 8) {
                picker {
                    Text("Choose photos")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.accent, in: Capsule())
                        .foregroundStyle(.black)
                }
                Button("Terms & Privacy") { showLegal = true }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(minHeight: 36)
            }
        }
        .sheet(isPresented: $showLegal) { GradeLegalView() }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(store.items) { item in
                    NavigationLink(value: item.id) {
                        Thumbnail(item: item)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.kind == .video ? "Video" : "Photo")
                    .accessibilityValue(item.editLabel)
                    .contextMenu {
                        Button("Copy edit", systemImage: "doc.on.doc") {
                            store.copyEdit(from: item)
                            toast = "Edit copied"
                        }
                        .disabled(!item.edit.isEdited)
                        if let copied = store.copiedEdit {
                            Button("Paste edit", systemImage: "doc.on.clipboard") {
                                store.paste(copied, onto: item, library: library)
                            }
                        }
                        Button("Use this edit on all", systemImage: "square.stack.3d.down.right") {
                            store.pasteToAll(item.edit.transferable(), except: item, library: library)
                            toast = "Applied to \(store.items.count - 1) more"
                        }
                        .disabled(!item.edit.isEdited || store.items.count < 2)
                        Button("Remove", systemImage: "trash", role: .destructive) { store.remove(item) }
                    }
                }
                ForEach(0..<store.importing, id: \.self) { _ in
                    Theme.card
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(ProgressView())
                }
            }
            .padding(4)
        }
    }

    private func picker<Content: View>(@ViewBuilder label: () -> Content) -> some View {
        PhotosPicker(
            selection: $picks,
            maxSelectionCount: 40,
            matching: .any(of: [.images, .videos]),
            preferredItemEncoding: .current,
            label: label
        )
    }

    private func saveAll() {
        saving = true
        Task {
            let result = await store.saveAllEdited(library: library)
            saving = false
            if result.failed > 0 {
                toast = "Saved \(result.saved), \(result.failed) failed"
            } else {
                toast = "Saved \(result.saved) to Photos"
            }
        }
    }
}

/// The Grade name, used in the library bar.
struct Wordmark: View {
    let height: CGFloat

    var body: some View {
        Image("Wordmark")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("Grade")
            .accessibilityAddTraits(.isHeader)
    }
}

private struct Thumbnail: View {
    let item: MediaItem

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay(
                Image(uiImage: item.displayThumbnail)
                    .resizable()
                    .scaledToFill()
            )
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, .black.opacity(0.62)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 34)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottomLeading) {
                HStack(spacing: 4) {
                    if item.kind == .video {
                        Image(systemName: "video.fill")
                        Text(Duration.seconds(item.duration).formatted(.time(pattern: .minuteSecond)))
                    }
                    Spacer(minLength: 4)
                    if item.edit.isEdited {
                        Text(item.editLabel)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.black.opacity(0.45), in: Capsule())
                    }
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white)
                .padding(6)
            }
            .clipped()
    }
}
