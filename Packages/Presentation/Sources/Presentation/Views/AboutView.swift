// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Added fork attribution.
// Modified 2026-12-29: Show the AGPL and bundled component notices.

import SwiftUI

/// A view that displays information about the YabaiBar application.
///
/// This view presents an About window similar to macOS's "About this Mac",
/// showing the app icon, version information, and comprehensive details about the app.
struct AboutView: View {
    /// The app version from the bundle.
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    /// The app build number from the bundle.
    private var appBuild: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    @State private var showingLicense: LicenseItem?

    private let licenses = [
        LicenseItem(name: "yabai", license: "MIT", fileName: "Yabai-MIT"),
        LicenseItem(name: "TOMLKit", license: "MIT", fileName: "TOMLKit-MIT"),
        LicenseItem(name: "toml++", license: "MIT", fileName: "TomlPlusPlus-MIT"),
        LicenseItem(name: "AsyncFileMonitor", license: "MIT", fileName: "AsyncFileMonitor-MIT"),
        LicenseItem(
            name: "Swift Collections",
            license: "Apache 2.0 with Swift exception",
            fileName: "SwiftCollections"
        ),
        LicenseItem(name: "ModifiedCopyMacro", license: "MIT", fileName: "ModifiedCopyMacro-MIT")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // App Icon
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable()
                    .frame(width: 72, height: 72)
                    .cornerRadius(16)
                    .standardShadow()
                    .accessibleImage("App Icon")
                    .tag("about-app-icon")

                // App Name
                Text(LocalizedStringResource("YabaiBar"))
                    .font(.largeTitle)
                    .foregroundColor(.primary)
                    .tag("about-app-name")

                // Version
                HStack(spacing: 4) {
                    Text(LocalizedStringResource("Version \(appVersion) (\(appBuild))"))
                        .font(.title3)
                        .foregroundColor(.themeSecondary)
                        .tag("about-version")

                    #if DEBUG
                        Text(LocalizedStringResource("Debug"))
                            .font(.headline)
                            .foregroundColor(.themeWarning)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.themeWarning.opacity(0.1))
                            .cornerRadius(8)
                            .tag("about-debug-badge")
                    #endif
                }

                // Original author and fork maintainer credits
                VStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Text(LocalizedStringResource("AeroSpaceBar © 2025–2026"))
                            .secondaryText()
                            .tag("about-original-author-label")

                        Button(
                            action: {
                                if let url = URL(string: "https://github.com/rdrkr") {
                                    NSWorkspace.shared.open(url)
                                }
                            },
                            label: {
                                Text(LocalizedStringResource("Ronen Druker"))
                                    .font(.subheadline)
                            }
                        )
                        .settingsButton()
                        .tag("about-original-author-link")
                    }

                    HStack(spacing: 4) {
                        Text(LocalizedStringResource("YabaiBar modifications © 2026"))
                            .secondaryText()
                            .tag("about-fork-maintainer-label")

                        Button(
                            action: {
                                if let url = URL(string: "https://github.com/Coderbeep") {
                                    NSWorkspace.shared.open(url)
                                }
                            },
                            label: {
                                Text(LocalizedStringResource("Jakub Kubiak"))
                                    .font(.subheadline)
                            }
                        )
                        .settingsButton()
                        .tag("about-fork-maintainer-link")
                    }
                }

                VStack(spacing: 6) {
                    Text(
                        LocalizedStringResource(
                            "You may modify and redistribute YabaiBar under the GNU AGPL v3. It comes without warranty."
                        )
                    )
                    .secondaryText()
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                    Button(LocalizedStringResource("View GNU AGPL v3")) {
                        showingLicense = LicenseItem(name: "YabaiBar", license: "AGPL v3", fileName: "YabaiBar-AGPL")
                    }
                    .settingsButton()
                }

                Divider()

                // Acknowledgements
                VStack(spacing: 8) {
                    Text(LocalizedStringResource("Acknowledgements"))
                        .font(.headline)
                        .foregroundColor(.primary)
                        .tag("about-acknowledgements-title")

                    ForEach(licenses) { dependency in
                        HStack(spacing: 6) {
                            Text(dependency.name)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                                .tag("about-dependency-name-\(dependency.name)")

                            Text("(\(dependency.license))")
                                .secondaryText()
                                .tag("about-dependency-license-\(dependency.name)")

                            Button(LocalizedStringResource("View License")) {
                                showingLicense = dependency
                            }
                            .settingsButton()
                            .tag("about-view-license-button-\(dependency.name)")
                        }
                    }
                }

                Color.clear.frame(height: 0)
            }
            .padding(20)
        }
        .frame(width: 450, height: 450)
        .tag("about-view")
        .sheet(item: $showingLicense) { item in
            LicenseViewerWindow(
                dependencyName: item.name,
                licenseText: loadLicenseText(fileName: item.fileName)
            )
        }
    }
}

private struct LicenseItem: Identifiable {
    var id: String {
        fileName
    }

    let name: String
    let license: String
    let fileName: String
}

#Preview {
    AboutView()
}
