// swift-tools-version: 5.6

import PackageDescription

let package = Package(
    name: "KeyRecorder",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "KeyRecorder",
            targets: ["KeyRecorder"]
        )
    ],
    targets: [
        .executableTarget(
            name: "KeyRecorder"
        )
    ]
)
