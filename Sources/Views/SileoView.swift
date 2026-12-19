import SwiftUI

struct SileoView: View {
    @EnvironmentObject private var store: SpaceStore
    @State private var tab = 0
    @State private var newRepoURL = ""
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $tab) {
                    Text("Packages").tag(0)
                    Text("Sources").tag(1)
                    Text("Search").tag(2)
                }
                .pickerStyle(.segmented)
                .padding()

                if tab == 0 {
                    List {
                        ForEach(store.repos) { repo in
                            Section(repo.title) {
                                ForEach(repo.packages) { pkg in
                                    packageRow(pkg)
                                }
                            }
                        }
                    }
                } else if tab == 1 {
                    List {
                        Section("Add JSON Repo") {
                            HStack {
                                TextField("https://.../repo.json", text: $newRepoURL)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                Button("Add") {
                                    let url = newRepoURL
                                    newRepoURL = ""
                                    Task { await store.addAndFetchRepo(urlString: url) }
                                }
                            }
                            Button("Refresh All Repos") {
                                Task { await store.refreshAllRepos() }
                            }
                        }
                        Section("Sources") {
                            ForEach(store.repos) { repo in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(repo.title).font(.headline)
                                    Text(repo.urlString).font(.caption).foregroundColor(.secondary)
                                    if let err = repo.lastError {
                                        Text(err).font(.caption2).foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    }
                } else {
                    List(filteredPackages) { pkg in
                        packageRow(pkg)
                    }
                    .searchable(text: $searchText)
                }
            }
            .navigationTitle("Sileo")
        }
    }

    private var filteredPackages: [RepoPackage] {
        let all = store.repos.flatMap(\.packages)
        guard !searchText.isEmpty else { return all }
        return all.filter { $0.name.localizedCaseInsensitiveContains(searchText) || $0.section.localizedCaseInsensitiveContains(searchText) }
    }

    private func packageRow(_ pkg: RepoPackage) -> some View {
        let installed = store.installedPackageIDs.contains(pkg.id)
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(pkg.name).font(.headline)
                Text("\(pkg.version) • \(pkg.section)").font(.caption).foregroundColor(.secondary)
                Text(pkg.description).font(.caption2).foregroundColor(.secondary)
            }
            Spacer()
            Button(installed ? "Remove" : "Get") {
                if installed { store.remove(package: pkg) } else { store.install(package: pkg) }
            }
            .buttonStyle(.borderedProminent)
            .tint(installed ? .red : .blue)
        }
    }
}
