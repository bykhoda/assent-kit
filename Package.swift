// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AssentKit",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "AssentKit", targets: ["AssentKit"]),
        .library(name: "AssentUI", targets: ["AssentUI"]),
        .library(name: "AssentLocalAuthentication", targets: ["AssentLocalAuthentication"]),
        .library(name: "AssentFoundationModels", targets: ["AssentFoundationModels"]),
        .library(name: "AssentAppIntents", targets: ["AssentAppIntents"]),
        .library(name: "AssentChat", targets: ["AssentChat"]),
        .library(name: "AssentTesting", targets: ["AssentTesting"]),
    ],
    targets: [
        .target(name: "AssentKit"),
        .target(name: "AssentUI", dependencies: ["AssentKit"], resources: [.process("Resources")]),
        .target(name: "AssentLocalAuthentication", dependencies: ["AssentKit"]),
        .target(name: "AssentFoundationModels", dependencies: ["AssentKit"]),
        .target(name: "AssentAppIntents", dependencies: ["AssentKit"]),
        .target(name: "AssentChat", dependencies: ["AssentKit"]),
        .target(name: "AssentTesting", dependencies: ["AssentKit"]),
        .testTarget(name: "AssentKitTests", dependencies: ["AssentKit", "AssentTesting"]),
        .testTarget(name: "AssentUITests", dependencies: ["AssentUI", "AssentTesting"]),
        .testTarget(name: "AssentLocalAuthenticationTests", dependencies: ["AssentLocalAuthentication", "AssentTesting"]),
        .testTarget(name: "AssentFoundationModelsTests", dependencies: ["AssentFoundationModels", "AssentTesting"]),
        .testTarget(name: "AssentAppIntentsTests", dependencies: ["AssentAppIntents", "AssentTesting"]),
        .testTarget(name: "AssentChatTests", dependencies: ["AssentChat", "AssentTesting"]),
    ],
    swiftLanguageModes: [.v6]
)
