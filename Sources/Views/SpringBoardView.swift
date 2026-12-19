import SwiftUI

struct SpringBoardView: View {
    @EnvironmentObject private var store: SpaceStore
    let openSheet: (SpaceSheet) -> Void

    private var dockItems: [(String, String, SpaceSheet)] {
        var items: [(String, String, SpaceSheet)] = [
            ("Dopamine", "bolt.shield.fill", .dopamine),
            ("PocketPoster", "photo.on.rectangle.fill", .pocketPoster),
            ("Settings", "gearshape.fill", .settings)
        ]
        if store.isJailbroken {
            items.append(("Sileo", "shippingbox.fill", .sileo))
        }
        if store.settings.fiveIconDock {
            items.append(("TrollStore", "arrow.down.app.fill", .trollStore))
        }
        return items
    }

    var body: some View {
        ZStack {
            WallpaperBackground(url: store.homeWallpaperURL ?? store.lockWallpaperURL, fallback: Color(red: 0.06, green: 0.08, blue: 0.14))

            VStack(spacing: 20) {
                HStack {
                    Text(store.isJailbroken ? "iOS 18 • JB" : "iOS 18")
                        .font(.caption.weight(.bold))
                    Spacer()
                    Button("Lock") { store.isLocked = true }
                        .font(.caption.weight(.semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.top, 8)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 4), spacing: 18) {
                    AppTile(title: "Dopamine", icon: "bolt.shield.fill", color: .indigo, hideLabel: store.settings.hideLabels) {
                        openSheet(.dopamine)
                    }
                    AppTile(title: "PocketPoster", icon: "photo.on.rectangle.fill", color: .purple, hideLabel: store.settings.hideLabels) {
                        openSheet(.pocketPoster)
                    }
                    AppTile(title: "Settings", icon: "gearshape.fill", color: .gray, hideLabel: store.settings.hideLabels) {
                        openSheet(.settings)
                    }
                    AppTile(title: "TrollStore", icon: "arrow.down.app.fill", color: .blue, hideLabel: store.settings.hideLabels) {
                        openSheet(.trollStore)
                    }
                    if store.isJailbroken {
                        AppTile(title: "Sileo", icon: "shippingbox.fill", color: .cyan, hideLabel: store.settings.hideLabels) {
                            openSheet(.sileo)
                        }
                    }
                    ForEach(store.installedIPAs) { app in
                        AppTile(title: app.name, icon: app.iconName, color: .teal, hideLabel: store.settings.hideLabels) {
                            store.statusBanner = "Запущено \(app.name) (\(app.bundleId))"
                        }
                    }
                }
                .padding(.horizontal, 16)

                Spacer()

                HStack(spacing: 14) {
                    ForEach(dockItems, id: \.0) { title, icon, sheet in
                        AppTile(title: title, icon: icon, color: Color(hex: store.settings.accentHex) ?? .blue, hideLabel: true) {
                            openSheet(sheet)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.black.opacity(store.settings.flatClassicMode ? 0.72 : 0.45))
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .padding(.horizontal, 14)
                .padding(.bottom, 16)
            }
        }
    }
}

enum SpaceSheet: Identifiable {
    case dopamine, sileo, trollStore, settings, pocketPoster
    var id: Self { self }
}

private struct AppTile: View {
    let title: String
    let icon: String
    let color: Color
    let hideLabel: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(width: 58, height: 58)
                    .background(color)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                if !hideLabel {
                    Text(title)
                        .font(.caption2.weight(.medium))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
            }
        }
    }
}
