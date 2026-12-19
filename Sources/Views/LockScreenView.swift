import SwiftUI
import UIKit

struct LockScreenView: View {
    @EnvironmentObject private var store: SpaceStore

    var body: some View {
        ZStack {
            WallpaperBackground(url: store.lockWallpaperURL ?? store.homeWallpaperURL, fallback: .black)

            VStack(spacing: 12) {
                Image(systemName: store.isJailbroken ? "lock.open.fill" : "lock.fill")
                    .font(.title3)
                    .foregroundColor(.white)

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(spacing: 4) {
                        Text(context.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.white.opacity(0.9))

                        Text(context.date, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                            .font(.system(size: 76, weight: .bold, design: store.settings.clockFontStyle == "Rounded" ? .rounded : .default))
                            .foregroundColor(.white)
                    }
                }

                Spacer()

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.isLocked = false
                    }
                } label: {
                    Text("Разблокировать iOS 18")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.black.opacity(0.75))
                        .clipShape(Capsule())
                }
                .padding(.bottom, 36)
            }
            .padding(.top, 56)
        }
    }
}

struct WallpaperBackground: View {
    let url: URL?
    let fallback: Color

    var body: some View {
        Group {
            if let url, let img = UIImage(contentsOfFile: url.path) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [fallback, Color(red: 0.08, green: 0.14, blue: 0.28)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
    }
}
