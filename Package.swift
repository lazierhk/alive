// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Alive",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "AliveCore",
            path: "Sources/AliveCore"
        ),
        .executableTarget(
            name: "Alive",
            dependencies: ["AliveCore"],
            path: "Sources/Alive",
            swiftSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Resources/Info.plist",
                ])
            ]
        ),
        .testTarget(
            name: "AliveTests",
            dependencies: ["AliveCore"],
            path: "Tests/AliveTests"
        ),
    ]
)
