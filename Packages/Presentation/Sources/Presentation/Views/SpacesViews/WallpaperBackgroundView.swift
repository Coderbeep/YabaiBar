// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Domain
import SwiftUI

/// A view that displays the desktop wallpaper as background for the spaces.
///
/// This view handles the wallpaper display logic, including proper cropping
/// and positioning to create an immersive menu bar experience.
struct WallpaperBackgroundView: View {
    /// The wallpaper image to display
    let wallpaper: NSImage

    /// Exact dimensions of this display's menu-bar panel.
    let width: Double
    let height: Double

    /// Gradually hands the captured wallpaper back to the native menu-bar
    /// material instead of exposing a hard vertical edge at half-screen.
    private var trailingBlendStart: Double {
        let blendWidth = min(160, max(80, width * 0.08))
        return max(0, (width - blendWidth) / width)
    }

    /// Softens only the very bottom edge into the system menu bar. Keeping the
    /// opaque region deep enough prevents native application menus showing through.
    private var bottomBlendStart: Double {
        let blendHeight = min(8, height * 0.25)
        return max(0, (height - blendHeight) / height)
    }

    // MARK: - Body

    var body: some View {
        Image(nsImage: wallpaper)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: width, height: height)
            .clipped()
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .white, location: 0),
                        .init(color: .white, location: trailingBlendStart),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .white, location: 0),
                        .init(color: .white, location: bottomBlendStart),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .tag("spaces-wallpaper-background")
    }
}

#Preview {
    // swiftlint:disable object_literal
    if let wallpaper = NSImage(named: "AppIcon") {
        WallpaperBackgroundView(
            wallpaper: wallpaper,
            width: 900,
            height: ConfigurationDefaults.menuBarHeight
        )
        .padding()
    } else {
        Text("No wallpaper available for preview")
            .foregroundColor(.secondary)
    }
    // swiftlint:enable object_literal
}
