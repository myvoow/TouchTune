// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "TouchTune",
    platforms: [.macOS("15.0")],
    targets: [
        .target(name: "TouchBarPrivate"),
        .executableTarget(name: "TouchTune", dependencies: ["TouchBarPrivate"]),
        .testTarget(name: "TouchTuneTests", dependencies: ["TouchTune"]),
    ],
    swiftLanguageModes: [.v5]
)
