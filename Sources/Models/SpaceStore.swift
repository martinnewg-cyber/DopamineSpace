import Foundation
import SwiftUI

struct RepoPackage: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let version: String
    let author: String
    let section: String
    let description: String
    let tweakKey: String?
}

struct RepoSource: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let urlString: String
    var packages: [RepoPackage]
    var lastError: String?

    init(id: UUID = UUID(), title: String, urlString: String, packages: [RepoPackage] = [], lastError: String? = nil) {
        self.id = id
        self.title = title
        self.urlString = urlString
        self.packages = packages
        self.lastError = lastError
    }
}

struct VirtualIPAApp: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let bundleId: String
    let fileName: String
    let iconName: String
    let installedAt: Date
}

struct TweakSettings: Codable {
    var snowEnabled: Bool = false
    var snowDensity: Double = 42
    var snowSpeed: Double = 1.0

    var fiveIconDock: Bool = false
    var hideLabels: Bool = false
    var flatClassicMode: Bool = true
    var clockFontStyle: String = "Classic"
    var accentHex: String = "#0A84FF"
}

@MainActor
final class SpaceStore: ObservableObject {
    @Published var isJailbroken: Bool = false
    @Published var isLocked: Bool = true
    @Published var settings = TweakSettings() { didSet { save() } }
    @Published var installedPackageIDs: Set<String> = [] { didSet { save() } }
    @Published var repos: [RepoSource] = [] { didSet { save() } }
    @Published var installedIPAs: [VirtualIPAApp] = [] { didSet { save() } }

    @Published var lockWallpaperURL: URL? = nil { didSet { save() } }
    @Published var homeWallpaperURL: URL? = nil { didSet { save() } }
    @Published var statusBanner: String? = nil

    private let storageKey = "DopamineSpace.iOS18.v1"

    private struct PersistedState: Codable {
        var isJailbroken: Bool
        var settings: TweakSettings
        var installedPackageIDs: [String]
        var repos: [RepoSource]
        var installedIPAs: [VirtualIPAApp]
        var lockWallpaperURL: URL?
        var homeWallpaperURL: URL?
    }

    init() {
        load()
        if repos.isEmpty {
            repos = [
                RepoSource(
                    title: "Local Space Repo",
                    urlString: "local://default",
                    packages: [
                        RepoPackage(id: "com.space.snow", name: "SnowOverlay", version: "1.4.0", author: "Space", section: "Tweaks", description: "Снег поверх LockScreen, SpringBoard и Settings.", tweakKey: "snow"),
                        RepoPackage(id: "com.space.dock5", name: "FiveIconDock", version: "1.0.2", author: "Space", section: "iOS 18", description: "5 иконок в доке.", tweakKey: "dock5"),
                        RepoPackage(id: "com.space.nolabels", name: "NoLabels", version: "1.1.0", author: "Space", section: "UI", description: "Скрывает подписи под иконками.", tweakKey: "nolabels"),
                        RepoPackage(id: "com.space.flatui", name: "ClassicFlatUI", version: "2.0.0", author: "Space", section: "UI", description: "Плоский интерфейс без стекла и блюра.", tweakKey: "flatui")
                    ]
                )
            ]
        }
    }

    func install(package: RepoPackage) {
        installedPackageIDs.insert(package.id)
        if let key = package.tweakKey { applyTweakKey(key, enabled: true) }
        statusBanner = "Установлено: \(package.name)"
    }

    func remove(package: RepoPackage) {
        installedPackageIDs.remove(package.id)
        if let key = package.tweakKey { applyTweakKey(key, enabled: false) }
        statusBanner = "Удалено: \(package.name)"
    }

    func applyTweakKey(_ key: String, enabled: Bool) {
        switch key {
        case "snow": settings.snowEnabled = enabled
        case "dock5": settings.fiveIconDock = enabled
        case "nolabels": settings.hideLabels = enabled
        case "flatui": settings.flatClassicMode = enabled
        default: break
        }
    }

    func installVirtualIPA(from url: URL) {
        let baseName = url.deletingPathExtension().lastPathComponent
        let app = VirtualIPAApp(
            id: UUID(),
            name: baseName.isEmpty ? "App" : baseName,
            bundleId: "com.trollspace.\(baseName.lowercased().replacingOccurrences(of: " ", with: ""))",
            fileName: url.lastPathComponent,
            iconName: "app.badge.checkmark",
            installedAt: Date()
        )
        installedIPAs.append(app)
        statusBanner = "TrollStore: установлено \(app.name)"
    }

    func addAndFetchRepo(urlString: String) async {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), ["http", "https"].contains(url.scheme?.lowercased() ?? "") else {
            statusBanner = "Некорректный URL репо"
            return
        }
        var repo = RepoSource(title: url.host ?? "Custom Repo", urlString: trimmed)
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            struct RemotePayload: Decodable {
                let name: String?
                let packages: [RepoPackage]
            }
            let decoded = try JSONDecoder().decode(RemotePayload.self, from: data)
            repo.title = decoded.name ?? repo.title
            repo.packages = decoded.packages
            repos.append(repo)
            statusBanner = "Репо добавлено (\(repo.packages.count))"
        } catch {
            repo.lastError = error.localizedDescription
            repos.append(repo)
            statusBanner = "Ошибка загрузки репо"
        }
    }

    func refreshAllRepos() async {
        for index in repos.indices {
            let raw = repos[index].urlString
            guard let url = URL(string: raw), ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { continue }
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                struct RemotePayload: Decodable {
                    let name: String?
                    let packages: [RepoPackage]
                }
                let decoded = try JSONDecoder().decode(RemotePayload.self, from: data)
                repos[index].title = decoded.name ?? repos[index].title
                repos[index].packages = decoded.packages
                repos[index].lastError = nil
            } catch {
                repos[index].lastError = error.localizedDescription
            }
        }
        save()
        statusBanner = "Репозитории обновлены"
    }

    private func save() {
        let payload = PersistedState(
            isJailbroken: isJailbroken,
            settings: settings,
            installedPackageIDs: Array(installedPackageIDs),
            repos: repos,
            installedIPAs: installedIPAs,
            lockWallpaperURL: lockWallpaperURL,
            homeWallpaperURL: homeWallpaperURL
        )
        if let data = try? JSONEncoder().encode(payload) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) else { return }
        isJailbroken = decoded.isJailbroken
        settings = decoded.settings
        installedPackageIDs = Set(decoded.installedPackageIDs)
        repos = decoded.repos
        installedIPAs = decoded.installedIPAs
        lockWallpaperURL = decoded.lockWallpaperURL
        homeWallpaperURL = decoded.homeWallpaperURL
    }
}
