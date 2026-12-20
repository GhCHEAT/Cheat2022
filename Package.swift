// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Cheat2022", // Este es el nombre del .dylib final
    products: [
        .library(
            name: "Cheat2022",
            type: .dynamic,
            targets: ["Cheat2022Target"]
        ),
    ],
    targets: [
        .target(
            name: "Cheat2022Target",
            dependencies: [],
            path: "Sources" // Asegúrate de tener una carpeta llamada 'Sources' con tus archivos .swift dentro
        )
    ]
)
