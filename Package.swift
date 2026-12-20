// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Cheat2022",
    products: [
        .library(name: "Cheat2022", type: .dynamic, targets: ["Cheat2022"])
    ],
    targets: [
        .target(name: "Cheat2022", dependencies: [])
    ]
)
