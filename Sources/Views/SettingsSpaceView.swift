import SwiftUI

struct SettingsSpaceView: View {
    @EnvironmentObject private var store: SpaceStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Экран блокировки (часы)") {
                    Picker("Шрифт часов", selection: $store.settings.clockFontStyle) {
                        Text("Classic").tag("Classic")
                        Text("Rounded").tag("Rounded")
                    }
                }

                Section("Твики пространства") {
                    Toggle("SnowOverlay", isOn: $store.settings.snowEnabled)
                    if store.settings.snowEnabled {
                        VStack(alignment: .leading) {
                            Text("Плотность: \(Int(store.settings.snowDensity))")
                            Slider(value: $store.settings.snowDensity, in: 10...120)
                        }
                        VStack(alignment: .leading) {
                            Text("Скорость: \(String(format: "%.1f", store.settings.snowSpeed))")
                            Slider(value: $store.settings.snowSpeed, in: 0.2...3.0)
                        }
                    }

                    Toggle("FiveIconDock", isOn: $store.settings.fiveIconDock)
                    Toggle("NoLabels", isOn: $store.settings.hideLabels)
                    Toggle("ClassicFlatUI (без стекла)", isOn: $store.settings.flatClassicMode)
                }

                Section("Акцент") {
                    Picker("Цвет", selection: $store.settings.accentHex) {
                        Text("Blue").tag("#0A84FF")
                        Text("Mint").tag("#30D158")
                        Text("Orange").tag("#FF9F0A")
                        Text("Pink").tag("#FF375F")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
