import SwiftUI
import UniformTypeIdentifiers

struct PocketPosterTabView: View {
    @EnvironmentObject private var store: SpaceStore
    @State private var showImporter = false
    @State private var targetSlot: Slot = .both

    enum Slot { case lock, home, both }

    var body: some View {
        NavigationStack {
            List {
                Section("Каталог") {
                    Link("Открыть cowabun.ga/wallpapers", destination: URL(string: "https://cowabun.ga/wallpapers")!)
                }

                Section("Применить обои / .tendies в пространство") {
                    Button("Применить на экран блокировки") { targetSlot = .lock; showImporter = true }
                    Button("Применить на рабочий стол") { targetSlot = .home; showImporter = true }
                    Button("Применить на оба экрана") { targetSlot = .both; showImporter = true }
                }

                Section("Сброс") {
                    Button("Сбросить обои", role: .destructive) {
                        store.lockWallpaperURL = nil
                        store.homeWallpaperURL = nil
                    }
                }
            }
            .navigationTitle("PocketPoster")
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.image, .item]) { result in
                guard case .success(let picked) = result else { return }
                let saved = copyToDocuments(picked)
                switch targetSlot {
                case .lock: store.lockWallpaperURL = saved
                case .home: store.homeWallpaperURL = saved
                case .both:
                    store.lockWallpaperURL = saved
                    store.homeWallpaperURL = saved
                }
            }
        }
    }

    private func copyToDocuments(_ source: URL) -> URL {
        let access = source.startAccessingSecurityScopedResource()
        defer { if access { source.stopAccessingSecurityScopedResource() } }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dst = docs.appendingPathComponent("space_wp_\(UUID().uuidString)_\(source.lastPathComponent)")
        try? FileManager.default.copyItem(at: source, to: dst)
        return dst
    }
}
