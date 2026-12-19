import SwiftUI

@main
struct DopamineSpaceApp: App {
    @StateObject private var store = SpaceStore()
    @State private var activeSheet: SpaceSheet?

    var body: some Scene {
        WindowGroup {
            ZStack {
                if store.isLocked {
                    LockScreenView()
                } else {
                    SpringBoardView { activeSheet = $0 }
                }

                if store.settings.snowEnabled {
                    SnowOverlayView(density: Int(store.settings.snowDensity), speed: store.settings.snowSpeed)
                        .allowsHitTesting(false)
                        .ignoresSafeArea()
                }

                if let banner = store.statusBanner {
                    VStack {
                        Text(banner)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.85))
                            .clipShape(Capsule())
                            .onTapGesture { store.statusBanner = nil }
                        Spacer()
                    }
                    .padding(.top, 48)
                }
            }
            .environmentObject(store)
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .dopamine:
                    DopamineJailbreakView { activeSheet = nil }
                case .sileo:
                    SileoView()
                case .trollStore:
                    TrollStoreSpaceView()
                case .settings:
                    SettingsSpaceView()
                case .pocketPoster:
                    PocketPosterTabView()
                }
            }
        }
    }
}

struct SnowOverlayView: View {
    let density: Int
    let speed: Double

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * speed
            Canvas { context, size in
                for i in 0..<max(1, density) {
                    let seed = Double(i * 97 + 13)
                    let x = ((sin(seed) * 0.5 + 0.5) * size.width + CGFloat(t * (12 + seed.truncatingRemainder(dividingBy: 24)))).truncatingRemainder(dividingBy: size.width)
                    let y = (CGFloat(t * (38 + seed.truncatingRemainder(dividingBy: 55))) + CGFloat(seed.truncatingRemainder(dividingBy: size.height))).truncatingRemainder(dividingBy: size.height)
                    let r = CGFloat(1.5 + (seed.truncatingRemainder(dividingBy: 3.0)))
                    let rect = CGRect(x: x, y: y, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.85)))
                }
            }
        }
    }
}

extension Color {
    init?(hex: String) {
        var str = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if str.hasPrefix("#") { str.removeFirst() }
        guard str.count == 6, let val = UInt64(str, radix: 16) else { return nil }
        self.init(
            red: Double((val >> 16) & 0xFF) / 255,
            green: Double((val >> 8) & 0xFF) / 255,
            blue: Double(val & 0xFF) / 255
        )
    }
}
