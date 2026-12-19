import SwiftUI
import UniformTypeIdentifiers

struct TrollStoreSpaceView: View {
    @EnvironmentObject private var store: SpaceStore
    @State private var showImporter = false

    var body: some View {
        NavigationStack {
            List {
                Section("Установка IPA (внутри пространства)") {
                    Button("Выбрать .ipa из Файлов") { showImporter = true }
                }

                Section("Установленные приложения") {
                    if store.installedIPAs.isEmpty {
                        Text("Пока пусто").foregroundColor(.secondary)
                    } else {
                        ForEach(store.installedIPAs) { app in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(app.name).font(.headline)
                                Text(app.bundleId).font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("TrollStore")
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.data, .item]) { result in
                if case .success(let url) = result {
                    store.installVirtualIPA(from: url)
                }
            }
        }
    }
}
