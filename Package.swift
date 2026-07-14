// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Dewdrop",
    platforms: [
        .macOS(.v26)
    ],
    targets: [
        .executableTarget(
            name: "Dewdrop",
            path: "Sources/Dewdrop"
        )
    ]
)
