// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StarGraph",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "StarGraph", targets: ["StarGraph"])
    ],
    targets: [
        .target(
            name: "StarGraph",
            path: "Sources",
            resources: [
                .process("Info.plist")
            ]
        )
    ]
)
